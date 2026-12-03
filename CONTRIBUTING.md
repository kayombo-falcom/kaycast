# Contributing to KayCast

Thanks for helping improve KayCast. This guide keeps the code consistent and reviews quick.

## Setup

Follow [Getting started](README.md#getting-started) in the README, then confirm everything passes:

```powershell
flutter analyze
flutter test
```

## Branches

| Branch | Purpose |
| --- | --- |
| `main` | Always builds and runs. Releases are tagged here. |
| `development` | Finished features waiting for the next release. |
| `feature/<name>` | One task, for example `feature/favorites`. |
| `fix/<name>` | One bug fix. |

Open pull requests into `development`.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org):

```
feat(player): add full screen with the F key
fix(catalog): hide channels without streams
docs: update setup steps
```

## Code style

- Follow the folder rules in [docs/architecture.md](docs/architecture.md).
- File and folder names in `snake_case`; one public widget or class per file.
- A feature's `presentation` code may use its `domain`, never another feature's `data`.
- Shared code goes in `core/` or `shared/`.
- Run `dart format .` before committing.
- Add or update tests in `test/`, using the same folder path as the code.

## Updating tools and packages

Use the latest **stable** versions only. Full policy: [docs/PROJECT_PLAN.md](docs/PROJECT_PLAN.md#1b-versions-and-updates).

```powershell
flutter channel stable
flutter upgrade          # every 1 to 2 months
flutter pub outdated     # see which packages have new versions
flutter pub upgrade      # minor updates
```

Always commit `pubspec.lock`. Merge Dependabot pull requests only when the build is green.

## Pull requests

1. Keep each pull request to one change.
2. Fill in the pull request template.
3. Make sure the CI build is green.
4. Add screenshots for any visible UI change.

## Reporting bugs

Use the **Bug report** issue template and include your Windows version, the channel name and the steps to reproduce.
