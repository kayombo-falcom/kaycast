# Changelog

All notable changes to KayCast are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org).

## [Unreleased]

## [0.4.0] - 2026-12-20

### Added

- Anonymous usage counts (channels watched, streams that failed…) help improve KayCast. Each carries only a random install id, the version, the system and the device model: no name, email, search or web address

## [0.3.0] - 2026-12-18

### Added

- KayCast updates itself: a newer version shows a banner and a row in Settings, and installs with one click (see docs/updates.md)

## [0.2.0] - 2026-12-07

### Added (YouTube Live)

- YouTube Live menu with official live streams from TV stations in Tanzania, Kenya, Uganda, Rwanda and worldwide, including BBC News Swahili
- Live, upcoming and offline sections with a country filter; the list refreshes every 5 minutes
- YouTube player inside the app, driven by the app's own controls and keys

### Added (UI redesign)

- App shell with a sidebar: Home, Search, Favorites, Recently watched, pinned countries
- Startup animation while the channel list loads; reopens the last country
- Welcome screen that suggests the country from the Windows region
- Home grid of channel cards with LIVE / Offline badges, Continue watching and category filters
- Country picker dialog (Ctrl+K) with all countries, regions, A to Z and pinning
- Search across one country or all countries (Ctrl+F), grouped by country
- Watching screen with favorites and the country's channel list
- Player states: connecting, trying a backup stream, buffering, offline with automatic move to the next channel
- Channel switcher: Up / Down and Page Up / Page Down change channel; Left / Right change volume
- Local storage (database version 2) for favorites, history, pinned countries, offline channels and settings

### Changed

- Theme uses the KayCast brand palette (navy and blue)

### Added

- Project structure: feature-first folders with data, domain and presentation layers
- Country and channel browsing from the iptv-org API
- Filtering of NSFW, closed, blocklisted and stream-less channels
- Live player with media_kit, stream headers and automatic fallback
- Search box for channels
- Unit tests for the catalog mapper
- CI build for Windows, issue and pull request templates
