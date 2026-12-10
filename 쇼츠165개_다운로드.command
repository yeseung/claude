#!/bin/bash
# 같은 폴더의 links.txt에 있는 유튜브 쇼츠를 모두 mp4로 내려받습니다.
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

if command -v brew >/dev/null 2>&1; then
  echo "▶ Homebrew로 yt-dlp, ffmpeg 설치/업데이트 중..."
  brew install yt-dlp ffmpeg || brew upgrade yt-dlp
  YTDLP="yt-dlp"
else
  echo "▶ Homebrew가 없어 yt-dlp 단독 실행 파일을 받습니다..."
  mkdir -p "$DIR/.bin"
  curl -L -o "$DIR/.bin/yt-dlp" "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos"
  chmod +x "$DIR/.bin/yt-dlp"
  YTDLP="$DIR/.bin/yt-dlp"
fi

if command -v ffmpeg >/dev/null 2>&1; then
  FMT="bv*+ba/b"
else
  echo "⚠ ffmpeg가 없어 영상+소리가 합쳐진 단일 파일로 받습니다."
  FMT="b[ext=mp4]/b"
fi

TOTAL=$(grep -c 'http' "$DIR/links.txt")
echo "▶ 총 ${TOTAL}개 다운로드 시작 (이미 받은 영상은 건너뜁니다)"
"$YTDLP" -f "$FMT" --merge-output-format mp4 \
  -a "$DIR/links.txt" \
  --download-archive "$DIR/.downloaded.txt" \
  --ignore-errors --no-overwrites \
  --sleep-requests 1 --min-sleep-interval 1 --max-sleep-interval 3 \
  -o "%(title).80s [%(id)s].%(ext)s"

echo
DONE=$(wc -l < "$DIR/.downloaded.txt" 2>/dev/null | tr -d ' ')
echo "✅ 완료: ${DONE:-0}/${TOTAL}개. 저장 위치: $DIR"
echo "   (실패한 영상이 있으면 이 파일을 다시 더블클릭하면 그것만 다시 시도합니다)"
open "$DIR"
read -n 1 -s -r -p "아무 키나 누르면 창이 닫힙니다..."
