#!/bin/bash
# push.sh : temp-index commit of the KD kit to claude-posting-media:studio-kit/kingdragon/ (never fetches main, never git add -A). Prints the commit sha.
cd /home/claude/idle-merchant-videos && git fetch -q origin claude-posting-media && export GIT_INDEX_FILE=/tmp/claude-0/media-kd.idx && rm -f $GIT_INDEX_FILE && git read-tree FETCH_HEAD || exit 1
for f in /tmp/claude-0/tv/kingdragon/studio/*.luau /tmp/claude-0/tv/kingdragon/studio/push.sh /tmp/claude-0/tv/kingdragon/studio/STATE-REVERT.txt; do B=$(git hash-object -w "$f"); git update-index --add --cacheinfo 100644,$B,studio-kit/kingdragon/$(basename $f); done
T=$(git write-tree); C=$(git commit-tree $T -p FETCH_HEAD -m "king sold my dragon studio kit (KD)

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017DVm2iaZFeoZryc2DCXFgA")
git push -q origin $C:refs/heads/claude-posting-media && echo $C; rm -f /tmp/claude-0/media-kd.idx
