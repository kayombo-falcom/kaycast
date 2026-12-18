# Updates

KayCast updates itself from [AppVault](https://github.com/kayombo-falcom/AppVault).
Versions before 0.3.0 have no update check: their users must install a
newer one themselves.

## Publish a version

1. Raise the version in `pubspec.yaml` (also the `+build` and
   `msix_version`), `lib/core/constants/app_info.dart` and
   `installer/kaycast.iss`. A test checks that they match.
2. `flutter build windows --release`, then compile `installer/kaycast.iss`.
3. On AppVault, publish a release tagged `kaycast-v0.3.0` with the setup
   `.exe`.

Never replace the file of a release that is already out: the same number is
no update, and the old checksum in `apps.json` makes the download fail.

AppVault's `Site` workflow then puts the new version in `apps.json`, and
every installed KayCast offers it.

## What the app does

- Looks when it starts, then every 12 hours while it is open. Offline or a
  broken `apps.json`: nothing happens, KayCast just works.
- A newer version shows a banner at the top, never while a channel plays,
  and a row at the top of Settings. The banner can be closed; Settings keeps
  the update until it is installed.
- Update downloads the setup, checks it, asks Windows for permission, closes
  KayCast, updates it and opens it again.
- A download that ends while a channel plays waits: the button says Install,
  and KayCast never closes a channel by itself.

## The online file

`https://kayombo-falcom.github.io/AppVault/apps.json`, entry `kaycast`.
**Every installed KayCast reads this address forever: never move or rename
it, the id or these fields.** Adding fields is fine.

| Field | Meaning |
|---|---|
| `version` | The newest version |
| `url` | Its setup, under AppVault's `releases/download/` only |
| `size`, `sha256` | What the download must be |

## Safety

- The address is fixed in the code and https; a setup from anywhere but
  AppVault's releases is refused, whatever `apps.json` says.
- The download must match the published size and SHA-256.
- The setup is not signed with a certificate yet, so whoever controls the
  GitHub account controls updates: keep two-factor login on.
- The check is a plain download of a public file. Nothing about the user is
  sent.
