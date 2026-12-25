import react from '@vitejs/plugin-react'
import { defineConfig, type Plugin } from 'vite'

// The app only loads its own files, also if a proxy adds others to the page.
// The development server needs scripts inside the page, so only the build has this policy.
const security =
  "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self'; manifest-src 'self'; base-uri 'none'; form-action 'none'"

const securityPolicy: Plugin = {
  name: 'security-policy',
  apply: 'build',
  transformIndexHtml: () => [
    { tag: 'meta', attrs: { 'http-equiv': 'Content-Security-Policy', content: security }, injectTo: 'head-prepend' },
  ],
}

// https://vite.dev/config/
export default defineConfig({
  // GitHub Pages publishes the app in this folder of the domain, next to the website.
  // See docs/adr/0003-website-web-app-and-hosting.md.
  base: '/Apps/app/',
  plugins: [react(), securityPolicy],
})
