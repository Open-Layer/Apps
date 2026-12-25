# 0002 — Distribution, signing and release process

- Status: Accepted
- Date: 2026-12-24
- Related issue: [#5](https://github.com/Open-Layer/Apps/issues/5)

## Context

The purpose of Apps is to take the two apps of [ADR 0001](0001-scope-stack-and-layout.md) to the stores with GitHub Actions.

Whoever has the signing keys or the credentials of the stores can publish an update of the app. A build runs the code of many plugins and libraries, and any of them could read what the build can read. OpenSMS decided how to sign an Android app in its [ADR 0031](https://github.com/Open-Layer/OpenSMS/blob/main/docs/adr/0031-signing-in-ci.md). The organization has no decision for iOS, or about uploading to the stores from CI.

The API of Google Play does not accept the first build of an app. A maintainer has to upload it in Play Console ([documentation](https://developers.google.com/android-publisher/edits)).

## Options

- **What CI does:** only build; build and sign, so that a maintainer uploads the files, as in OpenSMS; or also upload to the test tracks.
- **Where it signs:** inside the build, with Gradle and Xcode; or in a separate job that does not run the code of the build.
- **Signature of iOS:** a distribution certificate and a provisioning profile, stored as secrets; or an App Store Connect API key, with which Xcode creates them in the cloud of Apple. The second one has fewer steps, but the key needs the Admin role and it is harder to find out why it fails.
- **Tools to upload:** fastlane or actions of third parties; or scripts in the repository that call the API of Google Play and the tools of Apple.

## Decision

- **Channels:** the internal testing track of Google Play, and TestFlight. Production in the stores is not a goal.
- **Workflow:** `release.yml` starts by hand and only from `main`. For each platform, a first job checks and builds the app without any secret. A second job signs the result, and does not run the code of the build.
- **Approval:** the keys and the credentials are in the environment `release` of GitHub. Only `main` can use it, and only after a member of the team `maintainers` approves each run.
- **Android:** the second job signs the APK and the bundle with `apksigner` and `jarsigner`, as in OpenSMS. The key of the project is what Google calls the upload key, and Google signs what the users install.
- **iOS:** the first job creates an archive without signature. The second one puts the distribution certificate in a keychain that only exists during the job, and exports the `.ipa` with `xcodebuild` and the provisioning profile.
- **Expected keys:** each job fails if the key or the certificate is not the expected one. Their fingerprints are public variables.
- **Upload:** it is off by default. When the maintainer turns it on for a run, the second job also sends the bundle to the internal testing track, with the Google Play Developer API and a service account, and the `.ipa` to App Store Connect, with `altool` and an App Store Connect API key.
- **Tools:** only actions of GitHub, Gradle and Google, pinned by commit, and scripts of this repository. No fastlane and no actions of third parties.
- **Tests:** every pull request tests the script that signs the Android app, with a key that only exists during the test.
- **Versions:** SemVer and Keep a Changelog. Both apps have the same version, and a build number that grows by one in each upload.

## Consequences

- The first build goes to Google Play by hand.
- A pull request cannot test the signature of iOS, because only Apple can create a provisioning profile. The first run with the real certificate can fail and need a fix.
- If `xcodebuild` cannot export an archive that has no signature, the second job has to build the app too. A new ADR would record it.
- The distribution certificate and the provisioning profile expire after one year. A maintainer has to renew them.
- While nobody has published the app, the API of Google Play can accept only draft releases. A maintainer then finishes the release in Play Console.
- The key of the service account does not expire. Workload identity federation would avoid it, and can replace it later.
- Anyone who can read the repository can download the signed files of a run during 30 days.
- An administrator of the repository can skip the approval, because GitHub allows it by default.
- The guide of the releases will say how to create the keys, keep them and use them. It arrives with the workflow.

## Supersedes / Superseded by

None.
