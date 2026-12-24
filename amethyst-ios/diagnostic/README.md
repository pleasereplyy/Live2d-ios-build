# iOS JogAmp diagnostic

The workflow compiles `IosJogAmpProbe.jar` against the supplied GlueGen and JOGL mobile JARs. Run it through Amethyst's Java launcher. Expected initial output includes `IOS` and `ARM64`. `GLProfile.initSingleton()` then tests the statically registered JNI entry points and iOS OpenGL path.
