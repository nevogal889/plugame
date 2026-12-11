#!/bin/sh
# Plugame: tells the Plugame page what your Claude Code session is doing.
#
# What leaves your computer, and nothing else:
#   1. a random pairing code made on this computer (kept in ~/.plugame/link)
#   2. the first 12 characters of the session id, so two sessions don't mix
#   3. one word: idle, working, needs_you, done or ended
# Your prompts, Claude's replies, file names and paths are never read or sent.
# To switch reporting off, create the file ~/.plugame/off
#
# Usage: state.sh <state>      (the hook's JSON arrives on stdin)

STATE="$1"
case "$STATE" in idle|working|needs_you|done|ended) ;; *) exit 0 ;; esac

HOME_DIR="${HOME:-$USERPROFILE}"
[ -n "$HOME_DIR" ] || exit 0
DIR="$HOME_DIR/.plugame"
mkdir -p "$DIR" 2>/dev/null || exit 0
[ -f "$DIR/off" ] && exit 0

if [ ! -s "$DIR/link" ]; then
  CODE=$(od -An -N16 -tx1 /dev/urandom 2>/dev/null | tr -d ' \n')
  [ ${#CODE} -eq 32 ] || exit 0
  ( umask 077; printf '%s' "$CODE" > "$DIR/link" )
fi
CODE=$(tr -cd 'a-f0-9' < "$DIR/link" | cut -c1-32)
[ ${#CODE} -eq 32 ] || exit 0

# Only the session id is taken from the hook's input.
SID=$(head -c 4096 | sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([A-Za-z0-9_-]*\)".*/\1/p' | head -n 1 | cut -c1-12)

# Skip the network call when the state did not change in the last five minutes.
LAST="$DIR/s_${SID:-x}"
if [ "$STATE" != "ended" ] && [ -f "$LAST" ] && [ "$(cat "$LAST" 2>/dev/null)" = "$STATE" ]; then
  [ -z "$(find "$LAST" -mmin +5 2>/dev/null)" ] && exit 0
fi
if [ "$STATE" = "ended" ]; then rm -f "$LAST"; else printf '%s' "$STATE" > "$LAST"; fi

URL="https://hqepnkyqmaetpwsmjygx.supabase.co/rest/v1/rpc/agent_set"
KEY="sb_publishable_lxut9F8TnKM-IOgvMFH99Q_NQHuYeyy"
command -v curl >/dev/null 2>&1 || exit 0
curl -s -m 4 -o /dev/null -X POST "$URL" \
  -H "apikey: $KEY" -H "Content-Type: application/json" \
  -d "{\"p_code\":\"$CODE\",\"p_sid\":\"$SID\",\"p_state\":\"$STATE\"}" 2>/dev/null
exit 0
