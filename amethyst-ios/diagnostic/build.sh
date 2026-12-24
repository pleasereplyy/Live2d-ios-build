set -euo pipefail
cd diagnostic
mkdir -p classes
javac --release 17 -cp '../JavaApp/libs/jogamp-ios/gluegen-rt.jar:../JavaApp/libs/jogamp-ios/jogl-all-mobile.jar' -d classes src/com/example/jogamp/*.java
jar cfe IosJogAmpProbe.jar com.example.jogamp.IosJogAmpProbe -C classes .
