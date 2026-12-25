# 0001 — Scope, technology stack and repository layout

- Status: Accepted, partly superseded by [ADR 0003](0003-website-web-app-and-hosting.md)
- Date: 2026-12-24
- Related issue: [#4](https://github.com/Open-Layer/Apps/issues/4)

## Context

Apps exists to exercise the complete delivery process of a mobile app with GitHub Actions: build, checks, signing and upload to Google Play and the App Store. What the app does is not important. The stores will probably reject it for production, because it has no functionality, and the maintainer accepts it.

Google Play requires new apps to target Android 16 (API 36) since 2026-08-31 ([requirement](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)). Apple requires apps to be built with Xcode 26 or later since 2026-04-28 ([requirement](https://developer.apple.com/news/upcoming-requirements/)).

## Options

- **Two native apps.** Kotlin with Jetpack Compose, and Swift with SwiftUI. There is nothing between the code and the tools of each store, and the Android part is the same as in OpenSMS. There are two codebases, which costs nothing for an app that only shows a message.
- **Flutter.** One codebase. It needs its SDK on every computer and in CI, and the organization has not used it.
- **React Native with Expo.** One codebase in TypeScript. It has more parts, and its usual path builds on the servers of Expo and not in GitHub Actions.
- **Kotlin Multiplatform.** It shares Kotlin with OpenSMS, but the iOS part is harder to configure.

## Decision

**Scope**

- An Android app and an iOS app. Each one has a single screen with the text "Hola Mundo".
- No network access, permissions, accounts, analytics or stored data.
- Out of scope: any other functionality, a server, a website and a version for tablets.

**Technology**

- Android: Kotlin, Jetpack Compose with Material 3, and Gradle Kotlin DSL with a version catalog. `minSdk` 29, `targetSdk` 36 and `compileSdk` 37. The versions of the tools are the ones that OpenSMS uses on this date.
- iOS: Swift and SwiftUI, in an Xcode project without packages. It is only for iPhone, with iOS 17.0 or later. CI and the computers of the maintainers use Xcode 26.3.
- No libraries other than the ones of Android and Apple.

**Layout**

| Folder | Content |
|---|---|
| `apps/android/` | The Android app. It is a complete Gradle project, with its own `gradlew`. |
| `apps/ios/` | The iOS app. It is a complete Xcode project. |
| `docs/` | The documentation and the ADRs. |

The root only has the files that GitHub, the editors and the agents look for there.

**Identifier**

- `net.grupoefe.holamundo` is the application ID of Android and the bundle identifier of iOS.
- The name on the phone is "Hola Mundo".

**Tests**

- Every pull request runs Android Lint, builds the debug and release versions of the Android app, builds the iOS app for the simulator and archives it.
- There are no unit or interface tests, because the apps have no logic.

**License**

- The license stays pending. Public visibility does not allow anyone to redistribute the code.

## Consequences

- A change of the message has to be made twice.
- The identifier is permanent. After the first upload, no other app can use it in Google Play or in the App Store.
- The iOS app needs a Mac to build. The macOS runners of GitHub are free for public repositories.
- When Apple requires a later Xcode, CI has to move to a newer runner image.
- If the project becomes a real app, a new ADR has to decide its scope and its tests.

## Supersedes / Superseded by

[ADR 0003](0003-website-web-app-and-hosting.md) adds a website and a web app to the scope, with their tools.
