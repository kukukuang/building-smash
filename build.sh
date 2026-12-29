#!/usr/bin/env bash
# 배포용 파일을 dist/에 만든다.
#   SITE_URL        사이트 주소 (예: https://example.com). 링크 미리보기에 쓴다
#   ADSENSE_CLIENT  애드센스 게시자 ID (예: ca-pub-1234567890123456). 비우면 광고가 꺼진다
#   ADSENSE_SLOT    소개 페이지에 넣을 광고 단위 번호. 없어도 된다
#   CONTACT_EMAIL   개인정보 안내에 적을 이메일
set -euo pipefail
cd "$(dirname "$0")"

SITE_URL="${SITE_URL:-${CF_PAGES_URL:-${URL:-}}}"; SITE_URL="${SITE_URL%/}"
CLIENT="${ADSENSE_CLIENT:-}"; SLOT="${ADSENSE_SLOT:-}"; MAIL="${CONTACT_EMAIL:-}"

[[ -z "$SITE_URL" || "$SITE_URL" =~ ^https?://[A-Za-z0-9._:/~-]+$ ]] || { echo "SITE_URL 형식이 맞지 않아요: $SITE_URL" >&2; exit 1; }
[[ -z "$CLIENT" || "$CLIENT" =~ ^ca-pub-[0-9]+$ ]] || { echo "ADSENSE_CLIENT는 ca-pub-숫자 형식이어야 해요" >&2; exit 1; }
[[ -z "$SLOT" || "$SLOT" =~ ^[0-9]+$ ]] || { echo "ADSENSE_SLOT은 숫자여야 해요" >&2; exit 1; }
[[ -z "$MAIL" || "$MAIL" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+$ ]] || { echo "CONTACT_EMAIL 형식이 맞지 않아요" >&2; exit 1; }

rm -rf dist; mkdir -p dist
cp -r index.html privacy.html ads.js manifest.webmanifest robots.txt .nojekyll assets play dist/

for f in dist/index.html dist/privacy.html dist/play/index.html dist/ads.js; do
  sed -i.bak \
    -e "s|__SITE_URL__|$SITE_URL|g" \
    -e "s|__ADSENSE_CLIENT__|$CLIENT|g" \
    -e "s|__ADSENSE_SLOT__|$SLOT|g" \
    -e "s|__CONTACT__|${MAIL:-게임을 소개한 글의 댓글}|g" "$f"
  rm "$f.bak"
done

if [[ -n "$CLIENT" ]]; then
  echo "google.com, ${CLIENT#ca-}, DIRECT, f08c47fec0942fa0" > dist/ads.txt
else
  for f in dist/index.html dist/play/index.html; do sed -i.bak '/google-adsense-account/d' "$f"; rm "$f.bak"; done
fi
if [[ -n "$SITE_URL" ]]; then
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>%s/</loc></url><url><loc>%s/play/</loc></url><url><loc>%s/privacy.html</loc></url></urlset>\n' "$SITE_URL" "$SITE_URL" "$SITE_URL" > dist/sitemap.xml
  echo "Sitemap: $SITE_URL/sitemap.xml" >> dist/robots.txt
fi
echo "dist/ 완성 (주소: ${SITE_URL:-없음}, 광고: ${CLIENT:-꺼짐})"
