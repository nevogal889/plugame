# Plugame

Short games to play while Claude Code works. A Play button sits above your prompt, and the game page tells you when your session finished or is waiting for you.

Play in the browser: https://plugame.github.io/plugame/

## Install the Claude Code plugin

In Claude Code, run:

```
/plugin install plugame --marketplace plugame/plugame
```

On Claude Code older than 2.1.275, use two steps:

```
/plugin marketplace add plugame/plugame
/plugin install plugame@plugame
```

Then press **▶ Play Plugame** above the prompt, or type `/plugame`. Your browser opens the game page, linked to this computer.

- `/plugame hide` and `/plugame show` turn the button off and on for the session.
- The button needs Claude Code 2.1.287 or later. On older versions the session state still reaches the page; open the page yourself from `~/.plugame/link` as `https://plugame.github.io/plugame/#k=<code>`.

## Claude Code on the web

A cloud session needs two one-time steps, because it does not read the plugins on your computer and its network is limited:

1. On claude.ai, open Customize > Plugins, add the repository `plugame/plugame` and install `plugame`. It then loads in your next cloud session.
2. In the cloud environment's settings, set Network access to Limited and add `hqepnkyqmaetpwsmjygx.supabase.co` to Allowed domains. Without it the game page cannot learn when your session is done.

A cloud session cannot open a browser, so the button is a link and `/plugame` prints the link. Each cloud session gets a new pairing code, so open the link once per session.

## Claude chat

In the regular Claude chat a plugin cannot report the session state, so there is no call back. You can still play: ask for Plugame, or open https://plugame.github.io/plugame/.

## What the plugin sends

Three things, and nothing else:

1. A random pairing code created on your computer and kept in `~/.plugame/link`.
2. The first 12 characters of the session id, so two open sessions do not mix.
3. One word about the session: `idle`, `working`, `needs_you`, `done` or `ended`.

It does not read or send your prompts, Claude's replies, your code, file names or paths. The whole reporting script is `plugin/scripts/state.sh`, about 40 lines. Rows on the server are deleted after 24 hours.

To switch reporting off without uninstalling, create an empty file at `~/.plugame/off`.

## What is in this repository

| Path | Contents |
| :-- | :-- |
| `site/index.html` | The whole web app in one file: 15 classic games in rounds of 2 to 3 minutes, a daily challenge, challenge links, feedback, and games embedded from GamePix and GameMonetize |
| `plugin/` | The Claude Code plugin: settings hooks that report the session state, and a hooks module that draws the Play button and adds `/plugame` |
| `.claude-plugin/marketplace.json` | Makes this repository a plugin marketplace named `plugame` |
| `server/` | Supabase migrations: players, rounds, feedback, and the session link |

## Run the site locally

Open `site/index.html` in a desktop browser. Two games load the Matter.js physics library from cdnjs, so they need a network connection.

## Status

Early. The plugin passes `claude plugin validate`, and the page side of the link is tested in Chrome against a stand-in server. The plugin has not yet been run inside a live Claude Code session on macOS, Linux and Windows, so expect rough edges and please open an issue.

## License

MIT. See `LICENSE`. Games submitted by the community are published under MIT as well.
