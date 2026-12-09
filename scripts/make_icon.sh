#!/bin/sh
# AppIcon setini docs/appstore/icon-1024.png kaynağından üretir (sips ile yeniden boyutlandırma).
#   sh scripts/make_icon.sh
# Kaynak: 1024x1024 RGBA, macOS şablonu (824 px squircle + 100 px saydam kenar boşluğu).
# İkon artık kodla çizilmez; tasarımı değiştirmek için kaynak PNG'yi değiştirip bu betiği çalıştır.
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
src="$root/docs/appstore/icon-1024.png"
set_dir="$root/App/Assets.xcassets/AppIcon.appiconset"

[ -f "$src" ] || { echo "kaynak yok: $src" >&2; exit 1; }
prop() { sips -g "$1" "$src" | awk -v k="$1" '$1 == k":" {print $2}'; }
[ "$(prop pixelWidth)" = 1024 ] && [ "$(prop pixelHeight)" = 1024 ] || { echo "kaynak 1024x1024 değil: $src" >&2; exit 1; }
[ "$(prop hasAlpha)" = yes ] || { echo "kaynakta alfa kanalı yok: $src" >&2; exit 1; }
mkdir -p "$set_dir"
[ -f "$set_dir/Contents.json" ] || { echo "Contents.json yok: $set_dir" >&2; exit 1; }

for pt in 16 32 128 256 512; do
  sips -s format png -z "$pt" "$pt" "$src" --out "$set_dir/icon_${pt}x${pt}.png" >/dev/null
  px=$((pt * 2))
  sips -s format png -z "$px" "$px" "$src" --out "$set_dir/icon_${pt}x${pt}@2x.png" >/dev/null
done
echo "ikon seti yazıldı: $set_dir"
