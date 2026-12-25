# Apps

Hello world apps for Android, iOS and the web that exercise the complete delivery process, from GitHub Actions to Google Play, the App Store and GitHub Pages.

> **Status:** the three apps and the website build. A workflow can sign and upload the apps of Android and iOS, and another one publishes the web app and the website, which are online. No version is in the stores yet.

## What it is

Each app has a single screen with the text "Hola Mundo". The goal is everything around it: building and checking the apps in GitHub Actions, signing them after a maintainer approves it, and sending them to the internal testing track of Google Play and to TestFlight. The [web app](https://open-layer.github.io/Apps/app/) and the [website](https://open-layer.github.io/Apps/) go to GitHub Pages.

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

### iOS

You need a Mac with Xcode 26.3. The project is in `apps/ios/`. Open `HolaMundo.xcodeproj` in Xcode and run it in a simulator, or build it in the terminal:

```bash
cd apps/ios
```

```bash
xcodebuild build -project HolaMundo.xcodeproj -scheme HolaMundo -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
```

The project has no development team. To run the app on a real iPhone, choose your team in Xcode and do not commit that change.

### Web app

You need Node.js 22.12 or later. The project is in `apps/web/`, with React and Vite:

```bash
cd apps/web
```

```bash
npm ci
```

```bash
npm run dev
```

`npm run check` finds the errors of the types, and `npm run build` creates the files to publish.

### Website

You need Node.js 22.23.4 or later. The project is in `apps/website/`, with Astro, and it has the same commands as the web app.

## Release

A maintainer starts the [Release workflow](.github/workflows/release.yml) by hand. It builds both apps without any secret. Then, after the team `maintainers` approves the run, it signs them in separate jobs, and it can upload them to the internal testing track of Google Play and to TestFlight.

[docs/releases.md](docs/releases.md) says how to create the keys, configure GitHub and publish a version.

The web app and the website have no approval of their own. The [Pages workflow](.github/workflows/pages.yml) publishes them when a change of their folders reaches `main`, as [deploy/README.md](deploy/README.md#website-and-web-app) explains.

## Repository

| Folder | Content |
|---|---|
| `apps/android/` | The Android app, with Kotlin and Jetpack Compose. |
| `apps/ios/` | The iOS app, with Swift and SwiftUI. |
| `apps/web/` | The [web app](apps/web/README.md), with React and Vite. |
| `apps/website/` | The [website](apps/website/README.md), with Astro. |
| `docs/` | The [documentation](docs/README.md) and the [architecture decisions](docs/adr/README.md). |
| `docs/brand/` | The [icon and its colors](docs/brand/README.md). |
| `docs/play-store/` | The [texts and images for Google Play](docs/play-store/README.md). |
| `docs/app-store/` | The [texts and images for the App Store](docs/app-store/README.md). |

## Contributing

Read [AGENTS.md](AGENTS.md) and the [contribution standards](https://github.com/Open-Layer/.github/blob/main/CONTRIBUTING.md) of Open-Layer.

Public visibility does not allow anyone to redistribute the code. The license is pending.
