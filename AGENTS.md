# Apps — Agent Instructions

## Organization Standards

Read and follow:

- https://github.com/Open-Layer/.github/blob/main/AGENTS.md
- https://github.com/Open-Layer/.github/blob/main/CONTRIBUTING.md

Report any inability to access these documents.

## Project Overview

Apps exercises the complete delivery process of a mobile
app, from the source code to Google Play and the App
Store, with a hello world app for Android and iOS.

## Approved Scope

- An Android app and an iOS app. Each one has a single
  screen with the text "Hola Mundo".
- Builds and checks in GitHub Actions.
- Signed builds, and their upload to the internal testing
  track of Google Play and to TestFlight.
- Documentation of the whole process.

Out of scope: any other functionality, network access,
permissions, stored data, a server, a website and a
version for tablets.

See docs/adr/0001-scope-stack-and-layout.md and
docs/adr/0002-distribution-signing-and-release.md.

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
Android and Apple.

The Android app will be in apps/android, the iOS app in
apps/ios and the documentation in docs.

Read docs/adr/README.md before changing code. Record new
decisions there.

## Current Status

The scope, the technology stack and the release process
are approved and recorded. The apps and the release
workflow do not exist yet.

The license remains pending.

Do not implement unapproved decisions.
