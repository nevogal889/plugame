# Plugame

Short games to play while your AI coding agent works. Pick a game, play a 90-second round against other players, and get called back when the agent needs you.

## Status

Prototype. `site/index.html` is the whole web app in one file: 42 games in 7 categories, a daily challenge, and the full flow from catalog to results.

Not built yet:

- the Claude Code plugin that connects a real session
- the server (players, recorded rounds, daily leaderboard)

Session state, rivals and player counts in the prototype are sample data.

## Run it

Open `site/index.html` in a desktop browser. Two games load the Matter.js physics library from cdnjs, so they need a network connection.

## Controls

Mouse for everything. Arrow keys also work in Snake, Drop Blocks, 2048 and Brick Storm, and you can type in Five.
