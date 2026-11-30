#!/bin/bash
# final approval stills, ONE Blender process at a time; resumable (skips ids whose raw exists). finals.sh [ids...]
cd /tmp/claude-0/tv/skyknight/build/src
B=/tmp/claude-0/tv/skyknight/build
ids=${@:-"s04 s03 s06 s01 s01b s05 s05b s07 s08 s02"}
for s in $ids; do
  free=$(df -m / | awk 'NR==2{print $4}')
  if [ "$free" -lt 400 ]; then echo "STOP low disk ${free}MB" >> $B/work/render.log; exit 1; fi
  [ -f $B/work/raw_$s.png ] && continue
  echo "$(date +%H:%M:%S) start $s free ${free}MB" >> $B/work/render.log
  nice -n 10 python3 -I stills.py $s final >> $B/work/render.log 2>&1
  echo "$(date +%H:%M:%S) done $s" >> $B/work/render.log
done
echo ALLDONE >> $B/work/render.log
