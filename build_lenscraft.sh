#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/Sources/main.swift"
VERSION="${LENSCRAFT_VERSION:-1.2.1}"
MODE="install"
DIST_DIR="$ROOT/dist"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dist)
      MODE="dist"
      shift
      ;;
    --release)
      MODE="release"
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then
        VERSION="$2"
        shift 2
      else
        shift
      fi
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

BUILD_TMP="${BUILD_TMP:-$ROOT/.build/lenscraft}"
mkdir -p "$BUILD_TMP"

if [[ "$MODE" == "install" ]]; then
  APP_BUNDLE="${APP_BUNDLE:-/Applications/LensCraft.app}"
else
  mkdir -p "$DIST_DIR"
  APP_BUNDLE="$BUILD_TMP/LensCraft.app"
  rm -rf "$APP_BUNDLE"
fi

echo "[1/4] Compiling LensCraft v${VERSION} universal binary (arm64 + x86_64, minos 13.0)..."
swiftc -O -target arm64-apple-macos13.0 -parse-as-library \
  -framework SwiftUI -framework AppKit -framework CoreImage -framework ImageIO -framework PDFKit -framework UniformTypeIdentifiers \
  "$SRC" -o "$BUILD_TMP/LensCraft-arm64"

swiftc -O -target x86_64-apple-macos13.0 -parse-as-library \
  -framework SwiftUI -framework AppKit -framework CoreImage -framework ImageIO -framework PDFKit -framework UniformTypeIdentifiers \
  "$SRC" -o "$BUILD_TMP/LensCraft-x86_64"

lipo -create -output "$BUILD_TMP/LensCraft" "$BUILD_TMP/LensCraft-arm64" "$BUILD_TMP/LensCraft-x86_64"

echo "[2/4] Assembling $APP_BUNDLE ..."
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"
cp "$BUILD_TMP/LensCraft" "$APP_BUNDLE/Contents/MacOS/LensCraft"
chmod +x "$APP_BUNDLE/Contents/MacOS/LensCraft"

# Generate .icns on the fly from assets/lenscraft-512.png if LensCraft.icns is absent
if [[ -f "$ROOT/assets/LensCraft.icns" ]]; then
  cp "$ROOT/assets/LensCraft.icns" "$APP_BUNDLE/Contents/Resources/LensCraft.icns"
elif [[ -f "$ROOT/assets/lenscraft-512.png" ]]; then
  ICONSET="$BUILD_TMP/LensCraft.iconset"
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  for sz in 16 32 128 256 512; do
    sips -z "$sz" "$sz" "$ROOT/assets/lenscraft-512.png" --out "$ICONSET/icon_${sz}x${sz}.png" >/dev/null
    sz2=$((sz * 2))
    if [[ "$sz2" -le 512 ]]; then
      sips -z "$sz2" "$sz2" "$ROOT/assets/lenscraft-512.png" --out "$ICONSET/icon_${sz}x${sz}@2x.png" >/dev/null
    fi
  done
  cp "$ROOT/assets/lenscraft-512.png" "$ICONSET/icon_512x512@2x.png"
  iconutil -c icns "$ICONSET" -o "$APP_BUNDLE/Contents/Resources/LensCraft.icns"
fi

cat > "$APP_BUNDLE/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleLocalizations</key>
  <array>
    <string>en</string>
    <string>zh-Hans</string>
    <string>zh-Hant</string>
    <string>ja</string>
    <string>ko</string>
  </array>
  <key>CFBundleDisplayName</key>
  <string>LensCraft</string>
  <key>CFBundleName</key>
  <string>LensCraft</string>
  <key>CFBundleExecutable</key>
  <string>LensCraft</string>
  <key>CFBundleIdentifier</key>
  <string>io.github.mofinnear.lenscraft</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>${VERSION}</string>
  <key>CFBundleVersion</key>
  <string>${VERSION}</string>
  <key>CFBundleIconFile</key>
  <string>LensCraft</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.photography</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSHumanReadableCopyright</key>
  <string>MIT License — mofinnear &amp; LensCraft Contributors</string>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
  <key>CFBundleDocumentTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeName</key>
      <string>Image Document</string>
      <key>CFBundleTypeRole</key>
      <string>Viewer</string>
      <key>LSHandlerRank</key>
      <string>Default</string>
      <key>CFBundleTypeExtensions</key>
      <array>
        <string>png</string>
        <string>jpg</string>
        <string>jpeg</string>
        <string>jpe</string>
        <string>webp</string>
        <string>gif</string>
        <string>heic</string>
        <string>heif</string>
        <string>heics</string>
        <string>tiff</string>
        <string>tif</string>
        <string>bmp</string>
        <string>ico</string>
        <string>icns</string>
        <string>avif</string>
        <string>jxl</string>
        <string>jp2</string>
        <string>j2k</string>
        <string>svg</string>
        <string>psd</string>
        <string>tga</string>
        <string>exr</string>
        <string>hdr</string>
        <string>pbm</string>
        <string>pgm</string>
        <string>ppm</string>
        <string>pnm</string>
        <string>pict</string>
        <string>pct</string>
        <string>sgi</string>
      </array>
      <key>LSItemContentTypes</key>
      <array>
        <string>public.image</string>
        <string>public.png</string>
        <string>public.jpeg</string>
        <string>public.jpeg-2000</string>
        <string>public.jpeg-xl</string>
        <string>org.webmproject.webp</string>
        <string>com.compuserve.gif</string>
        <string>public.heic</string>
        <string>public.heif</string>
        <string>public.tiff</string>
        <string>com.microsoft.bmp</string>
        <string>com.microsoft.ico</string>
        <string>com.apple.icns</string>
        <string>public.svg-image</string>
        <string>public.avif</string>
        <string>com.adobe.photoshop-image</string>
        <string>com.truevision.tga-image</string>
        <string>com.ilm.openexr-image</string>
      </array>
    </dict>
    <dict>
      <key>CFBundleTypeName</key>
      <string>Camera RAW Image</string>
      <key>CFBundleTypeRole</key>
      <string>Viewer</string>
      <key>LSHandlerRank</key>
      <string>Default</string>
      <key>CFBundleTypeExtensions</key>
      <array>
        <string>dng</string>
        <string>cr2</string>
        <string>cr3</string>
        <string>nef</string>
        <string>arw</string>
        <string>orf</string>
        <string>rw2</string>
        <string>raf</string>
        <string>pef</string>
        <string>srw</string>
        <string>raw</string>
      </array>
      <key>LSItemContentTypes</key>
      <array>
        <string>public.camera-raw-image</string>
        <string>com.adobe.raw-image</string>
      </array>
    </dict>
    <dict>
      <key>CFBundleTypeName</key>
      <string>PDF Document</string>
      <key>CFBundleTypeRole</key>
      <string>Viewer</string>
      <key>LSHandlerRank</key>
      <string>Alternate</string>
      <key>CFBundleTypeExtensions</key>
      <array>
        <string>pdf</string>
      </array>
      <key>LSItemContentTypes</key>
      <array>
        <string>com.adobe.pdf</string>
      </array>
    </dict>
  </array>
</dict>
</plist>
PLIST

plutil -lint "$APP_BUNDLE/Contents/Info.plist"

echo "[3/4] Ad-hoc signing & verifying..."
xattr -cr "$APP_BUNDLE" 2>/dev/null || true
codesign --force --deep --sign - "$APP_BUNDLE"
codesign -v "$APP_BUNDLE"

echo "[4/4] Running headless self-test..."
"$APP_BUNDLE/Contents/MacOS/LensCraft" --version
"$APP_BUNDLE/Contents/MacOS/LensCraft" --self-test
file "$APP_BUNDLE/Contents/MacOS/LensCraft"

if [[ "$MODE" == "install" ]]; then
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R -trusted "$APP_BUNDLE" >/dev/null 2>&1 || true
  echo "[DONE] Installed $APP_BUNDLE"
else
  DMG_NAME="lenscraft-${VERSION}-macos-universal.dmg"
  DMG_PATH="$DIST_DIR/$DMG_NAME"
  STAGING="$BUILD_TMP/dmg-staging"
  rm -rf "$STAGING" "$DMG_PATH"
  mkdir -p "$STAGING"
  cp -R "$APP_BUNDLE" "$STAGING/LensCraft.app"
  ln -s /Applications "$STAGING/Applications"
  hdiutil create -volname "LensCraft ${VERSION}" -srcfolder "$STAGING" -ov -format UDZO "$DMG_PATH"
  (cd "$DIST_DIR" && shasum -a 256 "$DMG_NAME" > SHA256SUMS.txt)
  echo "[DONE] Packaged $DMG_PATH"
  cat "$DIST_DIR/SHA256SUMS.txt"
fi
