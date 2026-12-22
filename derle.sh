#!/bin/zsh
# Uygulamayı kaynaktan derler: ./derle.sh
set -e
cd "$(dirname "$0")"
AD="Masaüstü Karakteri"; GECICI="$(mktemp -d)"; U="$GECICI/$AD.app"
mkdir -p "$U/Contents/MacOS" "$U/Contents/Resources"
swiftc -O -swift-version 5 -target arm64-apple-macos14.0 -suppress-warnings Kaynak/*.swift -o "$U/Contents/MacOS/karakter"
cp Kaynak/Info.plist "$U/Contents/Info.plist"
"$U/Contents/MacOS/karakter" --simge "$GECICI/simge.png"
S="$GECICI/simge.iconset"; mkdir "$S"
for b in 16 32 128 256 512; do
  sips -z $b $b "$GECICI/simge.png" --out "$S/icon_${b}x${b}.png" >/dev/null
  sips -z $((b*2)) $((b*2)) "$GECICI/simge.png" --out "$S/icon_${b}x${b}@2x.png" >/dev/null
done
iconutil -c icns "$S" -o "$U/Contents/Resources/simge.icns"
xattr -cr "$U"; codesign --force --sign - "$U"
rm -rf "$AD.app"; ditto "$U" "$AD.app"; rm -rf "$GECICI"
echo "Hazır: $AD.app"
