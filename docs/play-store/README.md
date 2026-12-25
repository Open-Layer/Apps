# Google Play

The texts and images of the page of Hola Mundo in Google Play go in this folder. The app is not in Google Play yet.

[ADR 0002](../adr/0002-distribution-signing-and-release.md) only takes the app to the internal testing track. That track needs the name of the app and nothing else of this folder. The rest is for the day that a maintainer sends the app to review, to see that part of the process. The [declarations](declarations.md) say what to answer then, and why Google will probably reject the app.

## Addresses

| Field | Spanish | English |
|---|---|---|
| Website | `https://open-layer.github.io/Apps/es/` | `https://open-layer.github.io/Apps/` |
| Privacy policy | `https://open-layer.github.io/Apps/es/privacy/` | `https://open-layer.github.io/Apps/privacy/` |
| Support | `https://open-layer.github.io/Apps/es/support/` | `https://open-layer.github.io/Apps/support/` |

They are pages of the [website](../../apps/website/README.md), which GitHub Pages publishes. The website must be online before the app goes to review.

## Texts

| File, in `es/` and `en/` | Field in Google Play | Limit |
|---|---|---|
| `title.txt` | App name | 30 characters |
| `short-description.txt` | Short description | 80 |
| `full-description.txt` | Full description | 4,000 |

Copy them as they are. Google Play does not read Markdown, so each paragraph is in one line. It has [rules for these texts](https://support.google.com/googleplay/android-developer/answer/9898842?hl=en): no emojis, lists of keywords, prices or comparisons with other apps.

Spanish (Latin America) is the default language, because the message of the app is in Spanish. English (United States) is the second one.

## Images

| File | Size | Field in Google Play |
|---|---|---|
| `icon.png` | 512 x 512 | App icon |
| `es/feature-graphic.png`, `en/feature-graphic.png` | 1024 x 500 | Feature graphic |
| `es/1-light.png` and `es/2-dark.png`, and the same in `en/` | 1080 x 1920 | Phone screenshots, in that order |

Google has [rules for these images](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en): at least 2 phone screenshots, no transparency, except in the icon, and no words such as "free", "new" or "best".

The app has one screen. The two screenshots show it with the light theme and with the dark one.

To create the images again, you need a Mac with Xcode and the Android SDK:

1. Open an emulator, never a real phone, and install a debug build.

   ```bash
   cd apps/android && ./gradlew installDebug
   ```

2. Set the size of the screen, and use the navigation by gestures. The script expects captures of 1080 x 1887 with a status bar of 63 pixels.

   ```bash
   adb shell wm size 1080x1887
   ```

3. Open the app with the light theme, and save the capture.

   ```bash
   adb shell cmd uimode night no
   ```

   ```bash
   adb exec-out screencap -p > docs/play-store/source/light.png
   ```

4. Do the same with the dark theme.

   ```bash
   adb shell cmd uimode night yes
   ```

   ```bash
   adb exec-out screencap -p > docs/play-store/source/dark.png
   ```

5. Put the emulator back as it was.

   ```bash
   adb shell cmd uimode night no && adb shell wm size reset
   ```

6. Run the script from the root of the repository. It cuts the status bar and adds the titles, which are at its start. It also creates the images for the [App Store](../app-store/README.md).

   ```bash
   swift docs/brand/source/render.swift
   ```

## Rules

- Only write about what the submitted version does. If the app changes, change the texts and the declarations too.
- The screenshots only show the app, on an emulator.
- The icon and its colors are in [brand](../brand/README.md).
- Never add keys, passwords or data of the developer account.
