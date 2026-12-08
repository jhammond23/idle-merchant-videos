#!/bin/bash
# burn.sh NAME : out/castle-notext.mp4 + out/castle.ass + out/mix_n.wav -> out/NAME.mp4 (with intro ding) + out/NAME-review.mp4 (720p)
set -e
cd /tmp/claude-0/tv/castle/out
END=$(awk 'END{print $3}' ../times.txt)
ffmpeg -v error -y -i castle-notext.mp4 -i mix_n.wav -filter_complex "[0:v]ass=castle.ass:fontsdir=/root/.fonts[v]" -map "[v]" -map 1:a -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -c:a aac -b:a 192k -t $END _burn.mp4
python3 /tmp/claude-0/tv/intro/add_intro.py _burn.mp4 $1.mp4 | tail -1
rm -f _burn.mp4
ffmpeg -v error -y -i $1.mp4 -vf scale=720:1280 -c:v libx264 -crf 24 -preset veryfast -c:a copy -movflags +faststart $1-review.mp4
ls -la $1.mp4 $1-review.mp4
