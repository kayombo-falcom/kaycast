#include <flutter/dart_project.h>
#include <flutter_windows.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <algorithm>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // One KayCast at a time: a second launch brings the open window forward.
  HANDLE instance_lock =
      ::CreateMutex(nullptr, TRUE, L"KayCast.SingleInstance");
  if (::GetLastError() == ERROR_ALREADY_EXISTS) {
    if (HWND open = ::FindWindow(L"FLUTTER_RUNNER_WIN32_WINDOW", L"KayCast")) {
      if (::IsIconic(open)) ::ShowWindow(open, SW_RESTORE);
      ::SetForegroundWindow(open);
    }
    return EXIT_SUCCESS;
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  // Open at a comfortable size that always fits the screen, centred.
  // Sizes are in logical pixels; Create scales them for the monitor.
  HMONITOR monitor = ::MonitorFromPoint({0, 0}, MONITOR_DEFAULTTOPRIMARY);
  MONITORINFO info{sizeof(MONITORINFO)};
  ::GetMonitorInfo(monitor, &info);
  const double scale = FlutterDesktopGetDpiForMonitor(monitor) / 96.0;
  const RECT& work = info.rcWork;
  const double work_width = (work.right - work.left) / scale;
  const double work_height = (work.bottom - work.top) / scale;
  const double width = std::min(1280.0, work_width * 0.9);
  const double height = std::min(800.0, work_height * 0.9);

  FlutterWindow window(project);
  Win32Window::Point origin(
      static_cast<unsigned int>(work.left / scale + (work_width - width) / 2),
      static_cast<unsigned int>(work.top / scale + (work_height - height) / 2));
  Win32Window::Size size(static_cast<unsigned int>(width),
                         static_cast<unsigned int>(height));
  if (!window.Create(L"KayCast", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  ::CloseHandle(instance_lock);
  return EXIT_SUCCESS;
}
