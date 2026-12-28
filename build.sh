#!/bin/zsh
# Construit KeyLight.app sans Xcode (Command Line Tools seulement).
# ./build.sh            -> build/KeyLight.app
# ./build.sh --install  -> copie aussi dans ~/Applications et l'enregistre
set -euo pipefail
cd "${0:A:h}"

app=build/KeyLight.app
appex=$app/Contents/PlugIns/KeyLightControls.appex
target=arm64-apple-macos26.0

rm -rf $app
mkdir -p $app/Contents/{MacOS,Resources} $appex/Contents/{MacOS,Resources}

pids=()

swiftc -O -swift-version 5 -target $target -parse-as-library -module-name KeyLight \
  Shared/*.swift App/*.swift -o $app/Contents/MacOS/KeyLight & pids+=$!
swiftc -O -swift-version 5 -target $target -parse-as-library -module-name KeyLightControls \
  -application-extension -Xlinker -e -Xlinker _NSExtensionMain \
  Shared/*.swift Controls/*.swift -o $appex/Contents/MacOS/KeyLightControls & pids+=$!
for pid in $pids; do wait $pid; done

if [[ ! -f build/KeyLight.icns || icon.swift -nt build/KeyLight.icns ]]; then
  mkdir -p build/KeyLight.iconset
  swift icon.swift build/KeyLight.iconset
  iconutil -c icns build/KeyLight.iconset -o build/KeyLight.icns
fi
cp build/KeyLight.icns $app/Contents/Resources/
cp App/Info.plist $app/Contents/Info.plist
cp Controls/Info.plist $appex/Contents/Info.plist
python3 metadata.py $appex/Contents/MacOS/KeyLightControls $appex/Contents/Resources/Metadata.appintents

codesign --force --sign - --entitlements Controls/Controls.entitlements $appex
codesign --force --sign - $app
codesign --verify --deep --strict $app
echo "OK  $PWD/$app"

if [[ ${1:-} == --install ]]; then
  mkdir -p ~/Applications
  rm -rf ~/Applications/KeyLight.app
  ditto $app ~/Applications/KeyLight.app
  # macOS garde sinon l'ancienne extension en mémoire
  pkill -x KeyLightControls || true
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f ~/Applications/KeyLight.app
  pluginkit -a ~/Applications/KeyLight.app/Contents/PlugIns/KeyLightControls.appex
  echo "OK  ~/Applications/KeyLight.app"
fi
