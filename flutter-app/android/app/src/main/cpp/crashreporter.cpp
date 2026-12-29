#include <jni.h>
#include <android/log.h>
#include <signal.h>
#include <unistd.h>
#include <fcntl.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>
#include <unwind.h>
#include <dlfcn.h>
#include <link.h>
#include <stdio.h>

#define LOG_TAG "CrashReporter"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

static char g_report_path[512];
static struct sigaction g_old_handlers[16];
static const int k_signals[] = {SIGSEGV, SIGABRT, SIGILL, SIGFPE, SIGBUS, SIGTRAP};
static const int k_signal_count = 6;
static __android_logger_function g_logd_logger = nullptr;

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

// Diagnostic v3: preserve the engine's Android FATAL/ERROR message in the
// local report before the native abort. The callback is installed only when
// API-30 logger symbols are available, and every message is still forwarded
// to logd. No report data is transmitted off-device.
static void capture_android_log(const struct __android_log_message* message) {
    if (message != nullptr && message->priority >= ANDROID_LOG_ERROR) {
        char line[4096];
        const char* tag = message->tag ? message->tag : "?";
        const char* text = message->message ? message->message : "";
        int n = snprintf(line, sizeof(line), "ANDROID-LOG priority=%d tag=%s: %s\n",
                         message->priority, tag, text);
        if (n > 0) {
            line[sizeof(line) - 1] = '\0';
            append_line(line);
        }
    }
    if (g_logd_logger != nullptr) {
        g_logd_logger(message);
    }
}

// ── Backtrace capture (diagnostic v2) ────────────────────────────────────
// Uses libunwind (_Unwind_Backtrace) + dladdr for symbolization. libflutter
// is stripped of .symtab but keeps .dynsym, so frames in exported engine
// symbols resolve to names; everything else resolves to module+offset,
// which still identifies the crashing code path by address.
struct BtState {
    void* frames[64];
    int count;
};

static _Unwind_Reason_Code unwind_cb(_Unwind_Context* ctx, void* arg) {
    BtState* st = static_cast<BtState*>(arg);
    if (st->count >= 64) return _URC_END_OF_STACK;
    st->frames[st->count++] = reinterpret_cast<void*>(_Unwind_GetIP(ctx));
    return _URC_NO_REASON;
}

static void append_hex(char* buf, size_t buf_size, size_t* pos, unsigned long long v) {
    char tmp[20];
    int n = 0;
    if (v == 0) tmp[n++] = '0';
    while (v > 0 && n < 19) { tmp[n++] = "0123456789abcdef"[v & 0xF]; v >>= 4; }
    for (int i = n - 1; i >= 0 && *pos < buf_size - 1; i--) buf[(*pos)++] = tmp[i];
}

static void capture_backtrace(const char* tag) {
    BtState st;
    st.count = 0;
    _Unwind_Backtrace(unwind_cb, &st);
    char line[1024];
    for (int i = 0; i < st.count; i++) {
        Dl_info info;
        memset(&info, 0, sizeof(info));
        bool ok = dladdr(st.frames[i], &info) != 0;
        size_t pos = 0;
        const char* pre = "BT ";
        while (*pre && pos < sizeof(line) - 2) line[pos++] = *pre++;
        // frame index
        int idx = i;
        char idig[4]; int idn = 0;
        if (idx == 0) idig[idn++] = '0';
        char rev[4]; int rn = 0;
        while (idx > 0 && rn < 3) { rev[rn++] = (char)('0' + (idx % 10)); idx /= 10; }
        for (int k = rn - 1; k >= 0; k--) idig[idn++] = rev[k];
        idig[idn] = '\0';
        const char* id = idig;
        while (*id && pos < sizeof(line) - 2) line[pos++] = *id++;
        const char* mid = " ";
        while (*mid && pos < sizeof(line) - 2) line[pos++] = *mid++;
        if (ok && info.dli_fbase) {
            unsigned long long off =
                (unsigned long long)reinterpret_cast<uintptr_t>(st.frames[i]) -
                (unsigned long long)reinterpret_cast<uintptr_t>(info.dli_fbase);
            const char* mp = "0x";
            while (*mp && pos < sizeof(line) - 2) line[pos++] = *mp++;
            append_hex(line, sizeof(line), &pos, off);
            const char* sp = " ";
            while (*sp && pos < sizeof(line) - 2) line[pos++] = *sp++;
            const char* mod = info.dli_fname ? info.dli_fname : "?";
            // basename only
            const char* slash = nullptr;
            for (const char* p = mod; *p; p++) if (*p == '/') slash = p;
            if (slash) mod = slash + 1;
            while (*mod && pos < sizeof(line) - 2) line[pos++] = *mod++;
            if (info.dli_sname) {
                const char* at = " @";
                while (*at && pos < sizeof(line) - 2) line[pos++] = *at++;
                const char* sn = info.dli_sname;
                while (*sn && pos < sizeof(line) - 2) line[pos++] = *sn++;
            }
        } else {
            const char* mp = "0x";
            while (*mp && pos < sizeof(line) - 2) line[pos++] = *mp++;
            append_hex(line, sizeof(line), &pos,
                       (unsigned long long)reinterpret_cast<uintptr_t>(st.frames[i]));
        }
        (void)tag;
        line[pos++] = '\n';
        line[pos] = '\0';
        append_line(line);
    }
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
    // PC of the faulting instruction (ucontext is not passed to our
    // SA_SIGINFO handler beyond ctx; use the unwind IP of frame 0 via a
    // fresh backtrace instead, which starts at this handler).
    capture_backtrace("fatal");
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
    // Android 11/API 30 added the per-process logger hook. Resolve at runtime
    // so this diagnostic library remains loadable on minSdk 24 devices.
    using SetLoggerFn = void (*)(__android_logger_function);
    auto set_logger = reinterpret_cast<SetLoggerFn>(
        dlsym(RTLD_DEFAULT, "__android_log_set_logger"));
    g_logd_logger = reinterpret_cast<__android_logger_function>(
        dlsym(RTLD_DEFAULT, "__android_log_logd_logger"));
    if (set_logger != nullptr && g_logd_logger != nullptr) {
        set_logger(capture_android_log);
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

extern "C" JNIEXPORT void JNICALL
Java_com_automarket_app_CrashReporter_nativeAppendText(JNIEnv* env, jclass clazz, jstring text) {
    (void)clazz;
    const char* t = env->GetStringUTFChars(text, nullptr);
    if (t) {
        append_line(t);
        env->ReleaseStringUTFChars(text, t);
    }
}
