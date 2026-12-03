<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/brand/svg/kaycast-logo-horizontal.svg">
  <img alt="KayCast" src="assets/brand/svg/kaycast-logo-horizontal-on-light.svg" width="420">
</picture>

**Live TV from around the world, on your Windows PC.**

Pick a country, pick a channel, and watch.

[![Build](https://github.com/kayombo-falcom/kaycast/actions/workflows/build.yml/badge.svg)](https://github.com/kayombo-falcom/kaycast/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6?logo=windows)](#requirements)
[![Status](https://img.shields.io/badge/status-early%20development-orange)](#roadmap)

</div>

---

## Features

- Browse live channels by country, with flags and search
- Channel logos and categories (News, Sports, Kids and more)
- Smooth playback with hardware decoding, powered by mpv
- Automatic fallback to another stream when one fails
- Modern Windows 11 look with a dark theme

Planned: favorites, watch history, program guide (EPG), keyboard shortcuts. See the [roadmap](#roadmap).

## Tech stack

| Layer | Technology |
| --- | --- |
| Language | [Dart](https://dart.dev) |
| Framework | [Flutter](https://flutter.dev) |
| UI | [fluent_ui](https://pub.dev/packages/fluent_ui) |
| Video | [media_kit](https://pub.dev/packages/media_kit) (mpv) |
| State | [Riverpod](https://riverpod.dev) |
| HTTP | [dio](https://pub.dev/packages/dio) |
| Local database | [drift](https://drift.simonbinder.eu) (SQLite) |
| Channel data | [iptv-org API](https://github.com/iptv-org/api) |

## Requirements

- Windows 10 or 11 (64-bit)
- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows) (stable channel)
- Visual Studio 2022 with the **Desktop development with C++** workload
- Git

Check your setup with `flutter doctor`.

## Getting started

```powershell
git clone https://github.com/kayombo-falcom/kaycast.git
cd kaycast

# One-time setup: generates the Windows runner and installs packages
powershell -ExecutionPolicy Bypass -File tool/setup.ps1

# Run the app
flutter run -d windows
```

After the first setup, commit `pubspec.yaml`, `pubspec.lock` and the `windows/` folder so everyone uses the same versions.

## Project structure

```
lib/
├─ main.dart              entry point, window setup
├─ app/                   app widget, theme, home screen layout, top bar
├─ core/                  constants, network, database, errors
├─ shared/widgets/        reusable widgets (search box, list row, logo, messages)
└─ features/
   ├─ catalog/            countries and channels
   │  └─ presentation/    sidebar/ (country list), channels/ (channel list)
   ├─ player/             live video player
   │  └─ presentation/    playback and full-screen controllers,
   │                      widgets/ (video, controls, play, volume, full screen)
   ├─ settings/           light/dark mode
   ├─ favorites/          planned
   └─ history/            planned
```

Player keys: **Space** play/pause, **M** mute, **↑/↓** volume, **F** full screen, **Esc** exit full screen. Click the video to play/pause, double-click for full screen.

Each feature keeps its own `data`, `domain` and `presentation` folders. Screens talk to providers, providers talk to repositories, and only repositories touch the network or database. See [docs/architecture.md](docs/architecture.md) and the full [project plan](docs/PROJECT_PLAN.md) (tools, frameworks, libraries, API plan, database, roadmap).

## Build a release

```powershell
flutter build windows --release
```

The app is written to `build/windows/x64/runner/Release/`. To make an installer, open `installer/kaycast.iss` in [Inno Setup](https://jrsoftware.org/isinfo.php) and compile it.

## Roadmap

- [x] Project setup and architecture
- [x] Country and channel browsing from iptv-org
- [x] Live player with stream fallback
- [ ] SQLite cache with 24-hour refresh
- [ ] Favorites and watch history
- [ ] Keyboard shortcuts and full screen
- [ ] Program guide (EPG)
- [ ] Installer and v1.0 release

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## Disclaimer

KayCast does not host or provide any video content. Channel information and stream links come from the public [iptv-org](https://github.com/iptv-org) database. Each stream belongs to its broadcaster. If you own a channel and want it removed, please [open an issue](https://github.com/kayombo-falcom/kaycast/issues).

## License

[MIT](LICENSE) © 2026 Hirorims Kayombo

---

<p align="center">Made by <a href="https://github.com/kayombo-falcom">Hirorims Kayombo</a> · <a href="https://hirorims.netlify.app">Portfolio</a></p>
