# KayCast one-time setup (run from the repo root in PowerShell)
#   powershell -ExecutionPolicy Bypass -File tool/setup.ps1
# Generates the Windows runner and adds every package at its latest version.

$ErrorActionPreference = "Stop"

Write-Host "1/3 Generating the Windows runner..."
flutter create --org com.kaycast --project-name kaycast --platforms=windows .

Write-Host "2/3 Adding packages..."
flutter pub add fluent_ui window_manager media_kit media_kit_video media_kit_libs_windows_video flutter_riverpod dio drift sqlite3_flutter_libs path_provider shared_preferences logger webview_windows url_launcher
flutter pub add --dev flutter_lints build_runner drift_dev mocktail msix

Write-Host "3/3 Checking the project..."
flutter analyze
flutter test

Write-Host ""
Write-Host "Done. Run the app with:  flutter run -d windows"
Write-Host "Then commit pubspec.yaml, pubspec.lock and the windows/ folder."
