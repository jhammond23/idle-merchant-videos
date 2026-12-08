#!/bin/bash
# take.sh <staged mp4> n1 [n2]  : remux (video+audio only) and cut the shots using times from times.txt
cd /tmp/claude-0/tv/castle
SRC=$1; shift
B=$(basename $SRC .mp4)
ffmpeg -v error -y -i $SRC -map 0:0 -map 0:1 -c copy takes/$B.mp4 || exit 1
seg=0
for n in "$@"; do
  read t0 t1 <<< $(awk -v n=$n '$1==n {print $2, $3}' times.txt)
  ./cs.sh $n $t0 $t1 /tmp/claude-0/tv/castle/takes/$B.mp4 $seg
  seg=$((seg+1))
done
