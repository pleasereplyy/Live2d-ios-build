#include "jogamp_static_jni.h"
#include <dlfcn.h>
#include <pthread.h>
#include <unistd.h>
#include "jni.h"
typedef jint (*JogAmpOnLoad)(JavaVM *, void *);
typedef jint (*GetCreatedVMs)(JavaVM **, jsize, jsize *);
static void *JogAmpRegisterThread(void *unused) {
    (void)unused;
    GetCreatedVMs getVMs = (GetCreatedVMs)dlsym(RTLD_DEFAULT, "JNI_GetCreatedJavaVMs");
    if (!getVMs) return NULL;
    JavaVM *vm = NULL; jsize count = 0;
    for (int i = 0; i < 600; ++i) {
        if ((*getVMs)(&vm, 1, &count) == 0 && count > 0 && vm) break;
        usleep(100000);
    }
    if (!vm) return NULL;
    const char *names[] = { "JNI_OnLoad_gluegen_rt", "JNI_OnLoad_nativewindow_ios", "JNI_OnLoad_newt_head", "JNI_OnLoad_jogl_mobile" };
    for (unsigned i = 0; i < sizeof(names) / sizeof(names[0]); ++i) {
        JogAmpOnLoad fn = (JogAmpOnLoad)dlsym(RTLD_DEFAULT, names[i]);
        if (fn) (void)fn(vm, NULL);
    }
    return NULL;
}
void JogAmpStartStaticJNIRegistration(void) {
    pthread_t thread;
    if (pthread_create(&thread, NULL, JogAmpRegisterThread, NULL) == 0) pthread_detach(thread);
}
