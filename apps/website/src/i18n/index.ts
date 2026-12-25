import { en } from './en';
import { es } from './es';

export type Language = 'en' | 'es';

export const texts = { en, es };

/** The folder of the domain where GitHub Pages publishes the website. It ends in a slash. */
const base = import.meta.env.BASE_URL;

/**
 * The address of each page in each language. They end in a slash because each page is a folder.
 * The stores have the ones of the privacy policy and of support, so do not change them.
 */
export const paths = {
  home: { en: base, es: `${base}es/` },
  privacy: { en: `${base}privacy/`, es: `${base}es/privacy/` },
  support: { en: `${base}support/`, es: `${base}es/support/` },
};

export type Page = keyof typeof paths;

/** The web app is published next to the website. See apps/web. */
export const webApp = `${base}app/`;
