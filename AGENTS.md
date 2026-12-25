# Apps — Agent Instructions

## Organization Standards

Read and follow:

- https://github.com/Open-Layer/.github/blob/main/AGENTS.md
- https://github.com/Open-Layer/.github/blob/main/CONTRIBUTING.md

Report any inability to access these documents.

## Project Overview

Apps exercises the complete delivery process of a mobile
app, from the source code to Google Play and the App
Store, with a hello world app for Android and iOS. It
also has a web app and a website, which GitHub Pages
publishes.

## Approved Scope

- An Android app and an iOS app. Each one has a single
  screen with the text "Hola Mundo".
- Builds and checks in GitHub Actions.
- Signed builds, and their upload to the internal testing
  track of Google Play and to TestFlight.
- A website with the privacy policy, and a web app with
  the same screen as the other apps. GitHub Pages
  publishes them.
- Documentation of the whole process.

Out of scope: any other functionality, permissions,
stored data, a server and a version for tablets. The apps
of Android and iOS have no network access, and the web
app only loads its own files.

See docs/adr/0001-scope-stack-and-layout.md,
docs/adr/0002-distribution-signing-and-release.md and
docs/adr/0003-website-web-app-and-hosting.md.

## Project-Specific Requirements

- Protect signing keys and store credentials.
- Never commit keystores, certificates, provisioning
  profiles or API keys.
- Never ask for a key, a password or a credential in a
  conversation, and never print one in a log. Only a
  maintainer loads them, as secrets of GitHub.
- Only the jobs of the environment `release` may read
  secrets. The jobs that build the apps must not.
- Do not change the identifier `net.grupoefe.holamundo`.
  It is permanent in the stores.
- Do not collect, store or send user data.
- Do not request permissions that the apps do not need.
- Use only fictitious data in tests, screenshots and
  store listings.

## Architecture

Kotlin with Jetpack Compose for Android, and Swift with
SwiftUI for iOS, without libraries other than the ones of
Android and Apple. React with Vite and TypeScript for the
web app, and Astro for the website.

The Android app is in apps/android, the iOS app in
apps/ios, the web app in apps/web, the website in
apps/website and the documentation in docs.

Before opening a pull request that changes the Android
app, run `./gradlew check assembleDebug assembleRelease
bundleRelease` in apps/android. It needs JDK 17 and the
Android SDK platform 37.0.

If it changes the iOS app, run in apps/ios the two
`xcodebuild` commands of the job `ios` in
.github/workflows/ci.yml. They build the app for the
simulator and archive it without signature, and they
need Xcode 26.3.

Do not add a development team or a signing identity to
the Xcode project. The release workflow signs the app.

If it changes the web app or the website, run `npm run
check` and `npm run build` in its folder. CI uses Node.js
24. A change of apps/web or apps/website in main is
published at once, so the pull request is the only
review. Their addresses start with /Apps/: read the
README of each folder before adding a link or a file.

.github/workflows/release.yml builds, signs and uploads
the versions, with the scripts of apps/android/scripts
and apps/ios/scripts. Only a maintainer starts it and
approves it. If you change a script that signs, run the
`test-sign-release.sh` of its folder, and keep the job
`scripts` of CI passing. See docs/releases.md.

The icon is in docs/brand, and the texts, the images and
the answers for the stores in docs/play-store and
docs/app-store. If an app changes what it does or how it
looks, update them and the privacy policy of
apps/website/src/legal in the same pull request.

Read docs/adr/README.md before changing code. Record new
decisions there.

## Current Status

The scope, the technology stack and the release process
are approved and recorded. The two apps and the release
workflow exist. A test run of the workflow signed the
Android app with the real upload key. The iOS app is not
signed with its certificate yet, and no version is in the
stores.

The web app and the website exist, and GitHub Pages
publishes them from main.

The license remains pending.

Do not implement unapproved decisions.
