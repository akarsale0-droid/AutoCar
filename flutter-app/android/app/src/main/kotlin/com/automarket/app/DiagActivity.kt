package com.automarket.app

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.text.method.ScrollingMovementMethod
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Temporary diagnostic screen (user-approved 2026-12-28).
 *
 * This is the LAUNCHER activity in the diagnostic build. It shows the
 * crash report captured by [CrashReporter] (if any) on-screen so the user
 * can screenshot it. It never uploads anything.
 *
 * Flow: read+clear previous report -> install fresh handlers -> show
 * report (or "no crash recorded") -> buttons:
 *   - "فتح التطبيق" launches MainActivity (Flutter).
 *   - "مسح التقرير" clears the shown text.
 */
class DiagActivity : Activity() {

    private lateinit var reportView: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        CrashReporter.install(this)
        CrashReporter.markPhase(this, "diag-activity-created")

        val previousReport = CrashReporter.consumeReport(this)
        CrashReporter.markPhase(this, "diag-report-consumed")

        val deviceInfo = buildString {
            append("=== Store Car diagnostic build ===\n")
            append("previous crash report (from last run):\n")
            append(if (previousReport.isBlank()) "(none recorded)\n" else previousReport)
            append("\n=== device ===\n")
            append("model=${Build.MODEL} brand=${Build.BRAND}\n")
            append("android=${Build.VERSION.RELEASE} sdk=${Build.VERSION.SDK_INT}\n")
            append("abi=${Build.SUPPORTED_ABIS.joinToString(",")}\n")
            append("appVersion=${packageVersion()}\n")
            append("\nScreenshot this whole screen and send it to support.\n")
            append("Then tap 'فتح التطبيق' to try the app.\n")
        }

        reportView = TextView(this).apply {
            text = deviceInfo
            textSize = 13f
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.parseColor("#B00020"))
            setPadding(32, 32, 32, 32)
            movementMethod = ScrollingMovementMethod()
        }

        val openButton = Button(this).apply {
            text = "فتح التطبيق (تجربة Flutter)"
            setOnClickListener {
                CrashReporter.markPhase(this@DiagActivity, "user-tapped-open-app")
                val intent = Intent(this@DiagActivity, MainActivity::class.java)
                startActivity(intent)
            }
        }

        val clearButton = Button(this).apply {
            text = "مسح التقرير المعروض"
            setOnClickListener {
                reportView.text = "تم المسح. أعد فتح التطبيق لالتقاط تقرير جديد عند الحاجة."
            }
        }

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
            addView(
                ScrollView(this@DiagActivity).apply {
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f
                    )
                    addView(reportView)
                }
            )
            addView(openButton)
            addView(clearButton)
        }
        setContentView(layout)
    }

    private fun packageVersion(): String {
        return try {
            val info = packageManager.getPackageInfo(packageName, 0)
            "${info.versionName} (${info.longVersionCode})"
        } catch (t: Throwable) {
            "unknown (${t.message})"
        }
    }
}
