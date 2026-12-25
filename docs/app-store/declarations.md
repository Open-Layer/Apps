# Declarations for the App Store

The answers for the forms of App Store Connect, for version 1.0.0. A maintainer has to read them, send them from the account of Grupo EFE, S.A., and be responsible for them. They are written in English because the reviewers of Apple read them.

The rules were read on 2026-12-24. Apple changes them, and the forms can use other words. If a question is not here, answer it with what the [privacy policy](../../apps/website/src/legal/privacy.en.md) says, and add it to this document.

TestFlight needs none of these answers for the internal testers, who are users of the team in App Store Connect. The answers are for the testers from outside the team and for the App Store, which [ADR 0002](../adr/0002-distribution-signing-and-release.md) does not have as a goal.

## Before you send it

- [ ] A build of the [Release workflow](../releases.md#make-a-signed-version), which TestFlight already shows.
- [ ] The app works on a real iPhone, from TestFlight.
- [ ] The [website](../../deploy/README.md#website-and-web-app) is online, with the privacy policy and the page of support.
- [ ] Every answer of this document is still true for the version that you send.

## App information

| Field | Answer |
|---|---|
| Name and subtitle | The ones of [the texts](README.md#texts) |
| Bundle ID | `net.grupoefe.holamundo` |
| SKU | `holamundo` |
| Primary language | Spanish (Mexico). Add English (U.S.). |
| Primary category | Utilities |
| Secondary category | None |
| Content rights | The app does not contain, show or access content of third parties. |
| Price | Free |
| Availability | All the countries and regions, or the ones that the maintainer chooses. |

App Store Connect can also ask questions about the account, such as the trader status for the European Union. They are not about this app, and their answers do not go in this repository.

### Age rating

Answer "None" or "No" to every question. The app has nothing of the [categories of Apple](https://developer.apple.com/help/app-store-connect/reference/age-ratings-values-and-definitions): In-App Controls, Capabilities, Mature Themes, Medical or Wellness, Sexuality or Nudity, Violence, and Chance-Based Activities. In **Age Categories and Override**, choose **Not Applicable**. The result is 4+.

## App privacy

| Question | Answer | Reason |
|---|---|---|
| Privacy Policy URL | The one of each language, in [the addresses](README.md#addresses) | Apple asks for it also when the app collects nothing. |
| Do you or your third-party partners collect data from this app? | No, we do not collect data from this app | The app does not connect to the internet, and it stores nothing. |

The form ends there. The page of the app will say "Data Not Collected".

## Version information

| Field | Answer |
|---|---|
| Screenshots | The ones of [the images](README.md#images) |
| Promotional text, description and keywords | The ones of [the texts](README.md#texts) |
| Support URL and Marketing URL | The ones of each language, in [the addresses](README.md#addresses) |
| Version | 1.0.0 |
| Copyright | `2026 Grupo EFE, S.A.` |
| Build | The one that the Release workflow uploaded |

The first version has no text for "What's New".

### Export compliance

App Store Connect does not ask about encryption, because the build says that it uses none that needs a declaration: `ITSAppUsesNonExemptEncryption` is `NO` in the project.

### App Review information

| Field | Answer |
|---|---|
| Sign-in required | No |
| Contact | The name, the phone and the email of the maintainer. Only Apple sees them, and they do not go in this repository. |

Notes:

```text
No account is needed. Open Hola Mundo: it shows the text "Hola Mundo". The app has no other screen and no other function, and it does not connect to the internet. It is a test app that Grupo EFE, S.A. uses to rehearse its delivery process.
```

## TestFlight

The internal testers need no review and no text. Up to 100 users of the team can install each build, during 90 days.

The testers from outside the team need a review of the first build by Apple, a feedback email that the maintainer chooses, and these texts.

Beta App Description:

```text
Hola Mundo is a test app of Grupo EFE, S.A. It has a single screen, which shows the message "Hola Mundo".
```

What to Test:

```text
Open the app and check that it shows the message "Hola Mundo", in light mode and in dark mode.
```

## Why Apple could reject it

- **Minimum functionality.** [Guideline 4.2](https://developer.apple.com/app-store/review/guidelines/#minimum-functionality) asks for an app that is useful and more than a static page. This is the expected result, and the maintainer accepted it in [ADR 0001](../adr/0001-scope-stack-and-layout.md).
- **Tests and demos.** [Guideline 2.2](https://developer.apple.com/app-store/review/guidelines/#beta-testing) sends the demos, the betas and the trial versions to TestFlight, and not to the App Store. It also asks the apps that go to the testers from outside the team to follow all the guidelines.
- **Privacy policy inside the app.** [Guideline 5.1.1](https://developer.apple.com/app-store/review/guidelines/#data-collection-and-storage) asks for a link to the privacy policy in App Store Connect and also inside the app. The app has no link, because its scope is one text.

If it is rejected, do not change an answer so that it passes. Write the reason below. A change of the app to pass the review needs a new ADR first, because it changes the scope.

## Results

| Date | Version | Where | Result |
|---|---|---|---|
| | | | Not sent yet |
