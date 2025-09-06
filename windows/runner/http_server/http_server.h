#ifndef HTTP_SERVER_H_
#define HTTP_SERVER_H_

#include <windows.h>
#include <winsock2.h>
#include <ws2tcpip.h>
#include <thread>
#include <functional>
#include <string>
#include <map>
#include <vector>

// HTTP server class for receiving file uploads
class HttpServer {
public:
    // Callback function type for file received notifications
    typedef std::function<void(const std::map<std::string, std::string>&)> FileReceivedCallback;
    
    // Constructor
    HttpServer(int port = 8080);
    
    // Destructor
    ~HttpServer();
    
    // Start the HTTP server
    bool start(FileReceivedCallback callback);
    
    // Stop the HTTP server
    void stop();
    
    // Check if server is running
    bool isRunning() const;
    
private:
    // Server socket
    SOCKET serverSocket_;
    
    // Server port
    int port_;
    
    // Server thread
    std::thread serverThread_;
    
    // Flag to indicate if server is running
    bool running_;
    
    // Callback function for file received notifications
    FileReceivedCallback fileReceivedCallback_;
    
    // Thread function to handle incoming connections
    void serverThreadFunc();
    
    // Handle a single client connection
    void handleClient(SOCKET clientSocket);
    
    // Parse HTTP request
    bool parseHttpRequest(SOCKET clientSocket, std::string& method, std::string& path, 
                          std::map<std::string, std::string>& headers, std::vector<char>& body);
    
    // Parse multipart form data
    bool parseMultipartFormData(const std::vector<char>& body, const std::string& boundary,
                                std::map<std::string, std::string>& formData,
                                std::vector<unsigned char>& fileData,
                                std::string& fileName,
                                std::string& fileContentType);
    
    // Save uploaded file to temporary location
    std::string saveUploadedFile(const std::vector<unsigned char>& fileData, 
                                const std::string& fileName);
    
    // Send HTTP response
    void sendHttpResponse(SOCKET clientSocket, int statusCode, 
                         const std::string& contentType = "text/plain",
                         const std::string& body = "");
    
    // URL decode function
    std::string urlDecode(const std::string& str);
};

#endif // HTTP_SERVER_H_