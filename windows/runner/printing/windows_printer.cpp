#include "windows_printer.h"
#include <winsock2.h>
#include <iphlpapi.h>
#include <icmpapi.h>
#include <winspool.h>
#include <sstream>
#include <fstream>
#include <iostream>
#include <thread>
#include <chrono>
#include <vector>
#include <map>

WindowsPrinter::WindowsPrinter() {
    // Initialize Winsock
    WSADATA wsaData;
    WSAStartup(MAKEWORD(2, 2), &wsaData);
}

WindowsPrinter::~WindowsPrinter() {
    // Cleanup Winsock
    WSACleanup();
}

bool WindowsPrinter::printToNetworkPrinter(const std::string& printerIP, 
                                          int port,
                                          const std::vector<unsigned char>& fileData,
                                          const std::string& fileType,
                                          const std::string& fileName) {
    try {
        // Validate printer reachability first
        if (!isPrinterReachable(printerIP, port, 5)) {
            std::cerr << "Printer " << printerIP << ":" << port << " is not reachable" << std::endl;
            return false;
        }
        
        // Try raw TCP/IP printing first
        if (printUsingRawTcpIp(printerIP, port, fileData)) {
            std::cout << "Successfully printed to " << printerIP << ":" << port 
                      << " using raw TCP/IP" << std::endl;
            return true;
        }
        
        // If raw printing fails, try Windows spooler
        std::string printerName = resolvePrinterName(printerIP);
        if (!printerName.empty()) {
            if (printUsingWindowsSpooler(printerName, fileData)) {
                std::cout << "Successfully printed to " << printerName 
                          << " using Windows spooler" << std::endl;
                return true;
            }
        }
        
        std::cerr << "Failed to print to " << printerIP << ":" << port << std::endl;
        return false;
    } catch (const std::exception& e) {
        std::cerr << "Error printing to " << printerIP << ":" << port 
                  << " - " << e.what() << std::endl;
        return false;
    }
}

bool WindowsPrinter::isPrinterReachable(const std::string& printerIP, int port, int timeoutSeconds) {
    try {
        // Validate IP address
        if (!isValidIpAddress(printerIP)) {
            return false;
        }
        
        // Create socket
        SOCKET sock = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
        if (sock == INVALID_SOCKET) {
            return false;
        }
        
        // Set socket timeout
        DWORD timeout = timeoutSeconds * 1000;
        setsockopt(sock, SOL_SOCKET, SO_RCVTIMEO, (const char*)&timeout, sizeof(timeout));
        setsockopt(sock, SOL_SOCKET, SO_SNDTIMEO, (const char*)&timeout, sizeof(timeout));
        
        // Connect to printer
        sockaddr_in addr = {};
        addr.sin_family = AF_INET;
        addr.sin_port = htons(port);
        inet_pton(AF_INET, printerIP.c_str(), &addr.sin_addr);
        
        bool reachable = (connect(sock, (sockaddr*)&addr, sizeof(addr)) == 0);
        
        closesocket(sock);
        return reachable;
    } catch (...) {
        return false;
    }
}

std::vector<std::map<std::string, std::string>> WindowsPrinter::discoverNetworkPrinters(
    const std::string& networkSegment, int timeoutSeconds) {
    
    std::vector<std::map<std::string, std::string>> printers;
    
    try {
        // Scan common printer IP range (xxx.xxx.xxx.1-254)
        for (int i = 1; i <= 254; i++) {
            std::string ip = networkSegment + "." + std::to_string(i);
            
            // Check if printer is reachable on common printer ports
            std::vector<int> ports = {9100, 515, 631}; // Raw, LPD, IPP
            
            for (int port : ports) {
                if (isPrinterReachable(ip, port, timeoutSeconds)) {
                    std::map<std::string, std::string> printerInfo;
                    printerInfo["id"] = "printer_" + ip;
                    printerInfo["name"] = "Network Printer (" + ip + ")";
                    printerInfo["ipAddress"] = ip;
                    printerInfo["port"] = std::to_string(port);
                    printerInfo["model"] = "Unknown Network Printer";
                    printerInfo["protocol"] = (port == 9100) ? "Raw" : 
                                            (port == 515) ? "LPD" : "IPP";
                    printerInfo["isReachable"] = "true";
                    
                    printers.push_back(printerInfo);
                    break; // Found on one port, move to next IP
                }
            }
        }
    } catch (const std::exception& e) {
        std::cerr << "Error discovering network printers: " << e.what() << std::endl;
    }
    
    return printers;
}

bool WindowsPrinter::printUsingRawTcpIp(const std::string& printerIP, 
                                       int port,
                                       const std::vector<unsigned char>& data) {
    try {
        // Create socket
        SOCKET sock = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
        if (sock == INVALID_SOCKET) {
            return false;
        }
        
        // Set socket timeout
        DWORD timeout = 10000; // 10 seconds
        setsockopt(sock, SOL_SOCKET, SO_RCVTIMEO, (const char*)&timeout, sizeof(timeout));
        setsockopt(sock, SOL_SOCKET, SO_SNDTIMEO, (const char*)&timeout, sizeof(timeout));
        
        // Connect to printer
        sockaddr_in addr = {};
        addr.sin_family = AF_INET;
        addr.sin_port = htons(port);
        inet_pton(AF_INET, printerIP.c_str(), &addr.sin_addr);
        
        if (connect(sock, (sockaddr*)&addr, sizeof(addr)) != 0) {
            closesocket(sock);
            return false;
        }
        
        // Send data
        int sent = send(sock, reinterpret_cast<const char*>(data.data()), 
                       static_cast<int>(data.size()), 0);
        
        closesocket(sock);
        
        return (sent == static_cast<int>(data.size()));
    } catch (...) {
        return false;
    }
}

bool WindowsPrinter::printUsingWindowsSpooler(const std::string& printerName,
                                              const std::vector<unsigned char>& data) {
    try {
        // Open printer
        HANDLE hPrinter = nullptr;
        if (!OpenPrinterA(const_cast<LPSTR>(printerName.c_str()), &hPrinter, nullptr)) {
            return false;
        }
        
        // Start document
        DOC_INFO_1A docInfo = {};
        docInfo.pDocName = "Restaurant Printer Document";
        docInfo.pOutputFile = nullptr;
        docInfo.pDataType = "RAW";
        
        DWORD jobId = StartDocPrinterA(hPrinter, 1, (LPBYTE)&docInfo);
        if (jobId == 0) {
            ClosePrinter(hPrinter);
            return false;
        }
        
        // Start page
        if (!StartPagePrinter(hPrinter)) {
            EndDocPrinter(hPrinter);
            ClosePrinter(hPrinter);
            return false;
        }
        
        // Write data
        DWORD bytesWritten = 0;
        BOOL result = WritePrinter(hPrinter, const_cast<LPBYTE>(data.data()), 
                                   static_cast<DWORD>(data.size()), &bytesWritten);
        
        // End page
        EndPagePrinter(hPrinter);
        
        // End document
        EndDocPrinter(hPrinter);
        
        // Close printer
        ClosePrinter(hPrinter);
        
        return (result && bytesWritten == data.size());
    } catch (...) {
        return false;
    }
}

std::string WindowsPrinter::resolvePrinterName(const std::string& printerIP) {
    try {
        // Enumerate local printers to find one with matching IP
        DWORD needed = 0, returned = 0;
        
        // First call to get required buffer size
        EnumPrintersA(PRINTER_ENUM_LOCAL, nullptr, 2, nullptr, 0, &needed, &returned);
        
        if (needed == 0) {
            return "";
        }
        
        // Allocate buffer
        std::vector<BYTE> buffer(needed);
        PRINTER_INFO_2A* printers = reinterpret_cast<PRINTER_INFO_2A*>(buffer.data());
        
        // Second call to get printer information
        if (!EnumPrintersA(PRINTER_ENUM_LOCAL, nullptr, 2, buffer.data(), 
                          static_cast<DWORD>(buffer.size()), &needed, &returned)) {
            return "";
        }
        
        // Search for printer with matching port name
        for (DWORD i = 0; i < returned; i++) {
            if (printers[i].pPortName && 
                std::string(printers[i].pPortName).find(printerIP) != std::string::npos) {
                return printers[i].pPrinterName ? printers[i].pPrinterName : "";
            }
        }
        
        return "";
    } catch (...) {
        return "";
    }
}

bool WindowsPrinter::isValidIpAddress(const std::string& ip) {
    try {
        std::istringstream iss(ip);
        std::string octet;
        int count = 0;
        
        while (std::getline(iss, octet, '.') && count < 4) {
            if (octet.empty() || octet.length() > 3) {
                return false;
            }
            
            // Check if all characters are digits
            for (char c : octet) {
                if (!isdigit(c)) {
                    return false;
                }
            }
            
            // Check value range
            int value = std::stoi(octet);
            if (value < 0 || value > 255) {
                return false;
            }
            
            count++;
        }
        
        return (count == 4);
    } catch (...) {
        return false;
    }
}

// Exported functions for Flutter method channel
extern "C" {
    __declspec(dllexport) bool __cdecl PrintToNetworkPrinter(
        const char* printerIP, 
        int port,
        const unsigned char* fileData, 
        int dataSize,
        const char* fileType,
        const char* fileName) {
        
        WindowsPrinter printer;
        std::vector<unsigned char> data(fileData, fileData + dataSize);
        return printer.printToNetworkPrinter(printerIP, port, data, fileType, fileName);
    }
        
    __declspec(dllexport) bool __cdecl IsPrinterReachable(
        const char* printerIP, 
        int port, 
        int timeoutSeconds) {
        
        WindowsPrinter printer;
        return printer.isPrinterReachable(printerIP, port, timeoutSeconds);
    }
        
    __declspec(dllexport) void* __cdecl DiscoverNetworkPrinters(
        const char* networkSegment, 
        int timeoutSeconds) {
        
        WindowsPrinter printer;
        auto printers = printer.discoverNetworkPrinters(networkSegment, timeoutSeconds);
        
        // In a real implementation, you would return printer data to Flutter
        // This is a placeholder that just indicates success
        return printers.empty() ? nullptr : reinterpret_cast<void*>(0x1);
    }
}