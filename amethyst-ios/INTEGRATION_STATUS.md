# Integration status

The interrupted extraction completed. The `inspect` tree contains the extracted Amethyst source, JogAmp build results, and repository snapshot. The original archives remain untouched.

The working tree contains the four arm64 Mach-O static JogAmp archives under `Amethyst-iOS-main/Natives/JogAmp`, the iOS Java JARs under `JavaApp/libs/jogamp-ios`, an iOS diagnostic probe, a launcher `os.name=iOS` override, CMake archive link inputs, and a macOS GitHub Actions workflow.

Static archives cannot satisfy `System.loadLibrary("gluegen_rt")` by themselves. JNI_OnLoad registration with the active JavaVM or signed dynamic libraries remain to be implemented and validated on a macOS runner and physical iPhone. No IPA is claimed from this WSL environment.
