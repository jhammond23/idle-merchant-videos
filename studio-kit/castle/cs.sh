#!/bin/bash
# cs.sh <n> <t0> <t1> <staged take> [seg] -> shots/sNN.mp4 + sNN.jpg strip (5 frames)
cd /tmp/claude-0/tv/golem/cut
N=$(printf %02d $1)
python3 /tmp/claude-0/tv/minus/cut3m.py "$4" $2 $3 /tmp/claude-0/tv/castle/shots/s$N.mp4 ${5:-0} 2>&1 | grep -E "wrote|WARN|segments|coverage|Error|error" | cut -c1-200
F=$(python3 -c "print(int(round(($3-$2)*30)))")
ffmpeg -v error -y -i /tmp/claude-0/tv/castle/shots/s$N.mp4 -vf "select='eq(n\,0)+eq(n\,$((F/4)))+eq(n\,$((F/2)))+eq(n\,$((3*F/4)))+eq(n\,$((F-1)))',scale=216:384,tile=5x1" -frames:v 1 /tmp/claude-0/tv/castle/shots/s$N.jpg
