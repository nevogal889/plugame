# Plugame

Short games to play while Claude Code works. A Play button sits above your prompt, and the game page tells you when your session finished or is waiting for you.

Play in the browser: https://nevogal889.github.io/plugame/

## Install the Claude Code plugin

In Claude Code, run:

```
/plugin install plugame --marketplace nevogal889/plugame
```

On Claude Code older than 2.1.275, use two steps:

```
/plugin marketplace add nevogal889/plugame
/plugin install plugame@plugame
```

Then press **▶ Play Plugame** above the prompt, or type `/plugame`. Your browser opens the game page, linked to this computer.

- `/plugame hide` and `/plugame show` turn the button off and on for the session.
- The button needs Claude Code 2.1.287 or later. On older versions the session state still reaches the page; open the page yourself from `~/.plugame/link` as `https://nevogal889.github.io/plugame/#k=<code>`.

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
