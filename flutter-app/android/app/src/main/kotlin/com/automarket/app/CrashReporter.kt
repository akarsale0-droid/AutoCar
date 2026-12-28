package com.automarket.app

import android.content.Context
import android.util.Log
import java.io.File

/**
 * Diagnostic crash capture (temporary, user-approved 2026-12-28):
 * installs native signal handlers via JNI and appends phase markers to a
 * file in internal storage. The report is shown on-screen by
 * [DiagActivity] on the next launch; nothing is uploaded anywhere.
 */
object CrashReporter {
    private const val TAG = "CrashReporter"
    const val REPORT_DIR = "crashdiag"
    const val REPORT_FILE = "report.txt"

    private var loaded = false

    init {
        try {
            System.loadLibrary("crashreporter")
            loaded = true
        } catch (t: Throwable) {
            Log.e(TAG, "failed to load crashreporter lib", t)
        }
    }

    @JvmStatic
    external fun nativeInstall(reportPath: String): Int

    @JvmStatic
    external fun nativeMarkPhase(phase: String)

    fun reportFile(context: Context): File {
        val dir = File(context.filesDir, REPORT_DIR).apply { mkdirs() }
        return File(dir, REPORT_FILE)
    }

    fun install(context: Context) {
        try {
            val path = reportFile(context).absolutePath
            if (loaded) {
                val n = nativeInstall(path)
                Log.i(TAG, "CrashReporter.install -> $n handlers, path=$path")
            } else {
                Log.e(TAG, "native lib not loaded; phase markers via Kotlin fallback")
                appendPhaseFallback(context, "lib-load-failed")
            }
            markPhase(context, "activity-created")
        } catch (t: Throwable) {
            Log.e(TAG, "CrashReporter.install failed", t)
        }
    }

    fun markPhase(context: Context, phase: String) {
        try {
            if (loaded) {
                nativeMarkPhase(phase)
            } else {
                appendPhaseFallback(context, phase)
            }
        } catch (t: Throwable) {
            Log.e(TAG, "markPhase($phase) failed", t)
            appendPhaseFallback(context, "$phase (native failed: ${t.message})")
        }
    }

    private fun appendPhaseFallback(context: Context, phase: String) {
        try {
            reportFile(context).appendText(
                "PHASE $phase ts=${System.currentTimeMillis() / 1000}\n"
            )
        } catch (_: Throwable) {
        }
    }

    /** Read the report, then clear it so the next crash starts fresh. */
    fun consumeReport(context: Context): String {
        return try {
            val f = reportFile(context)
            val text = if (f.exists()) f.readText() else ""
            f.delete()
            text
        } catch (t: Throwable) {
            "could not read report: ${t.message}"
        }
    }
}
