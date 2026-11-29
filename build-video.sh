#!/bin/bash
# Final render for make.fun bounty "Nine seconds before the deadline"
# slug: post-x-nine-seconds-before-the-20261129-0600 — $100, closes Tue 1 Dec 2026 13:00 WIB
# Creative (decided in this session): a 10-second vertical countdown.
#   0.0-7.0s: ink-black screen, make.fun brand badge top-left (official overlay,
#   untouched), big countdown 10 -> 1 (0.7s each), rotating lines
#   "entries are landing..." / "the leaderboard is settling..." / "LOCKED.",
#   bottom line "$100 on the line - top 50 share it".
#   7.0-10.0s: official referral end card (press-kit 9:16 MP4 on magenta,
#   used as-is) with Lucky's own referral code 4ha9jy2z typed into its field
#   (DejaVu Sans Mono Bold, ink #191419 — press kit asks JetBrains Mono Bold
#   or Inter Bold; neither font is installed here, mono bold is the closest).
# Play code for the post text (verified via authenticated API, n=0 of 4):
#   makefun-wallaby-cheddar-biscuit
# Referral code (verified via GET /api/me/referrals): 4ha9jy2z
# NOTE: this script is re-run inside the builder session whose transcripts are
# bundled with the entry, so the submitted video (nine-seconds.mp4) is rendered
# by this session, not copied from the earlier preview render.
set -e
cd "$(dirname "$0")"
BOLD=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
MONO=/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf

# --- Clip A: 7s countdown (silent AAC so the concat has audio throughout) ---
ffmpeg -y -v error \
 -f lavfi -i "color=c=0x191419:s=1080x1920:r=30:d=7" \
 -i assets/makefun-badge-9x16.png \
 -f lavfi -i "anullsrc=r=48000:cl=stereo:d=7" \
 -filter_complex "\
[0:v][1:v]overlay=0:0[bg]; \
[bg]drawtext=fontfile=$BOLD:text='NINE SECONDS':fontsize=96:fontcolor=white:x=(w-text_w)/2:y=560, \
drawtext=fontfile=$BOLD:text='BEFORE THE DEADLINE':fontsize=64:fontcolor=0xE6007E:x=(w-text_w)/2:y=680, \
drawtext=fontfile=$MONO:text='10':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,0,0.7)', \
drawtext=fontfile=$MONO:text='9':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,0.7,1.4)', \
drawtext=fontfile=$MONO:text='8':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,1.4,2.1)', \
drawtext=fontfile=$MONO:text='7':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,2.1,2.8)', \
drawtext=fontfile=$MONO:text='6':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,2.8,3.5)', \
drawtext=fontfile=$MONO:text='5':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,3.5,4.2)', \
drawtext=fontfile=$MONO:text='4':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,4.2,4.9)', \
drawtext=fontfile=$MONO:text='3':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,4.9,5.6)', \
drawtext=fontfile=$MONO:text='2':fontsize=430:fontcolor=white:x=(w-text_w)/2:y=880:enable='between(t,5.6,6.3)', \
drawtext=fontfile=$MONO:text='1':fontsize=430:fontcolor=0xE6007E:x=(w-text_w)/2:y=880:enable='between(t,6.3,7)', \
drawtext=fontfile=$BOLD:text='entries are landing...':fontsize=52:fontcolor=white:x=(w-text_w)/2:y=1420:enable='between(t,0,2.3)', \
drawtext=fontfile=$BOLD:text='the leaderboard is settling...':fontsize=52:fontcolor=white:x=(w-text_w)/2:y=1420:enable='between(t,2.3,4.6)', \
drawtext=fontfile=$BOLD:text='LOCKED.':fontsize=64:fontcolor=0xE6007E:x=(w-text_w)/2:y=1400:enable='between(t,4.6,7)', \
 drawtext=fontfile=$BOLD:text='the last entry made it in.':fontsize=44:fontcolor=white:x=(w-text_w)/2:y=1495:enable='between(t,4.6,7)', \
drawtext=fontfile=$BOLD:text='\$100 on the line - top 50 share it':fontsize=44:fontcolor=white:x=(w-text_w)/2:y=1600, \
drawbox=x=0:y=1902:w='1080*(1-t/7)':h=18:color=0xE6007E:t=fill[v]" \
 -map "[v]" -map 2:a -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -shortest clip-a.mp4

# --- Clip B: 3s official end card with the referral code typed in ---
ffmpeg -y -v error -i assets/makefun-card-9x16.mp4 \
 -f lavfi -i "anullsrc=r=48000:cl=stereo:d=3" \
 -vf "drawtext=fontfile=$MONO:text='4ha9jy2z':fontsize=68:fontcolor=0x191419:x='470-text_w/2':y=1262" \
 -map 0:v -map 1:a -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -shortest clip-b.mp4

# --- Concat to the 10s final ---
ffmpeg -y -v error -i clip-a.mp4 -i clip-b.mp4 \
 -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[outv][outa]" \
 -map "[outv]" -map "[outa]" -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac nine-seconds.mp4

ffprobe -v error -show_entries format=duration,size -of default=noprint_wrappers=1 nine-seconds.mp4
for t in 0.5 3.5 6.8 8.5; do ffmpeg -y -v error -ss $t -i nine-seconds.mp4 -frames:v 1 "frame-$t.png"; done
ls -la nine-seconds.mp4 frame-*.png
