import type { en } from './en';

const code = 'https://github.com/Open-Layer/Apps';

/** The texts of the website in Spanish. `npm run check` fails if one of `en.ts` is missing here. */
export const es: typeof en = {
  title: 'Hola Mundo, una app de prueba para Android, iPhone y la web',
  description:
    'Hola Mundo es una app de prueba de Grupo EFE, S.A. Tiene una sola pantalla, que muestra un mensaje, en Android, en iPhone y en la web.',
  skip: 'Ir al contenido',
  home: 'Hola Mundo, página de inicio',
  otherLanguage: 'English',
  hero: {
    title: 'Un mensaje, y nada más',
    lede: 'Hola Mundo es una app de prueba de Grupo EFE, S.A. Tiene una sola pantalla, que muestra el mensaje "Hola Mundo", en Android, en iPhone y en la web.',
    open: 'Abrir la web app',
    code: { text: 'Ver el código', url: code },
    screen: 'La pantalla de la app: el texto "Hola Mundo" en el centro.',
  },
  why: {
    title: 'Para qué sirve',
    intro: 'La app no hace casi nada, y esa es la idea. Con ella, el equipo ensaya todo lo que pasa alrededor de una app.',
    points: [
      {
        name: 'GitHub la compila',
        detail: 'GitHub Actions revisa y compila cada cambio de las tres apps y de este sitio web.',
      },
      {
        name: 'Una persona la aprueba',
        detail: 'Un mantenedor aprueba cada versión antes de que GitHub la firme con las llaves del proyecto.',
      },
      {
        name: 'Llega a las tiendas',
        detail: 'Las versiones firmadas van a la prueba interna de Google Play y a TestFlight.',
      },
      {
        name: 'Llega a la web',
        detail: 'GitHub Pages publica la web app y este sitio web cuando se acepta un cambio.',
      },
    ],
  },
  get: {
    title: 'Dónde está',
    points: [
      {
        name: 'En la web',
        detail: 'La web app funciona en el navegador de un teléfono o de una computadora, y el navegador puede instalarla.',
      },
      {
        name: 'En Android y iPhone',
        detail:
          'Las apps todavía no están en Google Play ni en el App Store. Los testers del equipo las instalan desde la prueba interna de Google Play y desde TestFlight.',
      },
    ],
  },
  privacyLine: 'Hola Mundo no tiene cuentas, anuncios ni análisis de uso, y no recoge ningún dato.',
  privacy: {
    title: 'Política de privacidad',
    description: 'Qué hace Hola Mundo con tus datos: nada, porque no tiene ninguno.',
    link: 'Lee la política de privacidad',
    effective: 'Vigente desde el',
  },
  support: {
    title: 'Soporte',
    description: 'Cómo pedir ayuda con Hola Mundo, instalar la web app y quitar las apps.',
  },
  footer: {
    publisher: 'Grupo EFE, S.A. publica Hola Mundo.',
    label: 'Otras páginas',
    webApp: 'Web app',
    code: { text: 'Código', url: code },
  },
};
