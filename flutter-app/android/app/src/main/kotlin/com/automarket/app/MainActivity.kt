package com.automarket.app

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import java.io.PrintWriter
import java.io.StringWriter

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Diagnostic build: install native crash capture + phase markers so
        // the next instant-exit leaves evidence for DiagActivity to show.
        CrashReporter.install(this)
        CrashReporter.markPhase(this, "main-activity-onCreate-enter")
        try {
            super.onCreate(savedInstanceState)
        } catch (t: Throwable) {
            // Diagnostic v2: record the exact Java-side failure inside
            // FlutterActivity.onCreate (engine creation, plugin
            // registration, ...) before rethrowing so Android still
            // treats it as a crash and the report reaches DiagActivity.
            val sw = StringWriter()
            t.printStackTrace(PrintWriter(sw))
            val trace = sw.toString()
            Log.e("DiagMain", "super.onCreate threw:\n$trace")
            CrashReporter.appendText(
                this,
                "JAVA-FATAL in MainActivity.onCreate super call:\n$trace"
            )
            CrashReporter.markPhase(this, "main-activity-onCreate-threw")
            throw t
        }
        CrashReporter.markPhase(this, "main-activity-onCreate-done")
    }
}
