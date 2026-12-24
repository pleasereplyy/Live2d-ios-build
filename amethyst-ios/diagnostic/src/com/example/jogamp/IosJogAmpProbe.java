package com.example.jogamp;
import com.jogamp.common.os.Platform;
import com.jogamp.opengl.*;
import java.nio.ByteBuffer;
public final class IosJogAmpProbe {
 public static void main(String[] args) throws Throwable {
  String host = System.getProperty("os.name");
  System.out.println("Host " + host + " " + System.getProperty("os.arch") + " Java " + System.getProperty("java.version"));
  try {
   for (String lib : new String[]{"gluegen_rt","nativewindow_ios","jogl_mobile","newt_head"}) {
    System.load(System.getenv("BUNDLE_PATH")+"/Frameworks/lib"+lib+".dylib");
    System.out.println("Loaded " + lib);
   }
   try {
    System.setProperty("os.name", "iOS");
    jogamp.common.os.PlatformPropsImpl.initSingleton();
   } finally { System.setProperty("os.name", host); }
   System.out.println(Platform.getOSType()+" "+Platform.getCPUType()+" "+Platform.getOSAndArch());
   if (Platform.getOSType()!=Platform.OSType.IOS || Platform.getCPUType()!=Platform.CPUType.ARM64) throw new AssertionError("Unexpected platform");
   GLProfile.initSingleton();
   System.out.println(GLProfile.glAvailabilityToString());
   GLProfile p = GLProfile.get(GLProfile.GLES2);
   GLCapabilities caps = new GLCapabilities(p);
   caps.setFBO(true);
   GLOffscreenAutoDrawable d = GLDrawableFactory.getFactory(p).createOffscreenAutoDrawable(null,caps,null,64,64);
   try {
    d.display();
    if (!d.invoke(true, drawable -> {
     GL gl = drawable.getGL();
     System.out.println(gl.glGetString(GL.GL_RENDERER)+" "+gl.glGetString(GL.GL_VERSION));
     gl.glClearColor(1,0,0,1);
     gl.glClear(GL.GL_COLOR_BUFFER_BIT);
     ByteBuffer b=ByteBuffer.allocateDirect(4);
     gl.glReadPixels(32,32,1,1,GL.GL_RGBA,GL.GL_UNSIGNED_BYTE,b);
     if (gl.glGetError()!=GL.GL_NO_ERROR || (b.get(0)&255)<250 || b.get(1)!=0 || b.get(2)!=0) throw new AssertionError("Readback failed");
     System.out.println("PASS GLES red pixel");
     return true;
    })) throw new AssertionError("GL callback skipped");
   } finally { d.destroy(); }
  } catch(Throwable t) { t.printStackTrace(System.out); throw t; }
 }
}
