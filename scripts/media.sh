#!/usr/bin/env bash
# Web images, stills and vertical reels, all cut from the approved campaign media. Nothing is generated. Needs ffmpeg and ImageMagick-free Python + Pillow.
set -euo pipefail
cd "$(dirname "$0")/.."
A=assets; W=$A/web
python3 - <<'PY'
from PIL import Image
def cut(src, out, box=None, w=1600, q=82):
    i = Image.open(f'assets/{src}').convert('RGB')
    if box:
        x, y, bw, bh = box; i = i.crop((int(x*i.width), int(y*i.height), int((x+bw)*i.width), int((y+bh)*i.height)))
    if i.width > w: i = i.resize((w, round(i.height*w/i.width)), Image.LANCZOS)
    i.save(f'assets/web/{out}.webp', quality=q, method=6)
cut('meet-odin-port.png', 'port'); cut('meet-odin-reflection.png', 'reflection'); cut('odin-key-visual.png', 'terminal', w=1122); cut('cyrus-tease-v1.png', 'rival', (0.1, 0.0, 0.8, 0.44), w=900)
# 4:5 field notes
cut('odin-key-visual.png', 'n-walk', (0.0, 0.0, 1.0, 0.999), w=900)
cut('meet-odin-reflection.png', 'n-face', (0.20, 0.0, 0.45, 1.0), w=750)
cut('meet-odin-port.png', 'n-port', (0.03, 0.0, 0.45, 1.0), w=750)
cut('odin-key-visual.png', 'n-kit', (0.20, 0.27, 0.56, 0.56), w=640)
PY
still() { ffmpeg -v error -y -ss "$1" -i $A/odin-africa-chase-v2.mp4 -frames:v 1 -vf "crop=576:720:$2:0" -c:v libwebp -quality 82 $W/$3.webp; }
still 2.0 320 n-chase; still 5.4 360 n-ride; still 8.6 370 n-jump
ffmpeg -v error -y -ss 5.4 -i $A/odin-africa-chase-v2.mp4 -frames:v 1 -c:v libwebp -quality 80 $W/chase-poster.webp
# the scroll film again, with a keyframe every 6 frames so scrubbing is smooth, and without the end card
ffmpeg -v error -y -i $A/odin-africa-chase-v2.mp4 -t 10.4 -an -vf scale=1280:-2 -c:v libx264 -preset slow -crf 26 -g 6 -pix_fmt yuv420p -movflags +faststart $W/chase-scrub.mp4
# 9:16 reels, with the disclosure burned in so it travels with the file
F=$(fc-match -f '%{file}' 'DejaVu Sans:bold')
reel() { ffmpeg -v error -y -ss "$2" -t "$3" -i $A/odin-africa-chase-v2.mp4 -an -vf "crop=405:720:$4:0,scale=720:1280:flags=lanczos,drawtext=fontfile=$F:text='$5':x=40:y=h-190:fontsize=40:fontcolor=white:shadowx=2:shadowy=2,drawtext=fontfile=$F:text='ODIN  ·  AI CHARACTER  ·  ÆTY ONE':x=40:y=h-120:fontsize=26:fontcolor=white@0.9:shadowx=2:shadowy=2" -c:v libx264 -crf 24 -pix_fmt yuv420p -movflags +faststart $A/reels/$1.mp4
  ffmpeg -v error -y -ss 1 -i $A/reels/$1.mp4 -frames:v 1 -c:v libwebp -quality 80 $A/reels/$1.webp; }
reel 01-company 0.0 3.9 '425-30*t' 'I had company.'
reel 02-watch 4.1 2.9 '440' 'Still on time.'
reel 03-jump 7.0 3.4 '450' 'The bridge was optional.'
