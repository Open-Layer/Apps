# App Store

The texts and images of the page of Hola Mundo in the App Store go in this folder. The app is not in the App Store yet.

[ADR 0002](../adr/0002-distribution-signing-and-release.md) only takes the app to TestFlight, for the testers of the team. That needs the name of the app and nothing else of this folder. The rest is for the day that a maintainer sends the app to review, to see that part of the process. The [declarations](declarations.md) say what to answer then in App Store Connect, and why Apple will probably reject the app.

## Addresses

| Field | Spanish | English |
|---|---|---|
| Support URL | `https://open-layer.github.io/Apps/es/support/` | `https://open-layer.github.io/Apps/support/` |
| Marketing URL | `https://open-layer.github.io/Apps/es/` | `https://open-layer.github.io/Apps/` |
| Privacy Policy URL | `https://open-layer.github.io/Apps/es/privacy/` | `https://open-layer.github.io/Apps/privacy/` |

They are pages of the [website](../../apps/website/README.md), which GitHub Pages publishes. The website must be online before the app goes to review.

## Texts

| File, in `es/` and `en/` | Field in App Store Connect | Limit |
|---|---|---|
| `name.txt` | Name | 30 characters |
| `subtitle.txt` | Subtitle | 30 |
| `promotional-text.txt` | Promotional Text | 170 |
| `description.txt` | Description | 4,000 |
| `keywords.txt` | Keywords | 100 bytes |

Copy them as they are. App Store Connect does not read Markdown, so each paragraph is in one line. The keywords have commas and no spaces between them, so that all the bytes are for words.

`es/` is for Spanish (Mexico), which is the primary language because the message of the app is in Spanish. `en/` is for English (U.S.).

The name has to be different from the ones of all the other apps of the App Store, so it is not only "Hola Mundo". If App Store Connect says that another app has it, choose another one and change `name.txt`. The name on the phone is always "Hola Mundo".

The texts do not name Android or Google Play, because [the guidelines of Apple](https://developer.apple.com/app-store/review/guidelines/#accurate-metadata) do not allow the names of other platforms or stores in them.

## Images

| Folder, in `es/` and `en/` | Size | Field in App Store Connect |
|---|---|---|
| `1320x2868/` | 1320 x 2868 | Screenshots for iPhone with Dynamic Island (large display) |
| `1206x2622/` | 1206 x 2622 | Screenshots for iPhone with Dynamic Island (medium display) |

Each folder has `1-light.png` and `2-dark.png`, in that order. The app has one screen, and they show it in light mode and in dark mode.

Apple [asks for](https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications) at least one screenshot for the medium display. The ones for the large display are here because, without them, Apple asks for others for the older large iPhones, the ones with Face ID. Apple makes the screenshots of the other iPhones from these. The images cannot have transparency.

From April 2027, the apps built with the iOS 27.1 SDK or later will also need screenshots for iPhone Duo.

There is no icon in this folder, because App Store Connect takes it from the build.

To create the images again, you need a Mac with Xcode:

1. Open the app in the simulator of an iPhone 17, never on a real phone. Its screen is the medium display, and the script expects captures of 1206 x 2622 with a status bar of 186 pixels.
2. Save the capture in light mode.

   ```bash
   xcrun simctl ui booted appearance light
   ```

   ```bash
   xcrun simctl io booted screenshot docs/app-store/source/light.png
   ```

3. Do the same in dark mode, and go back to light mode.

   ```bash
   xcrun simctl ui booted appearance dark
   ```

   ```bash
   xcrun simctl io booted screenshot docs/app-store/source/dark.png
   ```

4. Run the script from the root of the repository. It cuts the status bar and adds the titles, which are at its start. It also creates the images for [Google Play](../play-store/README.md).

   ```bash
   swift docs/brand/source/render.swift
   ```

## Rules

- Only write about what the submitted version does. If the app changes, change the texts and the declarations too.
- The screenshots only show the app, in a simulator.
- The icon and its colors are in [brand](../brand/README.md).
- Never add keys, passwords or data of the developer account.
