# Apps — Agent Instructions

## Organization Standards

Read and follow:

- https://github.com/Open-Layer/.github/blob/main/AGENTS.md
- https://github.com/Open-Layer/.github/blob/main/CONTRIBUTING.md

Report any inability to access these documents.

## Project Overview

Apps aims to exercise the complete delivery process of
a mobile app, from the source code to Google Play and
the App Store, with a hello world app.

## Proposed Scope

- An Android app that only shows a message.
- An iOS app that only shows a message.
- Builds and checks in GitHub Actions.
- Signed builds for Google Play and the App Store.
- Documentation of the whole process.

The proposed scope requires maintainer approval
before implementation.

## Project-Specific Requirements

- Protect signing keys and store credentials.
- Never commit keystores, certificates, provisioning
  profiles or API keys.
- Do not collect, store or send user data.
- Do not request permissions that the apps do not need.
- Use only fictitious data in tests, screenshots and
  store listings.

## Architecture

Pending approval.

Record decisions in docs/adr/.

## Current Status

The technology stack, architecture, signing,
licensing, and distribution model remain pending.

Do not implement unapproved decisions.
