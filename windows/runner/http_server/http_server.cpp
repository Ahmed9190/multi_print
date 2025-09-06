#include "http_server.h"
#include <iostream>
#include <fstream>
#include <sstream>
#include <algorithm>
#include <filesystem>
#include <chrono>
#include <iomanip>

// Define the NotifyFlutterFileReceived function
extern "C" __declspec(dllexport) void __cdecl NotifyFlutterFileReceived(
    const char* fileName, 
    const char* filePath, 
    long long fileSize, 
    const char* mimeType) {
    // This function is a placeholder for the actual implementation
    // In a real application, this would communicate with Flutter via method channels
    std::cout << "File received: " << fileName << " (" << fileSize << " bytes)" << std::endl;
}

HttpServer::HttpServer(int port) 
    : port_(port), serverSocket_(INVALID_SOCKET), running_(false) {
}

HttpServer::~HttpServer() {
    stop();
}

bool HttpServer::start(FileReceivedCallback callback) {
    WSADATA wsaData;
    if (WSAStartup(MAKEWORD(2, 2), &wsaData) != 0) {
        std::cerr << "WSAStartup failed" << std::endl;
        return false;
    }
    
    // Create socket
    serverSocket_ = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (serverSocket_ == INVALID_SOCKET) {
        std::cerr << "Socket creation failed: " << WSAGetLastError() << std::endl;
        WSACleanup();
        return false;
    }
    
    // Bind socket
    sockaddr_in serverAddr = {};
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_addr.s_addr = INADDR_ANY;
    serverAddr.sin_port = htons(static_cast<u_short>(port_));  // Fix the type conversion
    
    if (bind(serverSocket_, reinterpret_cast<sockaddr*>(&serverAddr), sizeof(serverAddr)) == SOCKET_ERROR) {
        std::cerr << "Bind failed: " << WSAGetLastError() << std::endl;
        closesocket(serverSocket_);
        WSACleanup();
        return false;
    }
    
    // Listen for connections
    if (listen(serverSocket_, SOMAXCONN) == SOCKET_ERROR) {
        std::cerr << "Listen failed: " << WSAGetLastError() << std::endl;
        closesocket(serverSocket_);
        WSACleanup();
        return false;
    }
    
    // Store callback
    fileReceivedCallback_ = callback;
    
    // Start server thread
    running_ = true;
    serverThread_ = std::thread(&HttpServer::serverThreadFunc, this);
    
    std::cout << "HTTP server started on port " << port_ << std::endl;
    return true;
}

void HttpServer::stop() {
    if (running_) {
        running_ = false;
        
        // Close server socket to interrupt accept()
        if (serverSocket_ != INVALID_SOCKET) {
            closesocket(serverSocket_);
            serverSocket_ = INVALID_SOCKET;
        }
        
        // Wait for server thread to finish
        if (serverThread_.joinable()) {
            serverThread_.join();
        }
        
        WSACleanup();
    }
}

bool HttpServer::isRunning() const {
    return running_;
}

void HttpServer::serverThreadFunc() {
    while (running_) {
        sockaddr_in clientAddr = {};
        int clientAddrSize = sizeof(clientAddr);
        
        SOCKET clientSocket = accept(serverSocket_, reinterpret_cast<sockaddr*>(&clientAddr), &clientAddrSize);
        if (clientSocket == INVALID_SOCKET) {
            if (running_) {
                std::cerr << "Accept failed: " << WSAGetLastError() << std::endl;
            }
            break;
        }
        
        // Handle client in separate thread
        std::thread clientThread(&HttpServer::handleClient, this, clientSocket);
        clientThread.detach();
    }
}

void HttpServer::handleClient(SOCKET clientSocket) {
    try {
        // Parse HTTP request
        std::string method, path;
        std::map<std::string, std::string> headers;
        std::vector<char> body;
        
        if (parseHttpRequest(clientSocket, method, path, headers, body)) {
            if (method == "POST" && path == "/upload") {
                // Handle file upload
                auto contentTypeIt = headers.find("content-type");
                if (contentTypeIt != headers.end() && 
                    contentTypeIt->second.find("multipart/form-data") != std::string::npos) {
                    
                    // Extract boundary from content-type header
                    std::string boundary;
                    size_t boundaryPos = contentTypeIt->second.find("boundary=");
                    if (boundaryPos != std::string::npos) {
                        boundary = contentTypeIt->second.substr(boundaryPos + 9);
                    }
                    
                    if (!boundary.empty()) {
                        // Parse multipart form data
                        std::map<std::string, std::string> formData;
                        std::vector<unsigned char> fileData;
                        std::string fileName, fileContentType;
                        
                        if (parseMultipartFormData(body, boundary, formData, fileData, fileName, fileContentType)) {
                            // Save uploaded file
                            std::string savedFilePath = saveUploadedFile(fileData, fileName);
                            
                            if (!savedFilePath.empty()) {
                                // Notify Flutter that file was received
                                std::map<std::string, std::string> fileDataMap;
                                fileDataMap["fileName"] = fileName;
                                fileDataMap["filePath"] = savedFilePath;
                                fileDataMap["fileSize"] = std::to_string(fileData.size());
                                fileDataMap["mimeType"] = fileContentType;
                                
                                auto now = std::chrono::system_clock::now();
                                auto now_ms = std::chrono::duration_cast<std::chrono::milliseconds>(
                                    now.time_since_epoch()).count();
                                fileDataMap["sharedAt"] = std::to_string(now_ms);
                                
                                if (fileReceivedCallback_) {
                                    fileReceivedCallback_(fileDataMap);
                                }
                                
                                // Also notify via method channel
                                NotifyFlutterFileReceived(
                                    fileName.c_str(),
                                    savedFilePath.c_str(),
                                    static_cast<long long>(fileData.size()),
                                    fileContentType.c_str()
                                );
                                
                                // Send success response
                                sendHttpResponse(clientSocket, 200, "application/json", 
                                    "{\"status\":\"success\",\"message\":\"File uploaded successfully\"}");
                            } else {
                                sendHttpResponse(clientSocket, 500, "application/json",
                                    "{\"status\":\"error\",\"message\":\"Failed to save uploaded file\"}");
                            }
                        } else {
                            sendHttpResponse(clientSocket, 400, "application/json",
                                "{\"status\":\"error\",\"message\":\"Failed to parse multipart form data\"}");
                        }
                    } else {
                        sendHttpResponse(clientSocket, 400, "application/json",
                            "{\"status\":\"error\",\"message\":\"Missing boundary in content-type header\"}");
                    }
                } else {
                    sendHttpResponse(clientSocket, 400, "application/json",
                        "{\"status\":\"error\",\"message\":\"Invalid content type, expected multipart/form-data\"}");
                }
            } else if (method == "GET" && path == "/") {
                // Serve simple upload form for testing
                std::string html = R"(
<!DOCTYPE html>
<html>
<head>
    <title>Restaurant Printer File Upload</title>
</head>
<body>
    <h1>Restaurant Printer File Upload</h1>
    <form action="/upload" method="post" enctype="multipart/form-data">
        <input type="file" name="file" required>
        <br><br>
        <input type="submit" value="Upload File">
    </form>
</body>
</html>
                )";
                sendHttpResponse(clientSocket, 200, "text/html", html);
            } else {
                sendHttpResponse(clientSocket, 404, "application/json",
                    "{\"status\":\"error\",\"message\":\"Not found\"}");
            }
        } else {
            sendHttpResponse(clientSocket, 400, "application/json",
                "{\"status\":\"error\",\"message\":\"Bad request\"}");
        }
    } catch (const std::exception& e) {
        std::cerr << "Error handling client: " << e.what() << std::endl;
        sendHttpResponse(clientSocket, 500, "application/json",
            "{\"status\":\"error\",\"message\":\"Internal server error\"}");
    }
    
    closesocket(clientSocket);
}

bool HttpServer::parseHttpRequest(SOCKET clientSocket, std::string& method, std::string& path,
                                 std::map<std::string, std::string>& headers, std::vector<char>& body) {
    try {
        // Read request line
        std::string requestLine;
        char buffer[1024];
        int bytesReceived = recv(clientSocket, buffer, sizeof(buffer) - 1, 0);
        if (bytesReceived <= 0) return false;
        
        buffer[bytesReceived] = '\0';
        std::string request(buffer);
        
        // Parse request line (e.g., "POST /upload HTTP/1.1")
        size_t firstSpace = request.find(' ');
        size_t secondSpace = request.find(' ', firstSpace + 1);
        if (firstSpace == std::string::npos || secondSpace == std::string::npos) {
            return false;
        }
        
        method = request.substr(0, firstSpace);
        path = request.substr(firstSpace + 1, secondSpace - firstSpace - 1);
        
        // Find end of headers (double CRLF)
        size_t headersEnd = request.find("\r\n\r\n");
        if (headersEnd == std::string::npos) {
            return false;
        }
        
        // Parse headers
        std::string headersStr = request.substr(secondSpace + 1, headersEnd - secondSpace - 1);
        std::istringstream headersStream(headersStr);
        std::string headerLine;
        
        while (std::getline(headersStream, headerLine)) {
            if (!headerLine.empty() && headerLine.back() == '\r') {
                headerLine.pop_back();
            }
            
            size_t colonPos = headerLine.find(':');
            if (colonPos != std::string::npos) {
                std::string key = headerLine.substr(0, colonPos);
                std::string value = headerLine.substr(colonPos + 1);
                
                // Trim whitespace
                key.erase(0, key.find_first_not_of(" \t"));
                key.erase(key.find_last_not_of(" \t") + 1);
                value.erase(0, value.find_first_not_of(" \t"));
                value.erase(value.find_last_not_of(" \t") + 1);
                
                // Convert key to lowercase for case-insensitive comparison
                std::transform(key.begin(), key.end(), key.begin(), ::tolower);
                
                headers[key] = value;
            }
        }
        
        // Handle body if present
        size_t bodyStart = headersEnd + 4;
        if (bodyStart < request.length()) {
            body.assign(request.begin() + bodyStart, request.end());
        }
        
        return true;
    } catch (...) {
        return false;
    }
}

bool HttpServer::parseMultipartFormData(const std::vector<char>& body, const std::string& boundary,
                                        std::map<std::string, std::string>& formData,
                                        std::vector<unsigned char>& fileData,
                                        std::string& fileName,
                                        std::string& fileContentType) {
    try {
        std::string boundaryStr = "--" + boundary;
        std::string closeBoundaryStr = "--" + boundary + "--";
        
        std::string bodyStr(body.begin(), body.end());
        
        size_t partStart = bodyStr.find(boundaryStr);
        if (partStart == std::string::npos) return false;
        
        while (partStart != std::string::npos) {
            // Find end of current part
            size_t partEnd = bodyStr.find(boundaryStr, partStart + boundaryStr.length());
            if (partEnd == std::string::npos) {
                partEnd = bodyStr.length();
            }
            
            // Extract part content
            std::string partContent = bodyStr.substr(partStart, partEnd - partStart);
            
            // Find headers end (double CRLF)
            size_t headersEnd = partContent.find("\r\n\r\n");
            if (headersEnd != std::string::npos) {
                // Parse part headers
                std::string headersStr = partContent.substr(0, headersEnd);
                std::istringstream headersStream(headersStr);
                std::string headerLine;
                std::map<std::string, std::string> partHeaders;
                
                while (std::getline(headersStream, headerLine)) {
                    if (!headerLine.empty() && headerLine.back() == '\r') {
                        headerLine.pop_back();
                    }
                    
                    size_t colonPos = headerLine.find(':');
                    if (colonPos != std::string::npos) {
                        std::string key = headerLine.substr(0, colonPos);
                        std::string value = headerLine.substr(colonPos + 1);
                        
                        // Trim whitespace
                        key.erase(0, key.find_first_not_of(" \t"));
                        key.erase(key.find_last_not_of(" \t") + 1);
                        value.erase(0, value.find_first_not_of(" \t"));
                        value.erase(value.find_last_not_of(" \t") + 1);
                        
                        // Convert key to lowercase
                        std::transform(key.begin(), key.end(), key.begin(), ::tolower);
                        
                        partHeaders[key] = value;
                    }
                }
                
                // Extract part data
                size_t dataStart = headersEnd + 4;
                if (dataStart < partContent.length()) {
                    std::string partData = partContent.substr(dataStart);
                    
                    // Check if this is a file part
                    auto contentDispIt = partHeaders.find("content-disposition");
                    if (contentDispIt != partHeaders.end() && 
                        contentDispIt->second.find("filename=") != std::string::npos) {
                        
                        // Extract filename
                        size_t filenamePos = contentDispIt->second.find("filename=");
                        if (filenamePos != std::string::npos) {
                            size_t quoteStart = contentDispIt->second.find('"', filenamePos);
                            if (quoteStart != std::string::npos) {
                                size_t quoteEnd = contentDispIt->second.find('"', quoteStart + 1);
                                if (quoteEnd != std::string::npos) {
                                    fileName = contentDispIt->second.substr(quoteStart + 1, quoteEnd - quoteStart - 1);
                                }
                            }
                        }
                        
                        // Get content type
                        auto contentTypeIt = partHeaders.find("content-type");
                        if (contentTypeIt != partHeaders.end()) {
                            fileContentType = contentTypeIt->second;
                        }
                        
                        // Extract file data (remove trailing \r\n and boundary)
                        if (partData.length() >= 2 && partData.substr(partData.length() - 2) == "\r\n") {
                            partData = partData.substr(0, partData.length() - 2);
                        }
                        
                        fileData.assign(partData.begin(), partData.end());
                        return true; // Found file data
                    }
                }
            }
            
            // Move to next part
            partStart = bodyStr.find(boundaryStr, partEnd);
            if (partStart != std::string::npos) {
                partStart += boundaryStr.length();
                if (partStart < bodyStr.length() && bodyStr[partStart] == '\r') partStart += 2;
            }
        }
        
        return false;
    } catch (...) {
        return false;
    }
}

std::string HttpServer::saveUploadedFile(const std::vector<unsigned char>& fileData, 
                                         const std::string& fileName) {
    try {
        // Create temporary directory if it doesn't exist
        std::string tempDir = std::filesystem::temp_directory_path().string() + "\\restaurant_printer";
        std::filesystem::create_directories(tempDir);
        
        // Create unique file name
        auto now = std::chrono::system_clock::now();
        auto now_ms = std::chrono::duration_cast<std::chrono::milliseconds>(
            now.time_since_epoch()).count();
        
        std::string baseName = fileName;
        size_t dotPos = baseName.find_last_of('.');
        std::string namePart, extPart;
        if (dotPos != std::string::npos) {
            namePart = baseName.substr(0, dotPos);
            extPart = baseName.substr(dotPos);
        } else {
            namePart = baseName;
            extPart = "";
        }
        
        std::string uniqueFileName = namePart + "_" + std::to_string(now_ms) + extPart;
        std::string fullPath = tempDir + "\\" + uniqueFileName;
        
        // Save file
        std::ofstream file(fullPath, std::ios::binary);
        if (file.is_open()) {
            file.write(reinterpret_cast<const char*>(fileData.data()), fileData.size());
            file.close();
            return fullPath;
        }
        
        return "";
    } catch (...) {
        return "";
    }
}

void HttpServer::sendHttpResponse(SOCKET clientSocket, int statusCode, 
                                 const std::string& contentType,
                                 const std::string& body) {
    std::string statusText;
    switch (statusCode) {
        case 200: statusText = "OK"; break;
        case 400: statusText = "Bad Request"; break;
        case 404: statusText = "Not Found"; break;
        case 500: statusText = "Internal Server Error"; break;
        default: statusText = "Unknown";
    }
    
    std::ostringstream response;
    response << "HTTP/1.1 " << statusCode << " " << statusText << "\r\n";
    response << "Content-Type: " << contentType << "\r\n";
    response << "Content-Length: " << body.length() << "\r\n";
    response << "Connection: close\r\n";
    response << "\r\n";
    response << body;
    
    std::string responseStr = response.str();
    send(clientSocket, responseStr.c_str(), static_cast<int>(responseStr.length()), 0);
}

std::string HttpServer::urlDecode(const std::string& str) {
    std::string decoded;
    for (size_t i = 0; i < str.length(); ++i) {
        if (str[i] == '%' && i + 2 < str.length()) {
            std::string hex = str.substr(i + 1, 2);
            char c = static_cast<char>(std::stoi(hex, nullptr, 16));
            decoded += c;
            i += 2;
        } else if (str[i] == '+') {
            decoded += ' ';
        } else {
            decoded += str[i];
        }
    }
    return decoded;
}