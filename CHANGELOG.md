# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Architecture decision records for the scope, the technology stack and the release process.
- Android app that shows a message, with its checks and builds in CI.
- iOS app that shows the same message. CI builds it for the simulator and archives it without signature.
- Workflow that builds a version of both apps, signs it after a maintainer approves it, and can upload it to the internal testing track of Google Play and to TestFlight. The guide is in `docs/releases.md`.
- Brand, and texts, images and declarations for Google Play and the App Store. They are in `docs/brand`, `docs/play-store` and `docs/app-store`.
- Privacy policy of the apps, in `docs/privacy-policy.md`.
