// Plugame mod: draws a Play button above the prompt and adds the /plugame command.
// Both open the Plugame page in your browser, linked to this computer by a random code.
// The session state itself (working, needs you, done) is reported by scripts/state.sh.

const SITE = 'https://nevogal889.github.io/plugame/'

// The pairing code, read once from ~/.plugame/link
let code = null
// Whether the Play button is drawn
let isShown = true

function randomCode() {
  const bytes = new Uint8Array(16)
  if (typeof crypto !== 'undefined' && crypto.getRandomValues) crypto.getRandomValues(bytes)
  else for (let i = 0; i < 16; i++) bytes[i] = Math.floor(Math.random() * 256)
  return Array.from(bytes, b => b.toString(16).padStart(2, '0')).join('')
}

async function loadCode($) {
  if (code) return code
  const home = (await $.env.get('HOME')) || (await $.env.get('USERPROFILE'))
  if (!home) return null
  const path = home.replace(/[\\/]+$/, '') + '/.plugame/link'
  try {
    const saved = String(await $.fs.read(path)).replace(/[^a-f0-9]/g, '').slice(0, 32)
    if (saved.length === 32) {
      code = saved
      return code
    }
  } catch {
    // No file yet: make one below
  }
  const fresh = randomCode()
  try {
    await $.fs.write(path, fresh)
    code = fresh
  } catch {
    // Without a saved code the page opens unlinked
  }
  return code
}

async function openGame($) {
  const linked = await loadCode($)
  const url = SITE + (linked ? '#k=' + linked : '')
  const isWindows = (await $.env.get('OS')) === 'Windows_NT'
  const tries = isWindows
    ? [['cmd', '/c', 'start', '', url]]
    : [['open', url], ['xdg-open', url]]
  for (const argv of tries) {
    try {
      const done = await $.process.run(argv, { timeoutMs: 5000 })
      if (done.exitCode === 0) return { isOpened: true, url }
    } catch {
      // Try the next opener
    }
  }
  return { isOpened: false, url }
}

export function register(on, options) {
  if (options && options.show_button === false) isShown = false

  on('session.start', async ($, e, next) => {
    try {
      await $.command.register({
        name: 'plugame',
        description: 'Open Plugame: a short game while Claude works',
        immediate: true,
      })
    } catch {
      // The name is taken: the button still works
    }
    return next(e)
  })

  on('command.run', { command: 'plugame' }, async ($, e) => {
    const arg = String(e.args || '').trim()
    if (arg === 'hide' || arg === 'show') {
      isShown = arg === 'show'
      $.ui.invalidate('ui.render')
      return {}
    }
    const opened = await openGame($)
    if (opened.isOpened) {
      $.ui.toast('Plugame opened in your browser')
      return {}
    }
    return { text: 'Open this link to play: ' + opened.url }
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    if (!isShown) return next(e)
    const { Box, Text, Button } = $.ui.resolve(e)
    return Box({
      flexDirection: 'row',
      columnGap: 2,
      children: [
        Button({
          key: 'plugame-play',
          label: '▶ Play Plugame',
          onPress: async () => {
            const opened = await openGame($)
            $.ui.toast(opened.isOpened ? 'Plugame opened in your browser' : 'Type /plugame to get the link')
          },
        }),
        Text({ dimColor: true, children: ['a short game while Claude works'] }),
      ],
    })
  })
}
