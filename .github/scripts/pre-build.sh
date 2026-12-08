#!/usr/bin/env bash
# BlahBlah's app-specific steps for Dev_deploy_setup's TestFlight workflow (ios-testflight.yml).
# It runs in ios/ after Xcode is selected and before the project is read. These are the steps the
# old testflight.yml ran before Fastlane: JS packages, content check, sherpa-onnx frameworks and
# CocoaPods. Nothing here touches signing.
set -euo pipefail
cd "$GITHUB_WORKSPACE"

npm ci
npm run validate:content

# CocoaPods does not run a podspec's prepare_command for local path pods, so the prebuilt
# sherpa-onnx + onnxruntime xcframeworks are vendored into the blah-neural-tts module here,
# before pod install.
MOD="node_modules/blah-neural-tts"
DEST="$MOD/frameworks"
if [ -d "$DEST/sherpa-onnx.xcframework" ] && [ -d "$DEST/onnxruntime.xcframework" ]; then
  echo "sherpa-onnx frameworks already present"
else
  mkdir -p "$DEST" work
  (
    cd work
    VER="1.10.32"
    URL="https://github.com/k2-fsa/sherpa-onnx/releases/download/v${VER}/sherpa-onnx-v${VER}-ios.tar.bz2"
    echo "Trying pinned: $URL"
    if ! curl -fL "$URL" -o sherpa.tar.bz2; then
      echo "Pinned missing, discovering a valid iOS asset from the API"
      ASSET=$(curl -fsL "https://api.github.com/repos/k2-fsa/sherpa-onnx/releases?per_page=50" \
        | grep -oE 'https://[^"]*sherpa-onnx-v[0-9.]+-ios\.tar\.bz2' | head -n1)
      echo "Discovered: $ASSET"; test -n "$ASSET"
      curl -fL "$ASSET" -o sherpa.tar.bz2
    fi
    tar -xjf sherpa.tar.bz2
  )
  SO=$(find work -type d -name "sherpa-onnx.xcframework" | head -n1)
  ORT=$(find work -type d -name "onnxruntime.xcframework" | head -n1)
  echo "sherpa: $SO"; echo "onnx: $ORT"
  test -n "$SO" && test -n "$ORT"
  rm -rf "$DEST/sherpa-onnx.xcframework" "$DEST/onnxruntime.xcframework"
  cp -R "$SO" "$DEST/sherpa-onnx.xcframework"
  cp -R "$ORT" "$DEST/onnxruntime.xcframework"
  rm -rf work
  echo "Vendored:"; ls -1 "$DEST"

  # Copy the sherpa-onnx C-API headers next to the module source so `#import "c-api.h"` resolves
  # whatever the xcframework's layout. Must happen before pod install so source_files picks them up.
  HDR=$(find "$DEST/sherpa-onnx.xcframework" -name "c-api.h" | head -n1)
  echo "c-api.h: $HDR"; test -n "$HDR"
  cp "$(dirname "$HDR")"/*.h "$MOD/ios/" 2>/dev/null || cp "$HDR" "$MOD/ios/"
fi

# The React Native New Architecture stays off: several native modules (react-native-tts among
# them) don't run under it, which silently breaks text-to-speech.
RCT_NEW_ARCH_ENABLED=0 bundle exec pod install --project-directory=ios
