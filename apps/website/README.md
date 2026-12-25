# Website

The website of the project, for `https://open-layer.github.io/Apps/`. It is static, in English and Spanish, and has no JavaScript. [ADR 0003](../../docs/adr/0003-website-web-app-and-hosting.md) explains the decisions, and [the deployment guide](../../deploy/README.md#website-and-web-app) how it is published.

## Use it

You need Node.js 22.23.4 or later.

```bash
npm ci
```

```bash
npm run dev
```

`npm run dev` shows it at `http://localhost:4321/Apps/`. `npm run check` finds errors, and `npm run build` creates the files to publish in `dist/`. GitHub Pages publishes each change that reaches `main`.

## Change it

| What | Where |
|---|---|
| Texts | `src/i18n/en.ts` and `src/i18n/es.ts`. `npm run check` fails if one of them does not have all the texts. |
| Privacy policy | `src/legal/`, one file for each language, and its date in `src/legal/settings.ts` |
| Support | `src/support/`, one file for each language |
| Screen of the app | `src/assets/`. The script of [brand](../../docs/brand/README.md) creates it. |
| Icons | `public/`. They are copies of the ones of [brand](../../docs/brand/README.md). |

- Only write about what the available version of the apps does. The home page says that the apps are not in the stores: change it when they are.
- A maintainer has to approve a change of the privacy policy, in the two languages.
- The page blocks scripts, and the styles and images of other places, with the policy of `src/layouts/Base.astro`.

## Addresses

The website is in the folder `/Apps/` of its domain, which `astro.config.mjs` has as `base`. Every link of a page starts with it: use `paths` and `webApp` of `src/i18n/index.ts`, and never an address that starts with `/`.

Google Play and the App Store have the addresses of `/privacy/` and `/support/`, and of `/es/privacy/` and `/es/support/`. Do not change them.

The web app is published in `/Apps/app/`, so the website cannot have a page with the name `app`.
