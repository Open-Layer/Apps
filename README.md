# Apps

Hello world apps for Android and iOS that exercise the complete delivery process, from GitHub Actions to Google Play and the App Store.

> **Status:** the Android app builds. The iOS app and the release workflow do not exist yet.

## What it is

Each app has a single screen with the text "Hola Mundo". The goal is everything around it: building and checking the apps in GitHub Actions, signing them after a maintainer approves it, and sending them to the internal testing track of Google Play and to TestFlight.

The stores will probably reject the apps for production, because they have no functionality. That is expected.

## Build

### Android

You need JDK 17 and the Android SDK with platform 37.0. The project is in `apps/android/`:

```bash
cd apps/android
```

```bash
./gradlew assembleDebug
```

```bash
./gradlew check
```

The debug build has the identifier `net.grupoefe.holamundo.debug`, so it can be on a phone together with the version of Google Play.

## Repository

| Folder | Content |
|---|---|
| `apps/android/` | The Android app, with Kotlin and Jetpack Compose. |
| `apps/ios/` | The iOS app, with Swift and SwiftUI. Not created yet. |
| `docs/` | The [documentation](docs/README.md) and the [architecture decisions](docs/adr/README.md). |

## Contributing

Read [AGENTS.md](AGENTS.md) and the [contribution standards](https://github.com/Open-Layer/.github/blob/main/CONTRIBUTING.md) of Open-Layer.

Public visibility does not allow anyone to redistribute the code. The license is pending.
