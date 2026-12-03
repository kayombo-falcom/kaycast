# KayCast Project Plan

KayCast is a Windows desktop app that plays live TV channels from around the world. Users pick a country, pick a channel, and watch. Version 1 is built with Flutter and media_kit, uses the free iptv-org API, and needs no backend.

See also: [architecture.md](architecture.md) for layers and data flow, and [CONTRIBUTING.md](../CONTRIBUTING.md) for code rules.

## 1. Tools to install (developer PC)

| Tool | Version | Purpose | Link |
| --- | --- | --- | --- |
| Windows | 10 or 11, 64-bit | Development and target platform | |
| Flutter SDK | Latest stable | Framework, includes Dart | https://docs.flutter.dev/get-started/install/windows |
| Visual Studio 2022 Community | With **Desktop development with C++** workload | Flutter needs it to build Windows apps | https://visualstudio.microsoft.com/vs/community/ |
| VS Code | Latest | Code editor | https://code.visualstudio.com |
| VS Code extensions | Flutter, Dart | Run, debug, hot reload | Recommended in `.vscode/extensions.json` |
| Git | Latest | Version control | https://git-scm.com |
| GitHub account | | Hosting, CI, issues | https://github.com/kayombo-falcom/kaycast |
| Inno Setup | 6.x | Builds `KayCast-Setup.exe` | https://jrsoftware.org/isinfo.php |

Check the setup with `flutter doctor`: every Windows item should show a green tick.

## 1b. Versions and updates

KayCast always uses the **latest stable** versions of its tools and packages, never beta or preview builds, and never old versions kept out of habit.

| Choice | Use it? | Why |
| --- | --- | --- |
| Latest stable | Yes | Security fixes, best performance, current Windows support, docs match |
| Beta or preview | No | Can contain bugs and break the app without warning |
| Old versions | No | Missing fixes; packages drop support; Windows updates can break them |

**Rules**

1. Install Flutter from the `stable` channel only (`flutter channel stable`).
2. Add packages with `flutter pub add <name>` so you get the latest compatible version.
3. Commit `pubspec.lock` so everyone on the team builds with the exact same versions.
4. Update on purpose, not randomly:
    - Flutter: `flutter upgrade` about every 1 to 2 months.
    - Packages: review the weekly Dependabot pull requests; merge only when the CI build is green.
    - Major package versions (`flutter pub outdated` shows them): update one at a time, on a `chore/upgrade-<package>` branch, and test the app before merging.
5. Record each upgrade in `CHANGELOG.md`.

## 2. Languages and frameworks

| Layer | Choice | Why |
| --- | --- | --- |
| Language | Dart | Flutter's language; compiles to native code |
| App framework | Flutter (stable) | GPU-drawn UI, fast, Windows now and Android later from the same code |
| Windows look | fluent_ui | Windows 11-style controls |
| Video engine | media_kit (mpv) | Hardware decoding, plays HLS, MPEG-TS and more, supports stream headers |
| State management | Riverpod | Simple, testable app state |
| Local database | drift (SQLite) | Channel cache, favorites, history |
| Channel data | iptv-org API | Free, no key: countries, channels, streams, logos |

## 3. Libraries (pub.dev packages)

Added by `tool/setup.ps1` with `flutter pub add`, so everyone gets the latest compatible versions.

| Package | Type | Purpose |
| --- | --- | --- |
| `fluent_ui` | app | Windows 11 UI controls |
| `window_manager` | app | Full screen, window size, title bar |
| `media_kit` | app | Video player core |
| `media_kit_video` | app | Video rendering widget |
| `media_kit_libs_windows_video` | app | Native mpv libraries for Windows |
| `flutter_riverpod` | app | State management |
| `dio` | app | HTTP client with timeouts |
| `drift` | app | SQLite database |
| `sqlite3_flutter_libs` | app | Native SQLite for Windows |
| `path_provider` | app | App data folder for the database |
| `shared_preferences` | app | Small settings (last country, volume) |
| `logger` | app | Debug logging |
| `flutter_lints` | dev | Lint rules |
| `build_runner` | dev | Code generation |
| `drift_dev` | dev | Generates database code |
| `mocktail` | dev | Mocks for tests |
| `msix` | dev | Microsoft Store package |

## 4. Services

| Service | Cost | Used for |
| --- | --- | --- |
| iptv-org API (`https://iptv-org.github.io/api/`) | Free, no key | Channel data and stream links |
| GitHub | Free | Code hosting |
| GitHub Actions | Free for public repos | Build, analyze and test on every push |
| Dependabot | Free | Weekly package update pull requests |
| Microsoft Store (optional) | One-time developer fee | Publishing the MSIX package |
| Code-signing certificate (optional) | Yearly fee | Removes "unknown publisher" warning on setup.exe |

No backend is needed for version 1. A backend (for example Node.js, Firebase or Supabase) is only needed later for user accounts, favorites sync or statistics.

## 5. API integration

| Endpoint | Fields used | Purpose |
| --- | --- | --- |
| `countries.json` | `name`, `code`, `flag` | Country picker |
| `channels.json` | `id`, `name`, `country`, `categories`, `is_nsfw`, `closed` | Channel list |
| `streams.json` | `channel`, `url`, `referrer`, `user_agent`, `quality` | Live stream links |
| `logos.json` | `channel`, `url` | Channel logos |
| `blocklist.json` | `channel`, `reason` | Channels to hide |
| `guides.json` | `channel`, `site`, `lang` | Program guide (later) |

**Joining:** filter channels by country; drop NSFW, closed and blocklisted channels; keep only channels with at least one stream; attach logos; order streams best quality first.

**Caching (planned):** save the joined data in SQLite; open instantly from the cache; refresh in the background every 24 hours; manual refresh in Settings.

**Errors:** no internet on first launch shows a message and a Try again button; later launches use the cache; a failing stream falls back to the channel's next stream after an error or 10 seconds without video.

## 6. Local database (planned)

| Table | Columns |
| --- | --- |
| `countries` | `code` (key), `name`, `flag` |
| `channels` | `id` (key), `name`, `country_code`, `categories`, `logo_url` |
| `streams` | `id` (key), `channel_id`, `url`, `referrer`, `user_agent`, `quality`, `last_failed_at` |
| `sync_info` | `key` (key), `last_synced_at` |
| `favorites` | `channel_id` (key), `added_at` |
| `history` | `channel_id`, `watched_at` (last 50) |

Indexes on `channels.country_code` and `streams.channel_id`.

## 7. Features

**Version 1**

- [x] Country picker with flags
- [x] Channel list with logos, categories and search
- [x] Live player with play/pause and volume
- [x] Automatic fallback to the next stream
- [ ] Offline channels shown in grey
- [ ] Favorites and recently watched
- [ ] Remember last country, channel and volume
- [ ] Keyboard shortcuts: arrows, F full screen, M mute, Esc
- [ ] Light theme option
- [ ] Settings: refresh channels, clear cache, about

**Later:** program guide (EPG), picture-in-picture, user accounts, licensed local channels, Android version.

## 8. Roadmap

| Phase | Work | Gate to pass |
| --- | --- | --- |
| 1. Setup | Tools, repo, folder layout, CI | CI build is green (done) |
| 2. Data layer | API client, SQLite cache, repositories | Channels load offline |
| 3. Player | media_kit, stream headers, fallback | One channel plays end to end |
| 4. Interface | Country picker, channel list, favorites, settings | Feature complete |
| 5. Release | Testing, installer, publish v1.0 | v1.0 tagged on GitHub |

## 9. Packaging and release

1. `flutter build windows --release` (output in `build/windows/x64/runner/Release/`).
2. Installer: compile `installer/kaycast.iss` in Inno Setup, or `dart run msix:create` for the Microsoft Store.
3. Sign the installer (the Store signs MSIX for you).
4. Test on clean Windows 10 and 11 machines.
5. Tag the release (`v1.0.0`) and attach the installer to a GitHub Release.

## 10. Legal and risks

| Risk | Plan |
| --- | --- |
| Channel rights | Hide blocklisted channels; keep only permitted channels for a paid or Store release; takedown contact via issues |
| Dead links | Stream fallback, offline marking, 24-hour refresh |
| Geo-blocked streams | Mark as unavailable after failure |
| Microsoft Store review | Publish setup.exe first; apply to the Store with a licensed channel list |
| iptv-org availability | Volunteer-run with no guarantee; the repository layer allows adding other sources later |
