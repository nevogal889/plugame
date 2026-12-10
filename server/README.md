# Plugame server

Supabase project `plugame` (region eu-west-1). The web app talks to it only through five database functions, using the project's publishable key. The two tables cannot be read or written directly from the browser.

## Tables

- `players`: `id` (uuid generated in the browser and kept there), `nick`, `created_at`, `last_seen`
- `rounds`: one finished round. `player_id`, `game`, `seed`, `score`, `timeline` (up to 40 progress samples, used to replay the round as a rival), `daily` (date, set for daily-challenge rounds), `created_at`

## Functions

| Function | Purpose |
| --- | --- |
| `register_player(p_id, p_nick)` | Create a player or change the nickname. Nickname: 2 to 16 letters, digits, `_ . -` |
| `submit_round(p_id, p_game, p_seed, p_score, p_timeline, p_daily)` | Store a finished round. One round per player per 15 seconds |
| `get_rivals(p_game, p_seed, p_exclude, p_n)` | Up to 8 recorded rounds by different players for a game, same seed first |
| `daily_board(p_game, p_day, p_limit)` | Best score per player for a day's challenge |
| `live_counts()` | Distinct players per game in the last 15 minutes |

## Known limits

- No sign-in. A player is whoever holds the player id stored in their browser. Clearing browser data starts a new player.
- Scores are reported by the browser, so a determined player can send a false score. Limits in place: score range, timeline size, one round per 15 seconds.

The schema is in `migrations/`.
