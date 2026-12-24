import { defineConfig } from 'vitepress'

export default defineConfig({
  title: 'By_UI',
  description: 'Kinetic, Sensor-Driven & Glassmorphic Flutter UI Component Library',
  base: '/By_UI/',
  cleanUrls: true,
  themeConfig: {
    logo: 'https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/logo_by_ui.jpg',
    search: {
      provider: 'local',
    },
    nav: [
      { text: 'Guide', link: '/guide/getting-started' },
      { text: 'Components', link: '/components/by-button' },
      { text: 'Live Showcase', link: 'https://by-ui-showcase.vercel.app/' },
      { text: 'pub.dev', link: 'https://pub.dev/packages/by_ui' },
    ],
    sidebar: [
      {
        text: 'Guide',
        items: [
          { text: 'Getting Started', link: '/guide/getting-started' },
        ],
      },
      {
        text: 'Inputs & Pickers',
        items: [
          { text: 'ByTextField', link: '/components/by-text-field' },
          { text: 'ByDatePicker', link: '/components/by-date-picker' },
          { text: 'ByTimePicker', link: '/components/by-time-picker' },
        ],
      },
      {
        text: 'Navigation & Layout',
        items: [
          { text: 'ByAppBar', link: '/components/by-appbar' },
          { text: 'ByTabBar', link: '/components/by-tab-bar' },
          { text: 'ByBottomNav', link: '/components/by-bottom-nav' },
          { text: 'BySidebar', link: '/components/by-sidebar' },
        ],
      },
      {
        text: 'Feedback & Surfaces',
        items: [
          { text: 'ByButton', link: '/components/by-button' },
          { text: 'ByCard', link: '/components/by-card' },
          { text: 'ByToast & ByDialog', link: '/components/by-toast-dialog' },
          { text: 'ByTooltip & ByPopover', link: '/components/by-tooltip' },
        ],
      },
      {
        text: 'Motion, Data & Skeleton',
        items: [
          { text: 'BySequence', link: '/components/by-sequence' },
          { text: 'ByAutoShimmer', link: '/components/by-auto-shimmer' },
          { text: 'ByNodeGraph', link: '/components/by-node-graph' },
        ],
      },
    ],
    socialLinks: [
      { icon: 'github', link: 'https://github.com/arybayunurwicaksono/By_UI' },
    ],
    footer: {
      message: 'Released under the MIT License.',
      copyright: 'By_UI Flutter Component Library',
    },
  },
})
