#!/bin/bash
URL="https://www.youtube.com/watch?v=hi-0hSuxijU"
SECTION="*1:27:37-1:29:01"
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

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "❌ 구간 자르기와 1440p 합치기에는 ffmpeg가 필요합니다."
  echo "   터미널에서 Homebrew 설치 후 'brew install ffmpeg'를 실행하고 다시 더블클릭하세요."
  read -n 1 -s -r -p "아무 키나 누르면 창이 닫힙니다..."
  exit 1
fi

echo "▶ 다운로드 중 (1440p, 1:27:37~1:29:01): $URL"
"$YTDLP" -f "bv*[height<=1440]+ba/b[height<=1440]/b" -S "res,vcodec:avc" \
  --download-sections "$SECTION" --force-keyframes-at-cuts \
  --merge-output-format mp4 \
  -o "%(title).80s [%(id)s] 1h27m37s-1h29m01s.%(ext)s" "$URL"
echo
echo "✅ 완료. 저장 위치: $DIR"
open "$DIR"
read -n 1 -s -r -p "아무 키나 누르면 창이 닫힙니다..."
