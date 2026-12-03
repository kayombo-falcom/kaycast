# Architecture

KayCast uses a layered, feature-first design. Screens never call the network or database directly.

```
Presentation (fluent_ui screens)
        │
State (Riverpod providers)
        │
Repositories ──────────────► Player service (media_kit / mpv)
   │            │                        │
API client    SQLite (drift)        Stream servers
   │
iptv-org API
```

## Layers

| Layer | Folder | Responsibility |
| --- | --- | --- |
| Presentation | `features/*/presentation/` | Screens and widgets |
| State | `features/*/presentation/*_providers.dart` | Riverpod providers |
| Domain | `features/*/domain/` | Entities and repository interfaces, no Flutter code |
| Data | `features/*/data/` | Repository implementations, API sources, mappers |
| Core | `core/` | Shared network client, database, constants, errors |

## Data flow: playing a channel

1. The user picks a country; `selectedCountryProvider` changes.
2. `channelsProvider` asks `CatalogRepository` for that country's channels.
3. The repository loads the iptv-org lists once, joins them with `CatalogMapper`, and keeps the result.
4. The user picks a channel; `PlayerView` opens its best stream with the needed HTTP headers.
5. If the stream errors or does not start within 10 seconds, the next stream is tried.

## iptv-org endpoints

Base URL: `https://iptv-org.github.io/api/`

| File | Used for |
| --- | --- |
| `countries.json` | Country picker |
| `channels.json` | Channel names, country, categories, NSFW and closed flags |
| `streams.json` | Stream URL, referrer, user agent, quality |
| `logos.json` | Channel logos |
| `blocklist.json` | Channels to hide |

## Folder rules

- One public widget or class per file, `snake_case` names.
- `presentation` may import `domain`; never another feature's `data`.
- Code used by two or more features moves to `core/` or `shared/`.
