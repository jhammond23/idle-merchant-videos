#!/bin/bash
# push.sh [msg] : temp-index commit of the FF kit to claude-posting-media:studio-kit/raft/ (never fetches main, never git add -A). Prints the commit sha.
cd /home/claude/idle-merchant-videos && git fetch -q origin claude-posting-media && export GIT_INDEX_FILE=/tmp/claude-0/media-ff.idx && rm -f $GIT_INDEX_FILE && git read-tree FETCH_HEAD || exit 1
for f in /tmp/claude-0/tv/raft/studio/*.luau /tmp/claude-0/tv/raft/studio/push.sh /tmp/claude-0/tv/raft/studio/STATE-REVERT.txt /tmp/claude-0/tv/raft/SHOT-PLAN.md /tmp/claude-0/tv/raft/times.txt; do [ -f "$f" ] || continue; B=$(git hash-object -w "$f"); git update-index --add --cacheinfo 100644,$B,studio-kit/raft/$(basename $f); done
T=$(git write-tree); C=$(git commit-tree $T -p FETCH_HEAD -m "fish food (the raft) studio kit (FF)${1:+: $1}

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017DVm2iaZFeoZryc2DCXFgA")
git push -q origin $C:refs/heads/claude-posting-media && echo $C; rm -f /tmp/claude-0/media-ff.idx
