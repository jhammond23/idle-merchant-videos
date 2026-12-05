#!/bin/bash
# E6 finish: v6 captions + rarity overlay (ASS after the grade) + mood music. Usage: run_e6.sh PASS
cd /tmp/claude-0/tv/refl2e6/v1/fin
CLEAN_SRC=notext.mp4 python3 /tmp/claude-0/tv/gk2/overlay_gk.py final.mp4 --open-src notext.mp4 --open-n 75 --title "MY REFLECTION IS THE WHOLE [SKY.]" --grade "eq=saturation=1.15:contrast=1.04:brightness=0.03,unsharp=5:5:0.6,ass=/tmp/claude-0/tv/refl2e6/v1/fin/caps.ass:fontsdir=/root/.fonts" --pass $1 --passlog /tmp/claude-0/tv/refl2e6/v1/fin/pl --bitrate 1800k --audio mix.wav 2>&1 | tail -2
