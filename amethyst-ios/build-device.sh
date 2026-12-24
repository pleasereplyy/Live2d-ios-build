set -euo pipefail
export CMAKE_POLICY_VERSION_MINIMUM=3.5
sdk=$(xcrun --sdk iphoneos --show-sdk-path)
app=Payload/AngelAuraAmethyst.app
mkdir -p Payload jni
for lib in gluegen_rt nativewindow_ios jogl_mobile newt_head; do
  cp Natives/JogAmp/lib$lib.a jni/$lib.o
  xcrun otool -l jni/$lib.o | grep -A3 LC_VERSION_MIN_IPHONEOS
  out=jni/lib$lib.dylib
  deps=""
  if [[ $lib == newt_head ]]; then deps=jni/libnativewindow_ios.dylib; fi
  xcrun --sdk iphoneos clang -Wl,-rpath,@loader_path $deps -arch arm64 -miphoneos-version-min=14.0 -dynamiclib jni/$lib.o \
    -Wl,-alias,_JNI_OnLoad_$lib,_JNI_OnLoad -install_name @rpath/lib$lib.dylib \
    -framework UIKit -framework Foundation -framework QuartzCore -framework OpenGLES -framework CoreFoundation -o "$out"
  xcrun nm -gU "$out" > jni/$lib.symbols
  grep ' _JNI_OnLoad$' jni/$lib.symbols
  grep -c ' _Java_' jni/$lib.symbols
done
fetch_source() {
  mkdir -p Natives/external/"$2"
  curl -fsSL --retry 3 "https://codeload.github.com/$1/$2/tar.gz/$3" | tar xz --strip-components=1 -C Natives/external/"$2"
}
fetch_source khanhduytran0 DBNumberedSlider 4eddc68b5f92247f8afc0f6114d1b92b338749f4
fetch_source khanhduytran0 fishhook ab23646149fd8594545668754a1b7ded56a1b9af
fetch_source AFNetworking AFNetworking d9f589cc2c1fe9d55eb5eea00558010afea7a41e
brew list make >/dev/null 2>&1 || brew install make
# The unsigned build only uses native and java. Neither target signs the app.
sed '/^ifneq ($(call METHOD_DEPCHECK,ldid),1)/,+2d' Makefile > Device.mk
gmake -k -f Device.mk -o dep_mg BOOTJDK="$JAVA_HOME/bin" SDKPATH="$sdk" native java
cp -R Natives/build/AngelAuraAmethyst.app "$app"
cp -R Natives/resources/. "$app/"
mkdir -p "$app/Base.lproj" "$app/libs" "$app/java_runtimes/java-25-openjdk"
cp -R Natives/resources/en.lproj/LaunchScreen.storyboardc "$app/Base.lproj/"
cp Natives/build/*.dylib jni/*.dylib "$app/Frameworks/"
cp JavaApp/libs/others/*.jar JavaApp/build/*.jar JavaApp/libs/jogamp-ios/{gluegen-rt,jogl-all-mobile}.jar "$app/libs/"
cp -R JavaApp/libs/caciocavallo17 "$app/libs_caciocavallo17"
cp diagnostic/IosJogAmpProbe.jar "$app/"
curl -fsSL --retry 3 https://assets.angelauramc.dev/openjdk/ios-arm64/jre25-ios-aarch64.zip -o jre.zip
unzip -q jre.zip
tar xf jre25-*.tar.xz -C "$app/java_runtimes/java-25-openjdk"
cp Natives/build/libawt_xawt.dylib "$app/java_runtimes/java-25-openjdk/lib/"
test -s "$app/java_runtimes/java-25-openjdk/lib/libjli.dylib"
plutil -lint "$app/Info.plist"
chmod +x "$app/AngelAuraAmethyst" "$app/Frameworks/"*.dylib
codesign --remove-signature "$app/AngelAuraAmethyst" || true
if codesign -dv "$app/AngelAuraAmethyst" 2>/dev/null; then exit 1; fi
zip -qry Amethyst-JogAmp-unsigned.ipa Payload
shasum -a 256 Amethyst-JogAmp-unsigned.ipa
