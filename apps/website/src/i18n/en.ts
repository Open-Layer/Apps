const code = 'https://github.com/Open-Layer/Apps';

/** The texts of the website in English. `es.ts` has to have the same ones. */
export const en = {
  title: 'Hola Mundo, a test app for Android, iPhone and the web',
  description:
    'Hola Mundo is a test app of Grupo EFE, S.A. It has a single screen, which shows a message, on Android, on iPhone and on the web.',
  skip: 'Skip to the content',
  home: 'Hola Mundo, home page',
  otherLanguage: 'Español',
  hero: {
    title: 'One message, and nothing else',
    lede: 'Hola Mundo is a test app of Grupo EFE, S.A. It has a single screen, which shows the message "Hola Mundo", on Android, on iPhone and on the web.',
    open: 'Open the web app',
    code: { text: 'See the code', url: code },
    screen: 'The screen of the app: the text "Hola Mundo" in its center.',
  },
  why: {
    title: 'What it is for',
    intro: 'The app does almost nothing, and that is the idea. With it, the team rehearses everything that happens around an app.',
    points: [
      {
        name: 'GitHub builds it',
        detail: 'GitHub Actions checks and builds each change of the three apps and of this website.',
      },
      {
        name: 'A person approves it',
        detail: 'A maintainer approves each version before GitHub signs it with the keys of the project.',
      },
      {
        name: 'It goes to the stores',
        detail: 'The signed versions go to the internal testing track of Google Play and to TestFlight.',
      },
      {
        name: 'It goes to the web',
        detail: 'GitHub Pages publishes the web app and this website when a change is accepted.',
      },
    ],
  },
  get: {
    title: 'Where it is',
    points: [
      {
        name: 'On the web',
        detail: 'The web app works in the browser of a phone or of a computer, and the browser can install it.',
      },
      {
        name: 'On Android and iPhone',
        detail:
          'The apps are not in Google Play or in the App Store yet. The testers of the team install them from the internal testing track of Google Play and from TestFlight.',
      },
    ],
  },
  privacyLine: 'Hola Mundo has no accounts, no ads and no analytics, and it does not collect any data.',
  privacy: {
    title: 'Privacy policy',
    description: 'What Hola Mundo does with your data: nothing, because it has none.',
    link: 'Read the privacy policy',
    effective: 'In effect since',
  },
  support: {
    title: 'Support',
    description: 'How to get help with Hola Mundo, install the web app and remove the apps.',
  },
  footer: {
    publisher: 'Grupo EFE, S.A. publishes Hola Mundo.',
    label: 'Other pages',
    webApp: 'Web app',
    code: { text: 'Code', url: code },
  },
};
