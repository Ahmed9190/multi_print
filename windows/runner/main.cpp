#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"
#include "http_server/http_server.h"

// Global HTTP server instance
static HttpServer* g_httpServer = nullptr;

// Function to start HTTP server
void StartHttpServer() {
    if (g_httpServer == nullptr) {
        g_httpServer = new HttpServer(8080);
        g_httpServer->start([](const std::map<std::string, std::string>& fileData) {
            // This callback will be called when a file is received
            // In a real implementation, this would notify Flutter
            OutputDebugStringA("File received via HTTP\n");
        });
    }
}

// Function to stop HTTP server
void StopHttpServer() {
    if (g_httpServer != nullptr) {
        g_httpServer->stop();
        delete g_httpServer;
        g_httpServer = nullptr;
    }
}

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  // Start HTTP server for file receiving
  StartHttpServer();

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"multi_print", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  // Stop HTTP server when application exits
  StopHttpServer();

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
