#!/bin/bash
# E5 v2 finish: v6 captions + mood music (swell -> silence on the hit) + hard cut to black at 138.63. Usage: run_e5v2.sh PASS
cd /tmp/claude-0/tv/refl2e5/v2/fin
CLEAN_SRC=notext.mp4 python3 /tmp/claude-0/tv/gk2/overlay_gk.py final.mp4 --open-src notext.mp4 --open-n 75 --pre-vf "drawbox=x=0:y=0:w=iw:h=ih:color=black:t=fill:enable='gte(t,138.63)'" --title "EVERY REFLECTION IN TOWN TURNED ON [ME.]" --grade "eq=saturation=1.15:contrast=1.04:brightness=0.03,unsharp=5:5:0.6,ass=/tmp/claude-0/tv/refl2e5/v2/fin/caps.ass:fontsdir=/root/.fonts" --pass $1 --passlog /tmp/claude-0/tv/refl2e5/v2/fin/pl --bitrate 1800k --audio mix.wav 2>&1 | tail -2
