# Web app

The web version of Hola Mundo, for `https://open-layer.github.io/Apps/app/`. It has the same screen as the apps of Android and iOS, with React, Vite and TypeScript. [ADR 0003](../../docs/adr/0003-website-web-app-and-hosting.md) explains the decisions, and [the deployment guide](../../deploy/README.md#website-and-web-app) how it is published.

## Use it

You need Node.js 22.12 or later.

```bash
npm ci
```

```bash
npm run dev
```

`npm run dev` shows it at `http://localhost:5173/Apps/app/`. `npm run check` finds the errors of the types, and `npm run build` creates the files to publish in `dist/`. GitHub Pages publishes each change that reaches `main`.

## Change it

| What | Where |
|---|---|
| Screen | `src/App.tsx` and `src/index.css` |
| Name and colors that the browser uses to install it | `public/manifest.webmanifest` and `index.html` |
| Icons | `public/`. The script of [brand](../../docs/brand/README.md) creates them. |
| Version | `version` in `package.json`. It is the one of the other apps: see [the releases](../../docs/releases.md#make-a-signed-version). |

- The message is the same in the three apps. Change it in all of them.
- The app only loads its own files. `vite.config.ts` adds a policy to the build that blocks the rest, so do not use files, fonts or services of other places.
- The app has no service worker, cookies or stored data. A change of this needs a new ADR, and a change of the [privacy policy](../website/src/legal/privacy.en.md).

## Addresses

The app is in the folder `/Apps/app/` of its domain, which `vite.config.ts` has as `base`. Vite adds it to the files of `index.html`. The addresses of `public/manifest.webmanifest` have no `/` at the start, so that they are inside that folder too.
