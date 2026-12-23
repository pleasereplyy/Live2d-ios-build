#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"
mkdir -p results
export SDKROOT=iphoneos
export GLUEGEN_CPPTASKS_FILE=make/lib/gluegen-cpptasks-ios-aarch64.xml
xcrun --sdk iphoneos --show-sdk-path
java -version
ant -version
(cd gluegen/make && ant -Drootrel.build=build-ios-arm64 all) 2>&1 | tee results/gluegen.log
(cd jogl/make && ant -Drootrel.build=build-ios-arm64 all.but-archives) 2>&1 | tee results/jogl.log
for project in gluegen jogl; do
  find "$project/build-ios-arm64" -type f \( -name '*.jar' -o -name '*.dylib' -o -name '*.a' \) -print | while IFS= read -r f; do
    mkdir -p "results/$(dirname "$f")"
    cp "$f" "results/$f"
    case "$f" in *.dylib) xcrun vtool -show-build "$f" >> results/native-platforms.txt 2>&1 || true;; esac
  done
done
