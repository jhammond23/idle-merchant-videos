#!/bin/bash
# push.sh [msg] : temp-index commit of the CT kit to claude-posting-media:studio-kit/clock/ (never fetches main, never git add -A). Prints the commit sha.
cd /home/claude/idle-merchant-videos && git fetch -q origin claude-posting-media && export GIT_INDEX_FILE=/tmp/claude-0/media-ct.idx && rm -f $GIT_INDEX_FILE && git read-tree FETCH_HEAD || exit 1
for f in /tmp/claude-0/tv/clock/studio/*.luau /tmp/claude-0/tv/clock/studio/push.sh /tmp/claude-0/tv/clock/studio/STATE-REVERT.txt /tmp/claude-0/tv/clock/SHOT-PLAN.md /tmp/claude-0/tv/clock/times.txt; do [ -f "$f" ] || continue; B=$(git hash-object -w "$f"); git update-index --add --cacheinfo 100644,$B,studio-kit/clock/$(basename $f); done
T=$(git write-tree); C=$(git commit-tree $T -p FETCH_HEAD -m "i froze the whole town studio kit (CT)${1:+: $1}

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017DVm2iaZFeoZryc2DCXFgA")
git push -q origin $C:refs/heads/claude-posting-media && echo $C; rm -f /tmp/claude-0/media-ct.idx
