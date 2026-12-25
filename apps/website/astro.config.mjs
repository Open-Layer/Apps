// @ts-check
import { defineConfig } from 'astro/config';

// https://docs.astro.build/en/reference/configuration-reference/
export default defineConfig({
  // GitHub Pages publishes the website in this folder of the domain. See docs/adr/0003-website-web-app-and-hosting.md.
  site: 'https://open-layer.github.io',
  base: '/Apps',
  trailingSlash: 'always',
  i18n: {
    locales: ['en', 'es'],
    defaultLocale: 'en',
  },
  // The security policy of src/layouts/Base.astro does not allow styles inside the page.
  build: { inlineStylesheets: 'never' },
  vite: { build: { assetsInlineLimit: 0 } },
  devToolbar: { enabled: false },
});
