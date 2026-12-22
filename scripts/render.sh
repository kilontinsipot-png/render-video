#!/usr/bin/env bash
set -euo pipefail
mkdir -p output work
MODE="${MODE:-ringan}"
# Ambil video: dari URL atau file pertama di input/
if [ -n "${VIDEO_URL:-}" ]; then
  curl -L "$VIDEO_URL" -o work/video.mp4
else
  VIDEO=$(find input -type f \( -iname '*.mp4' -o -iname '*.mov' -o -iname '*.webm' \) | head -1)
  if [ -z "$VIDEO" ]; then echo "Tidak ada video di input/ dan video_url kosong"; exit 1; fi
  cp "$VIDEO" work/video.mp4
fi
case "$MODE" in
  ringan)
    ffmpeg -y -i work/video.mp4 -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2" -c:v libx264 -crf 23 -preset medium -c:a aac -b:a 160k -movflags +faststart output/hasil-720p.mp4
    ffmpeg -y -i work/video.mp4 -vf "scale=854:480:force_original_aspect_ratio=decrease,pad=854:480:(ow-iw)/2:(oh-ih)/2" -c:v libx264 -crf 28 -preset fast -c:a aac -b:a 128k -movflags +faststart output/hasil-versi-ringan-480p.mp4
    ;;
  loop10menit)
    # Loop mulus: crossfade 1 detik di sambungan, total tepat 600 detik
    DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 work/video.mp4)
    ffmpeg -y -i work/video.mp4 -filter_complex "[0:v]split[a][b];[b]trim=0:1,setpts=PTS-STARTPTS[head];[a]trim=1,setpts=PTS-STARTPTS[body];[body][head]xfade=transition=fade:duration=1:offset=$(python3 -c "print(float('$DUR')-2)")[v]" -map "[v]" -map 0:a? -c:v libx264 -crf 20 -preset medium -c:a aac work/loop-sekali.mp4 || cp work/video.mp4 work/loop-sekali.mp4
    ffmpeg -y -stream_loop -1 -i work/loop-sekali.mp4 -t 600 -c:v libx264 -crf 23 -preset medium -c:a aac -b:a 160k -movflags +faststart output/hasil-loop-10-menit-720p.mp4
    ;;
  gabung-audio)
    if [ -n "${AUDIO_URL:-}" ]; then curl -L "$AUDIO_URL" -o work/lagu.mp3; else cp "$(find input -type f \( -iname '*.mp3' -o -iname '*.wav' -o -iname '*.m4a' \) | head -1)" work/lagu.mp3; fi
    ffmpeg -y -stream_loop -1 -i work/video.mp4 -i work/lagu.mp3 -map 0:v -map 1:a -shortest -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2" -c:v libx264 -crf 23 -preset medium -c:a aac -b:a 192k -movflags +faststart output/hasil-gabung-lagu-720p.mp4
    ;;
esac
ls -lh output/
