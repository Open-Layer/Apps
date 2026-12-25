# Brand

The name is **Hola Mundo**, in two words and with two capital letters.

| File | What it is |
|---|---|
| [icon.svg](icon.svg) | The icon of the app, with its background. Android cuts the edges, so nothing important is near them. |
| [logo.svg](logo.svg) | The speech bubble without a background. Its color changes with the light or dark theme. |
| [source/render.swift](source/render.swift) | The script that creates the images for the stores, the website and the web app. |

## Colors

| Use | Light | Dark |
|---|---|---|
| Background of the icon, and of the images for the stores | `#0F766E` | |
| Speech bubble of the icon, and titles of the images | `#FFFFFF` | |
| Speech bubble of the logo | `#0F766E` | `#5EEAD4` |

The screen of the apps does not use these colors. It has the ones that Material 3 and iOS give to a new app.

The titles of the images use Avenir Next, which macOS includes. The apps and the website use the font of each system.

## Copies

The apps need their own copy of the icon. If it changes, change these files too:

- `apps/android/app/src/main/res/drawable/ic_launcher_foreground.xml`, which has the same path as `icon.svg`, and `ic_launcher_background` in `values/colors.xml`.
- `apps/ios/HolaMundo/Assets.xcassets/AppIcon.appiconset/AppIcon.png`. It is the center of the icon, as `docs/play-store/icon.png`, with 1024 x 1024 pixels and without transparency.
- `AccentColor` in the same folder of assets, which has the color of the background.
- `apps/website/src/components/Logo.astro`, which has the same path, and the colors of `apps/website/src/styles.css`.
- `theme_color` in `apps/web/public/manifest.webmanifest`.
- The images of the next section.

## Images

`source/render.swift` reads `icon.svg`, `logo.svg` and the captures of the apps, which are in the folder `source/` of each store. It only needs a Mac with Xcode. It writes:

- The icon and the feature graphic for [Google Play](../play-store/README.md), and the screenshots for it and for the [App Store](../app-store/README.md), with their titles in Spanish and English.
- The icons of the web app, in `apps/web/public/`, and the ones of the website, in `apps/website/public/`.
- The screen of the app that the home page of the website shows, in `apps/website/src/assets/`.

Run it from the root of the repository:

```bash
swift docs/brand/source/render.swift
```

The titles and the sizes are in the script. The folder of each store says how to take the captures again.
