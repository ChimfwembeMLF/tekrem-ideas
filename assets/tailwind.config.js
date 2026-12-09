// See the Tailwind configuration guide for advanced usage
// https://tailwindcss.com/docs/configuration

const plugin = require("tailwindcss/plugin")

module.exports = {
  content: [
    "./js/**/*.js",
    "../lib/*_web.ex",
    "../lib/*_web/**/*.*ex",
    './node_modules/flowbite/**/*.js'
  ],
  theme: {
    extend: {
      colors: {
        brand: "#FD4F00",
        cream:  '#F0EDE4',
        dark:   '#1C1C16',
        olive:  '#2B3322',
        sand:   '#D9D5C8',
      },
       fontSize: {
                hero: ['clamp(3.8rem,7vw,6rem)', { lineHeight: '0.93', letterSpacing: '-0.03em' }],
              },
      fontFamily: {
      serif: ['"Instrument Serif"', 'Georgia', 'serif'],
      sans: ['"DM Sans"', 'sans-serif'],
    },
},
  },
  plugins: [
    require("@tailwindcss/forms"),
    require('flowbite/plugin'),
    plugin(({addVariant}) => addVariant("phx-no-feedback", [".phx-no-feedback&", ".phx-no-feedback &"])),
    plugin(({addVariant}) => addVariant("phx-click-loading", [".phx-click-loading&", ".phx-click-loading &"])),
    plugin(({addVariant}) => addVariant("phx-submit-loading", [".phx-submit-loading&", ".phx-submit-loading &"])),
    plugin(({addVariant}) => addVariant("phx-change-loading", [".phx-change-loading&", ".phx-change-loading &"]))
  ]
}
