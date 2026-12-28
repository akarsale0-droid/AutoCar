#include <jni.h>
#include <android/log.h>
#include <signal.h>
#include <unistd.h>
#include <fcntl.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>

#define LOG_TAG "CrashReporter"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

static char g_report_path[512];
static struct sigaction g_old_handlers[16];
static const int k_signals[] = {SIGSEGV, SIGABRT, SIGILL, SIGFPE, SIGBUS, SIGTRAP};
static const int k_signal_count = 6;

static const char* signal_name(int sig) {
    switch (sig) {
        case SIGSEGV: return "SIGSEGV";
        case SIGABRT: return "SIGABRT";
        case SIGILL: return "SIGILL";
        case SIGFPE: return "SIGFPE";
        case SIGBUS: return "SIGBUS";
        case SIGTRAP: return "SIGTRAP";
        default: return "UNKNOWN";
    }
}

// Best-effort async-signal-safe append to the report file. Uses only
// open/write/close with stack buffers. Returns nothing.
static void append_line(const char* text) {
    if (g_report_path[0] == '\0' || text == nullptr) return;
    int fd = open(g_report_path, O_WRONLY | O_CREAT | O_APPEND, 0644);
    if (fd < 0) return;
    size_t len = strlen(text);
    ssize_t w = write(fd, text, len);
    (void)w;
    close(fd);
}

static void handler(int sig, siginfo_t* info, void* ctx) {
    (void)ctx;
    char buf[256];
    // Format manually to avoid snprintf (not strictly async-signal-safe).
    // Keep it simple: write "FATAL signal=<name> code=<sig>\n".
    const char* name = signal_name(sig);
    size_t pos = 0;
    const char* prefix = "FATAL signal=";
    while (*prefix && pos < sizeof(buf) - 32) buf[pos++] = *prefix++;
    while (*name && pos < sizeof(buf) - 32) buf[pos++] = *name++;
    const char* mid = " code=";
    while (*mid && pos < sizeof(buf) - 32) buf[pos++] = *mid++;
    int code = sig;
    char digits[12];
    int dlen = 0;
    if (code == 0) digits[dlen++] = '0';
    while (code > 0 && dlen < 11) { digits[dlen++] = (char)('0' + (code % 10)); code /= 10; }
    for (int i = dlen - 1; i >= 0 && pos < sizeof(buf) - 32; i--) buf[pos++] = digits[i];
    buf[pos++] = '\n';
    buf[pos] = '\0';
    append_line(buf);
    LOGE("FATAL signal %s(%d) fault_addr=%p", signal_name(sig), sig,
         info ? info->si_addr : nullptr);

    struct sigaction* old = nullptr;
    for (int i = 0; i < k_signal_count; i++) {
        if (k_signals[i] == sig) { old = &g_old_handlers[i]; break; }
    }
    if (old && (old->sa_flags & SA_SIGINFO) && old->sa_sigaction) {
        sigaction(sig, old, nullptr);
    } else {
        signal(sig, SIG_DFL);
    }
    raise(sig);
    _exit(128 + sig);
}

extern "C" JNIEXPORT jint JNICALL
Java_com_automarket_app_CrashReporter_nativeInstall(JNIEnv* env, jclass clazz, jstring reportPath) {
    (void)clazz;
    const char* path = env->GetStringUTFChars(reportPath, nullptr);
    if (path) {
        strncpy(g_report_path, path, sizeof(g_report_path) - 1);
        g_report_path[sizeof(g_report_path) - 1] = '\0';
        env->ReleaseStringUTFChars(reportPath, path);
    }
    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_sigaction = handler;
    sa.sa_flags = SA_SIGINFO;
    sigemptyset(&sa.sa_mask);
    int installed = 0;
    for (int i = 0; i < k_signal_count; i++) {
        if (sigaction(k_signals[i], &sa, &g_old_handlers[i]) == 0) installed++;
    }
    LOGI("native crash handlers installed: %d (path=%s)", installed, g_report_path);
    return installed;
}

extern "C" JNIEXPORT void JNICALL
Java_com_automarket_app_CrashReporter_nativeMarkPhase(JNIEnv* env, jclass clazz, jstring phase) {
    (void)clazz;
    const char* p = env->GetStringUTFChars(phase, nullptr);
    if (p) {
        char buf[512];
        time_t now = time(nullptr);
        // "PHASE <phase> ts=<epoch>\n"
        size_t pos = 0;
        const char* pre = "PHASE ";
        while (*pre && pos < sizeof(buf) - 64) buf[pos++] = *pre++;
        const char* q = p;
        while (*q && pos < sizeof(buf) - 64) buf[pos++] = *q++;
        const char* mid = " ts=";
        while (*mid && pos < sizeof(buf) - 64) buf[pos++] = *mid++;
        long long v = (long long)now;
        char digits[24];
        int dlen = 0;
        if (v == 0) digits[dlen++] = '0';
        bool neg = v < 0;
        if (neg) v = -v;
        while (v > 0 && dlen < 23) { digits[dlen++] = (char)('0' + (v % 10)); v /= 10; }
        if (neg && pos < sizeof(buf) - 64) buf[pos++] = '-';
        for (int i = dlen - 1; i >= 0 && pos < sizeof(buf) - 64; i--) buf[pos++] = digits[i];
        buf[pos++] = '\n';
        buf[pos] = '\0';
        append_line(buf);
        env->ReleaseStringUTFChars(phase, p);
    }
}
