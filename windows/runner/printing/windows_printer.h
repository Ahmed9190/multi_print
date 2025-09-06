#ifndef WINDOWS_PRINTER_H_
#define WINDOWS_PRINTER_H_

#include <windows.h>
#include <winspool.h>
#include <string>
#include <vector>
#include <map>

// Windows printer class for network printing
class WindowsPrinter {
public:
    // Constructor
    WindowsPrinter();
    
    // Destructor
    ~WindowsPrinter();
    
    // Print file to network printer
    bool printToNetworkPrinter(const std::string& printerIP, 
                              int port,
                              const std::vector<unsigned char>& fileData,
                              const std::string& fileType,
                              const std::string& fileName);
    
    // Check if printer is reachable
    bool isPrinterReachable(const std::string& printerIP, int port, int timeoutSeconds);
    
    // Discover network printers using IPP
    std::vector<std::map<std::string, std::string>> discoverNetworkPrinters(
        const std::string& networkSegment, int timeoutSeconds);
    
private:
    // Print using raw TCP/IP
    bool printUsingRawTcpIp(const std::string& printerIP, 
                           int port,
                           const std::vector<unsigned char>& data);
    
    // Print using Windows Print Spooler
    bool printUsingWindowsSpooler(const std::string& printerName,
                                const std::vector<unsigned char>& data);
    
    // Resolve printer name from IP
    std::string resolvePrinterName(const std::string& printerIP);
    
    // Ping printer to check reachability
    bool pingPrinter(const std::string& printerIP, int timeoutMs);
    
    // Validate IP address format
    bool isValidIpAddress(const std::string& ip);
    
    // Get local IP addresses
    std::vector<std::string> getLocalIpAddresses();
};

// Exported functions for Flutter method channel
extern "C" {
    __declspec(dllexport) bool __cdecl PrintToNetworkPrinter(
        const char* printerIP, 
        int port,
        const unsigned char* fileData, 
        int dataSize,
        const char* fileType,
        const char* fileName);
        
    __declspec(dllexport) bool __cdecl IsPrinterReachable(
        const char* printerIP, 
        int port, 
        int timeoutSeconds);
        
    __declspec(dllexport) void* __cdecl DiscoverNetworkPrinters(
        const char* networkSegment, 
        int timeoutSeconds);
}

#endif // WINDOWS_PRINTER_H_