# Releases and the signing keys

How to create the keys of Apps, keep them, sign a version with them and send it to the stores. The decisions are in [ADR 0002](adr/0002-distribution-signing-and-release.md).

The project has two kinds of secrets:

- **The ones that sign.** The upload key of Android, and the distribution certificate of iOS with its provisioning profile. They prove that a build comes from this project.
- **The ones that upload.** A service account of Google, and an App Store Connect API key. They let CI send a signed build to the test tracks.

Google signs again what the testers install, with a key that only Google has. Apple does the same in the App Store.

Only a maintainer creates and keeps these secrets. Never put a key, a certificate, a profile or a password in the repository, an issue, a message or a conversation with an AI assistant.

The steps of the stores come from their documentation, read on 2026-12-24. Nobody has tried them with this project until its first version is in the stores. The workflow signed the Android app with the real upload key for the first time on 2026-12-25.

## What you need

- A Mac with Xcode 26.3, Java 17 and the [command line of GitHub](https://cli.github.com), with the account of a maintainer.
- A developer account of Google Play, and a membership of the Apple Developer Program.
- A password manager.
- A folder outside the repository for all the files of this guide.

  ```bash
  mkdir -m 700 ~/HolaMundo-keys
  ```

## Android

### Create the upload key

Only once.

1. Create a password of 20 characters or more in the password manager, only with letters without accents and numbers.
2. Create the key. It asks for the password twice and does not show it. The key lasts 30 years.

   ```bash
   keytool -genkeypair -storetype PKCS12 -keystore ~/HolaMundo-keys/android-upload.p12 -alias upload -keyalg RSA -keysize 4096 -validity 10950 -dname "CN=Hola Mundo, O=Grupo EFE\, S.A."
   ```

3. Save its certificate, which is public. The fingerprint of the key comes from it.

   ```bash
   keytool -exportcert -keystore ~/HolaMundo-keys/android-upload.p12 -alias upload -file ~/HolaMundo-keys/android-upload.crt
   ```

4. Keep a copy of the folder outside this computer. The password stays in the password manager, and never next to the key.

### Create the app in Play Console

1. In [Play Console](https://play.google.com/console), choose **Create app**.
2. Write the name "Hola Mundo". Choose Spanish (Latin America) as the default language, **App** and **Free**, and write a contact email address. If Play Console asks for the package name, it is `net.grupoefe.holamundo`. If it does not, the first build sets it.
3. Accept the declarations and the terms of Play App Signing, and create the app.

Keep the app signing key that Google creates. The key of this project is only the upload key.

The internal testing track needs nothing else. The texts and images of the page of the store, and the answers for the other forms of Play Console, are in [Google Play](play-store/README.md).

### Create the service account

CI uses it to upload. Skip it if a maintainer always uploads by hand.

1. In [Google Cloud Console](https://console.cloud.google.com), choose or create a project, and enable the **Google Play Developer API**.
2. In **IAM & Admin > Service Accounts**, create a service account. It needs no role in the project.
3. Open the service account. In **Keys**, add a key of the type JSON. Move the file that the browser downloads to `~/HolaMundo-keys/play-service-account.json`.
4. In Play Console, open **Users and permissions** and invite the email address of the service account. Give it access only to "Hola Mundo", with the permission to release apps to testing tracks.

Google can take some hours to apply the permission.

## iOS

### Register the identifier

In the [developer account](https://developer.apple.com/account), open **Certificates, Identifiers & Profiles > Identifiers** and register an App ID of the type **App**, with the explicit bundle ID `net.grupoefe.holamundo` and no capabilities.

### Create the distribution certificate

A team can have few distribution certificates. If the team already has one and this Mac has its private key, use it and go to step 2.

1. In Xcode, open **Settings > Accounts**, choose the team and **Manage Certificates**. Add an **Apple Distribution** certificate.
2. Create a password of 20 characters or more in the password manager.
3. In the app Keychain Access, open **My Certificates** in the login keychain. Choose the certificate "Apple Distribution", export it as `~/HolaMundo-keys/ios-distribution.p12` and write that password. The file has the certificate and its private key.
4. In **Certificates, Identifiers & Profiles > Certificates**, open the same certificate and download it as `~/HolaMundo-keys/ios-distribution.cer`. This file is public, and the fingerprint comes from it.

### Create the provisioning profile

1. In **Certificates, Identifiers & Profiles > Profiles**, add a profile of the type **App Store Connect**, under Distribution.
2. Choose the App ID `net.grupoefe.holamundo` and the distribution certificate, and write the name "Hola Mundo App Store".
3. Download it as `~/HolaMundo-keys/HolaMundo_App_Store.mobileprovision`.

The certificate and the profile expire after one year. Repeat these steps, and the ones of [Configure GitHub](#configure-github), before that date.

### Create the app in App Store Connect

In [App Store Connect](https://appstoreconnect.apple.com), open **Apps** and add a new app for iOS. Choose Spanish (Mexico) as the primary language and the bundle ID `net.grupoefe.holamundo`, and write the SKU `holamundo`. The name has to be different from the ones of all the other apps of the App Store, so it is "Hola Mundo Grupo EFE".

TestFlight needs nothing else for the testers of the team. The texts and images of the page of the store, and the answers for the other forms of App Store Connect, are in [App Store](app-store/README.md).

### Create the API key

CI uses it to upload. Skip it if a maintainer always uploads by hand.

1. In App Store Connect, open **Users and Access > Integrations > App Store Connect API**. The first time, the account holder has to request the access.
2. In **Team Keys**, generate a key with the access **Developer**.
3. Download the key, which Apple only offers once, and move it.

   ```bash
   mv ~/Downloads/AuthKey_*.p8 ~/HolaMundo-keys/
   ```

4. Copy the **Key ID** of the key and the **Issuer ID** of the page to the password manager.

## Configure GitHub

Only once, and in this order. The approval has to exist before the keys arrive.

1. Create the environment `release`. The team `maintainers` has to approve each use.

   ```bash
   echo "{\"reviewers\":[{\"type\":\"Team\",\"id\":$(gh api orgs/Open-Layer/teams/maintainers -q .id)}],\"deployment_branch_policy\":{\"protected_branches\":false,\"custom_branch_policies\":true}}" | gh api -X PUT repos/Open-Layer/Apps/environments/release --input - --silent
   ```

2. Allow only the branch `main`.

   ```bash
   gh api -X POST repos/Open-Layer/Apps/environments/release/deployment-branch-policies -f name=main -f type=branch --silent
   ```

3. Send the upload key of Android. GitHub encrypts each secret, and nobody can read it again there.

   ```bash
   base64 < ~/HolaMundo-keys/android-upload.p12 | gh secret set ANDROID_KEYSTORE_BASE64 --env release -R Open-Layer/Apps
   ```

4. Send its password. The command asks for it and does not show it.

   ```bash
   gh secret set ANDROID_KEYSTORE_PASSWORD --env release -R Open-Layer/Apps
   ```

5. Save its fingerprint, which is public. With it, CI rejects any other key.

   ```bash
   gh variable set ANDROID_CERTIFICATE_SHA256 --env release -R Open-Layer/Apps --body "$(shasum -a 256 ~/HolaMundo-keys/android-upload.crt | cut -c1-64)"
   ```

6. Send the distribution certificate of iOS.

   ```bash
   base64 < ~/HolaMundo-keys/ios-distribution.p12 | gh secret set IOS_CERTIFICATE_BASE64 --env release -R Open-Layer/Apps
   ```

7. Send its password.

   ```bash
   gh secret set IOS_CERTIFICATE_PASSWORD --env release -R Open-Layer/Apps
   ```

8. Send the provisioning profile.

   ```bash
   base64 < ~/HolaMundo-keys/HolaMundo_App_Store.mobileprovision | gh secret set IOS_PROVISIONING_PROFILE_BASE64 --env release -R Open-Layer/Apps
   ```

9. Save the fingerprint of the certificate.

   ```bash
   gh variable set IOS_CERTIFICATE_SHA256 --env release -R Open-Layer/Apps --body "$(shasum -a 256 ~/HolaMundo-keys/ios-distribution.cer | cut -c1-64)"
   ```

10. Save the team. The command asks for the Team ID, which has 10 letters and numbers and is in **Membership details** of the developer account.

    ```bash
    gh variable set APPLE_TEAM_ID --env release -R Open-Layer/Apps
    ```

These steps are only for the uploads from CI:

11. Send the key of the service account of Google.

    ```bash
    gh secret set PLAY_SERVICE_ACCOUNT_JSON --env release -R Open-Layer/Apps < ~/HolaMundo-keys/play-service-account.json
    ```

12. Send the App Store Connect API key.

    ```bash
    base64 -i ~/HolaMundo-keys/AuthKey_*.p8 | gh secret set APP_STORE_CONNECT_API_KEY_BASE64 --env release -R Open-Layer/Apps
    ```

13. Send its Key ID. The command asks for it.

    ```bash
    gh secret set APP_STORE_CONNECT_KEY_ID --env release -R Open-Layer/Apps
    ```

14. Send its Issuer ID.

    ```bash
    gh secret set APP_STORE_CONNECT_ISSUER_ID --env release -R Open-Layer/Apps
    ```

Check the names of what GitHub has. It never shows the values of the secrets.

```bash
gh secret list --env release -R Open-Layer/Apps
```

```bash
gh variable list --env release -R Open-Layer/Apps
```

## Make a signed version

1. In a pull request, change the version with [SemVer](https://semver.org) in the three apps, add 1 to the build number of the ones of Android and iOS, and move the changes of `CHANGELOG.md` to the new version. The stores do not accept the same build number twice.

   | App | File | Version | Build number |
   |---|---|---|---|
   | Android | `apps/android/app/build.gradle.kts` | `versionName` | `versionCode` |
   | iOS | `apps/ios/Version.xcconfig` | `MARKETING_VERSION` | `CURRENT_PROJECT_VERSION` |
   | Web | `apps/web/package.json` | `version` | None |

   Change the version of the web app with `npm version 1.0.1 --no-git-tag-version` in `apps/web`, so that its lock file changes too. GitHub Pages publishes it when the pull request reaches `main`, without this workflow: see [the deployment guide](../deploy/README.md#website-and-web-app).

2. When it is in `main`, start the workflow. This signs both apps and uploads nothing.

   ```bash
   gh workflow run release.yml -R Open-Layer/Apps
   ```

3. Wait for the jobs that build, which run all the checks. Then open the run in the [Actions tab](https://github.com/Open-Layer/Apps/actions/workflows/release.yml), choose **Review deployments** and approve it. Check first that the commit is the one that you want.
4. Download the signed files. GitHub deletes them after 30 days, and until then anyone who can read the repository can download them.

   ```bash
   gh run download -R Open-Layer/Apps -n android-signed -n ios-signed -D ~/Downloads/holamundo
   ```

5. Each folder has a file `SHA256SUMS`. Check the files with it.

   ```bash
   cd ~/Downloads/holamundo/android-signed && shasum -a 256 -c SHA256SUMS
   ```

   ```bash
   cd ~/Downloads/holamundo/ios-signed && shasum -a 256 -c SHA256SUMS
   ```

To sign only one app, add `-f platform=android` or `-f platform=ios` to the command of the step 2.

## Publish to the test tracks

A maintainer decides when.

### The first version, by hand

The API of Google Play does not accept the first build of an app, so this is the only way for it.

**Google Play**

1. In Play Console, open the app and its internal testing track, and create a release.
2. Upload `holamundo-1.0.0.aab`, write a name and the notes of the release, and start the rollout to internal testing.
3. In the testers of the track, create a list with the email addresses of the Google accounts of the testers, and copy the link.
4. Open the link on an Android phone with one of those accounts, accept the test and install the app from Google Play.

**TestFlight**

1. Install the app [Transporter](https://apps.apple.com/app/transporter/id1450874784) on the Mac and sign in with the Apple account.
2. Add `holamundo-1.0.0.ipa` and deliver it.
3. In App Store Connect, open the app and **TestFlight**. The build appears when Apple finishes processing it, after some minutes.
4. Create a group of internal testing, and add the testers and the build. The testers are users of the team in App Store Connect.
5. On an iPhone, install the app TestFlight, accept the invitation and install the app.

### The next versions, from CI

After [Make a signed version](#make-a-signed-version), start the workflow with the upload. A maintainer approves it in the same way.

```bash
gh workflow run release.yml -R Open-Layer/Apps -f upload=true
```

The log of each job says what the store answered. Google Play has the release in the internal testing track at once. TestFlight shows the build after Apple processes it, and the internal testers of its group receive it.

## If something goes wrong

| Problem | What to do |
|---|---|
| CI says that it is not the key or the certificate of the project | The secret and the fingerprint are of different files. Send again the one of the folder of the keys. Do not change the fingerprint so that it passes. |
| CI says that the password, the certificate or the profile is not valid | Repeat its step of [Configure GitHub](#configure-github). |
| CI says that the profile does not include the certificate, or that it is of another team or app | Create the profile again with the certificate of the project and the App ID `net.grupoefe.holamundo`. |
| CI says that the profile expired | Create a certificate and a profile again, and repeat the steps 6 to 9 of [Configure GitHub](#configure-github). |
| A job of iOS ends after 15 minutes without starting, and says that no runner acquired it | GitHub had no macOS runner free. Open the run in the Actions tab and choose **Re-run failed jobs**. |
| `xcodebuild` cannot export the archive | Read the end of the log. If it cannot sign an archive that has no signature, [ADR 0002](adr/0002-distribution-signing-and-release.md) says what changes. |
| Google does not accept the key of the service account | The key was deleted, or the secret is another file. Create a key and repeat the step 11. |
| Google Play answers 403 | The service account has no permission for the app in **Users and permissions**, or Google has not applied it yet. |
| Google Play answers 404 | The app does not exist in Play Console with this package name, or nobody has uploaded its first build by hand. |
| Google Play says that the version code was used | Add 1 to `versionCode` in a pull request. |
| Google Play only accepts draft releases | Nobody has published the app yet. Run the command below this table, and finish each release in Play Console. |
| App Store Connect answers 401 | The Key ID, the Issuer ID and the key are not of the same API key, or it was revoked. Repeat the steps 12 to 14. |
| App Store Connect says that the build number was used | Add 1 to `CURRENT_PROJECT_VERSION` in a pull request. |
| A key is lost, or somebody else could have it | Delete its secrets of the environment. Then ask Google to reset the upload key in the page of Play App Signing, revoke the certificate or the API key in the Apple account, or delete the key of the service account. Create it again and configure GitHub again. The testers do not notice it. |

```bash
gh variable set PLAY_RELEASE_STATUS --env release -R Open-Layer/Apps --body draft
```

CI tests the scripts that sign in each pull request, with keys that only exist during the test:

- `apps/android/scripts/test-sign-release.sh` signs the Android app, and checks that a different key is rejected. It needs `ANDROID_HOME`, and `./gradlew assembleRelease bundleRelease` before it.
- `apps/ios/scripts/test-sign-release.sh` cannot sign the iOS app, because only Apple can create a certificate and a profile that `xcodebuild` accepts. It checks every step before that one, and that the wrong certificates and profiles are rejected. It needs a Mac and the archive of the app. While it runs, it adds a keychain and a profile to the ones of the user, and it removes them.

So the first run of the workflow with the real certificate is also the first time that `xcodebuild` signs the iOS app.

## Sources

- Google: [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756?hl=en), [testing tracks](https://support.google.com/googleplay/android-developer/answer/9845334?hl=en), [Google Play Developer API](https://developers.google.com/android-publisher/getting_started) and [service accounts](https://developers.google.com/identity/protocols/oauth2/service-account#httprest).
- Apple: [upload builds](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds), [App Store Connect API](https://developer.apple.com/help/app-store-connect/get-started/app-store-connect-api) and [TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview).
- GitHub: [sign Xcode applications](https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications).
