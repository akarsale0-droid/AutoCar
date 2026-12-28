package com.automarket.app

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Diagnostic build: install native crash capture + phase markers so
        // the next instant-exit leaves evidence for DiagActivity to show.
        CrashReporter.install(this)
        CrashReporter.markPhase(this, "main-activity-onCreate-enter")
        super.onCreate(savedInstanceState)
        CrashReporter.markPhase(this, "main-activity-onCreate-done")
    }
}
