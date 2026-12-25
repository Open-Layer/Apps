# Deployment and Operations

Apps has no server component. Its apps of Android and iOS go to the internal testing track of Google Play and to TestFlight, as [ADR 0002](../docs/adr/0002-distribution-signing-and-release.md) decided. [Releases](../docs/releases.md) says how to create the keys, sign a version and upload it. No release is available yet.

## Website and web app

The [website](../apps/website/README.md) and the [web app](../apps/web/README.md) are static files. GitHub Pages publishes them in the site of this repository, as [ADR 0003](../docs/adr/0003-website-web-app-and-hosting.md) decided.

| What | Address |
|---|---|
| Website | `https://open-layer.github.io/Apps/` |
| Web app | `https://open-layer.github.io/Apps/app/` |

The first run of the workflow in `main` publishes them for the first time. Until then, these addresses answer "not found", and nobody has verified these steps.

The [Pages workflow](../.github/workflows/pages.yml) checks and builds both, puts the web app in the folder `app` of the website, and publishes the result. It runs when `apps/website/`, `apps/web/` or the workflow itself changes in `main`. A maintainer can also start it by hand, in the Actions tab of GitHub or with this command:

```bash
gh workflow run pages.yml -R Open-Layer/Apps
```

To go back to a previous version, revert its commit.

It needs this configuration, only once: in GitHub, **Settings > Pages**, the source is **GitHub Actions**. This command does the same:

```bash
gh api -X POST repos/Open-Layer/Apps/pages -f build_type=workflow
```

GitHub creates the environment `github-pages` at that moment, and it only accepts the branch `main`. This repository already has it, since 2026-12-24.

The site has no domain of the project. To use one, set it in **Settings > Pages**, change `site` and `base` in `apps/website/astro.config.mjs` and `base` in `apps/web/vite.config.ts`, and give the new addresses to the stores. A new ADR has to record it first.

## Other deployments

Before publishing deployment instructions, document and verify:

- Supported environments, prerequisites and resource requirements.
- Installation and configuration from a clean environment.
- Environment variables and secret management.
- Network exposure, authentication and service health checks.
- Persistent storage, backups and tested restoration.
- Upgrade, migration and rollback procedures.
- Troubleshooting and operational limitations.

Use documented, reproducible procedures. Do not commit real secrets, access production without authorization, or execute destructive operations without explicit approval.

Do not claim that a deployment method is supported until it has been implemented and verified.
