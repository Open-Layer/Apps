# 0003 — Website, web app and their hosting

- Status: Accepted
- Date: 2026-12-24
- Related issue: [#11](https://github.com/Open-Layer/Apps/issues/11). The maintainer asked for the website and the web app, and chose GitHub Pages and React.

## Context

[ADR 0001](0001-scope-stack-and-layout.md) left a website out of the scope, and the project only had the apps of Android and iOS.

Google Play and the App Store ask for a public privacy policy and a support address, and the project has no place for them outside the repository. The maintainer also wants the project to exercise the delivery of the web: a website, and a web app with the same screen as the other apps.

## Options

- **Website:** plain HTML, or [Astro](https://astro.build) as in OpenSMS. With plain HTML, the two languages repeat every page. Astro uses one page with the texts of each language, and the result is also plain HTML.
- **Web app:** plain HTML, CSS and JavaScript, or [React](https://react.dev) with [Vite](https://vite.dev) and TypeScript. Without tools there is nothing to build, so the project would not exercise a build of the web.
- **Hosting:** GitHub Pages, or another provider such as Cloudflare Pages or Vercel. GitHub Pages is free for a public repository, needs no other account or credentials, and OpenSMS uses it.
- **Address:** `open-layer.github.io/Apps`, or a domain of the project. The first one needs nothing else.

## Decision

**Scope**

- A website and a web app are in the scope. The rest of the scope of ADR 0001 does not change.

**Layout**

| Folder | Content |
|---|---|
| `apps/website/` | The website. It is a complete npm project. |
| `apps/web/` | The web app. It is a complete npm project. |

**Website**

- It is built with Astro, and the result is static files.
- It is in English and Spanish. It has the home page, the privacy policy and a page of support.
- It has no JavaScript, cookies, analytics, forms or files from other servers. Each page has a Content Security Policy that blocks them.

**Web app**

- It is built with React, Vite and TypeScript, and the result is also static files.
- It has a single screen with the text "Hola Mundo", with the light or the dark theme of the device.
- It has a web app manifest and the icon of the project, so that a browser can install it. It has no service worker, so it needs a connection to open.
- It asks for no permissions, stores nothing, and only loads its own files.

**Hosting**

- GitHub Pages publishes both, in the site of this repository. The website is at `https://open-layer.github.io/Apps/`, and the web app at `https://open-layer.github.io/Apps/app/`.
- A workflow of GitHub Actions builds and publishes them when `apps/website/` or `apps/web/` changes in `main`. The merge of the pull request is the approval. A maintainer can also start the workflow by hand.
- There is no domain of the project.

**Privacy policy**

- The privacy policy is a page of the website, and the stores use its address.

**Checks and tools**

- Every pull request checks and builds the website and the web app.
- CI uses Node.js 24 and npm. Each folder has its own `package.json` and lock file, and Dependabot proposes their updates.
- The web app has the same version as the other apps.

## Consequences

- The project has another set of tools, Node.js and npm, with their own checks and updates. ADR 0001 only allowed the libraries of Android and Apple. The website and the web app also have Astro, React and Vite, and what they install.
- The website and the web app only work inside the folder `/Apps/` of that domain. A domain of the project would change their addresses, also the ones that the stores have.
- A change of the website or of the web app is public as soon as it reaches `main`. It does not wait for the approval of the environment `release`.
- GitHub receives the IP address of each visitor and [keeps it for security](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages), so the privacy policy has to say it.
- A change of the message has to be made three times.
- Both are static files, so they can move to another server without changes of the code.

## Supersedes / Superseded by

Replaces the part of [ADR 0001](0001-scope-stack-and-layout.md) that left a website out of the scope, and adds the tools of the web to the ones that it allowed.
