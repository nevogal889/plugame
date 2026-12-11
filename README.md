# Plugame

Short games to play while your AI coding agent works. Pick a game, play a 90-second round against other players, and get called back when the agent needs you.

## Status

Prototype. `site/index.html` is the whole web app in one file: 15 classic games in rounds of 2 to 3 minutes, a daily challenge, challenge links, in-product feedback, and the full flow from catalog to results.

The site talks to the Supabase project described in `server/`: nicknames, saved rounds, recorded rounds replayed as rivals, a daily ranking and live player counts. When the server cannot be reached it falls back to sample data.

Not built yet: the Claude Code plugin that connects a real session. The session strip at the top of the page is sample data.

## Run it

Open `site/index.html` in a desktop browser. Two games load the Matter.js physics library from cdnjs, so they need a network connection.

## Controls

Mouse for everything. Arrow keys also work in Snake, Drop Blocks, 2048 and Brick Storm, and you can type in Five.

## License

MIT. See `LICENSE`. Games submitted by the community are published under MIT as well.
