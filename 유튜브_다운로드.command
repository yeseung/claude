#!/bin/bash
URLS=(
https://www.youtube.com/shorts/P7HnGhKxwLk
https://www.youtube.com/shorts/4XwIws3-_gM
https://www.youtube.com/shorts/bYBM0c4N2mM
https://www.youtube.com/shorts/svSE8FT27d8
https://www.youtube.com/shorts/xtWegaxhgaY
https://www.youtube.com/shorts/iSuoiHtKUtM
https://www.youtube.com/shorts/nVrTGBCcbws
https://www.youtube.com/shorts/ogmsNEdqr70
https://www.youtube.com/shorts/iaX_mQ7yLmY
https://www.youtube.com/shorts/Qp8osi9Kq9Q
https://www.youtube.com/shorts/ecWoMkHI9-4
https://www.youtube.com/shorts/edKKIgaavcA
https://www.youtube.com/shorts/Lp6945xGZ9c
https://www.youtube.com/shorts/f7A0nlproc8
https://www.youtube.com/shorts/I8Pyj_8FTIc
https://www.youtube.com/shorts/-WwcVBgvyI8
https://www.youtube.com/shorts/7ldGVAtflzg
https://www.youtube.com/shorts/q37-UFLUZvs
https://www.youtube.com/shorts/sgefz8-yfmU
https://www.youtube.com/shorts/_ejfRKHSF5c
https://www.youtube.com/shorts/lXGLWeVAoBI
https://www.youtube.com/shorts/Kx2ECYkuouI
https://www.youtube.com/shorts/lcW8tJOaFUQ
https://www.youtube.com/shorts/waxNT0hXDkc
https://www.youtube.com/shorts/5GFx_OpmRbg
https://www.youtube.com/shorts/gxGiLe__NBA
https://www.youtube.com/shorts/Ji0G6BMQ4u8
https://www.youtube.com/shorts/LzFM8etpXKY
https://www.youtube.com/shorts/7nVwbfaLvtY
https://www.youtube.com/shorts/b0iCPgoUZb4
https://www.youtube.com/shorts/2B3FK_8Hokg
https://www.youtube.com/shorts/GBWUciTaTh4
https://www.youtube.com/shorts/gWCLWZYMZNQ
https://www.youtube.com/shorts/fzU-9p_RKkg
https://www.youtube.com/shorts/1SJto0V9oo4
https://www.youtube.com/shorts/shyBn3G8O9k
https://www.youtube.com/shorts/rwMtfiJUH5k
https://www.youtube.com/shorts/fl754bAycAw
https://www.youtube.com/shorts/4nVqMiCQ_bk
https://www.youtube.com/shorts/dt3yg4YxAeA
https://www.youtube.com/shorts/RK88zgnxkLk
https://www.youtube.com/shorts/rSx2CySzEwA
https://www.youtube.com/shorts/zOwpWcsDbIg
https://www.youtube.com/shorts/Zg-0FjtysxU
https://www.youtube.com/shorts/xMjkkDpTG2I
https://www.youtube.com/shorts/_VQ7sRhZgT8
https://www.youtube.com/shorts/WyhJTpwl5Dw
https://www.youtube.com/shorts/_HQOqz8U_FY
https://www.youtube.com/shorts/_e692ZNS2M8
https://www.youtube.com/shorts/p0Gh5A61wfQ
https://www.youtube.com/shorts/kt8zG9hkG9w
https://www.youtube.com/shorts/vgCyGoxLmMM
https://www.youtube.com/shorts/tKziQeQcC8M
https://www.youtube.com/shorts/MzNgNqjrmoQ
https://www.youtube.com/shorts/s2n_rGp4cd4
https://www.youtube.com/shorts/UweuqxZvbpE
https://www.youtube.com/shorts/Zg2LZaSYkZ8
https://www.youtube.com/shorts/tCSwD_Ji50Y
https://www.youtube.com/shorts/HY_u45i7pCo
https://www.youtube.com/shorts/5wbMuZu9tDs
https://www.youtube.com/shorts/f7x-FWDofPk
https://www.youtube.com/shorts/U94hasjJYec
https://www.youtube.com/shorts/lVt7BCSHC28
https://www.youtube.com/shorts/UShCIweOskA
https://www.youtube.com/shorts/URDhE0a6NVU
https://www.youtube.com/shorts/nupEC_vHTT0
https://www.youtube.com/shorts/t1WXAcxOVAY
https://www.youtube.com/shorts/ju3C1ViSLzE
https://www.youtube.com/shorts/z-A155j4c4g
https://www.youtube.com/shorts/fcL17awIpFw
https://www.youtube.com/shorts/rB7BC-BacOQ
)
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

TOTAL=${#URLS[@]}; N=0; FAIL=()
for URL in "${URLS[@]}"; do
  N=$((N+1))
  echo; echo "▶ [$N/$TOTAL] 다운로드 중: $URL"
  "$YTDLP" -f "$FMT" --merge-output-format mp4 --download-archive ".downloaded.txt" \
    -o "%(title).80s [%(id)s].%(ext)s" "$URL" || FAIL+=("$URL")
done

echo
echo "✅ 완료. 저장 위치: $DIR"
if [ ${#FAIL[@]} -gt 0 ]; then
  echo "❌ 실패한 링크 ${#FAIL[@]}개 (다시 실행하면 받은 건 건너뛰고 재시도합니다):"
  printf '  %s\n' "${FAIL[@]}"
fi
open "$DIR"
read -n 1 -s -r -p "아무 키나 누르면 창이 닫힙니다..."
