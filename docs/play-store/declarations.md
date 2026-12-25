# Declarations for Google Play

The answers for the forms of Play Console, for version 1.0.0. A maintainer has to read them, send them from the account of Grupo EFE, S.A., and be responsible for them. They are written in English because the reviewers of Google read them.

The rules were read on 2026-12-24. Google changes them, and the forms can use other words. If a question is not here, answer it with what the [privacy policy](../../apps/website/src/legal/privacy.en.md) says, and add it to this document.

The internal testing track needs none of these answers: Google lets a maintainer start an internal test before the app is set up, and does not ask for the Data safety form while the app is only in that track. The answers are for the other tracks and for production, which [ADR 0002](../adr/0002-distribution-signing-and-release.md) does not have as a goal.

## Before you send it

- [ ] A signed bundle, from the [Release workflow](../releases.md#make-a-signed-version).
- [ ] The app works on a real phone, from the internal testing track.
- [ ] The [website](../../deploy/README.md#website-and-web-app) is online, with the privacy policy.
- [ ] Every answer of this document is still true for the version that you send.

## Store settings

| Field | Answer |
|---|---|
| App or game | App |
| Category | Libraries and Demo |
| Tags | None. Google accepts 5 at most, from its own list. |
| Price | Free |
| Languages | Spanish (Latin America) by default, and English (United States) |
| Email | An address that the maintainer chooses. Anyone can see it, so it does not go in this repository. |
| Website | `https://open-layer.github.io/Apps/es/` |

## App content

| Declaration | Answer | Reason |
|---|---|---|
| Privacy policy | `https://open-layer.github.io/Apps/es/privacy/` | It is public, and it names the app and Grupo EFE, S.A. It has a link to the page in English. |
| Ads | No | There are no ads or libraries of ads. |
| Advertising ID | No | The app does not have the permission `AD_ID`. |
| Sign-in details | All the functions are available without special access | There are no accounts. Add the [instructions for the reviewer](#instructions-for-the-reviewer) if the form lets you. |
| Target age | 18 and over | The app is a test of the delivery process, for the people of the project. |
| Appeals to children | No | |
| News | No | |
| Government | No | |
| Financial features | None | |
| Health | None | |

### Content rating

Choose the category for utilities and other apps.

| Question | Answer |
|---|---|
| Violence, sex, bad language, drugs or gambling in the app | No |
| The users can communicate with each other | No |
| The app shares the location of the user with other users | No |
| The user can buy digital products | No |

### Data safety

| Question | Answer | Reason |
|---|---|---|
| Does the app collect or share data? | No | The app does not have the permission to use the internet, and it stores nothing. |

The form ends there. The page of the app will say that it collects and shares no data.

### Permissions

The app asks for no permission of Android, so Google asks for no declaration about them.

Its bundle has one permission of its own, `net.grupoefe.holamundo.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. The AndroidX library adds it to every app that uses it. It gives access to nothing of the phone, and the user does not see it.

### Instructions for the reviewer

```text
No account is needed. Open Hola Mundo: it shows the text "Hola Mundo". The app has no other screen and no other function. It is a test app that Grupo EFE, S.A. uses to rehearse its delivery process.
```

## Why Google could reject it

- **Limited functionality.** [The rules](https://support.google.com/googleplay/android-developer/answer/9898783?hl=en) do not allow apps that only show a static text or that have no function. This is the expected result, and the maintainer accepted it in [ADR 0001](../adr/0001-scope-stack-and-layout.md).
- **Privacy policy inside the app.** Google [asks for](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) a link to the privacy policy in the page of the app and also inside the app. The app has no link, because its scope is one text.
- **Tests before production.** A personal developer account created after 2023-11-13 [needs](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) a closed test with 12 testers during 14 days before it can ask for production. The internal testing track does not count for it.

If it is rejected, do not change an answer so that it passes. Write the reason below. A change of the app to pass the review needs a new ADR first, because it changes the scope.

## Results

| Date | Version | Track | Result |
|---|---|---|---|
| | | | Not sent yet |
