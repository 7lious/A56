package com.julio.nothinglauncher

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.*

class MainActivity : Activity() {
    private lateinit var timeText: TextView
    private val handler = Handler(Looper.getMainLooper())
    private val timeRunnable = object : Runnable {
        override fun run() {
            val sdf = SimpleDateFormat("HH:mm", Locale.getDefault())
            timeText.text = sdf.format(Date())
            handler.postDelayed(this, 10000)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Layar Utama Hitam Pekat (AMOLED)
        val rootLayout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.BLACK)
            setPadding(64, 120, 64, 48)
        }

        // Bagian Jam + Titik Merah khas Nothing
        val headerLayout = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(0, 0, 0, 80)
        }

        timeText = TextView(this).apply {
            setTextColor(Color.WHITE)
            textSize = 48f
            typeface = Typeface.MONOSPACE
            letterSpacing = 0.1f
        }

        val redDot = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(28, 28).apply {
                leftMargin = 24
            }
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#D71921"))
            }
        }

        headerLayout.addView(timeText)
        headerLayout.addView(redDot)
        rootLayout.addView(headerLayout)

        // Daftar Aplikasi
        val scrollView = ScrollView(this)
        val appListLayout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
        }

        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }

        val apps = pm.queryIntentActivities(intent, 0)
            .map { Pair(it.loadLabel(pm).toString(), it.activityInfo.packageName) }
            .filter { it.second != packageName }
            .sortedBy { it.first.lowercase() }

        for ((appName, pkgName) in apps) {
            val appView = TextView(this).apply {
                text = appName.uppercase()
                setTextColor(Color.parseColor("#E0E0E0"))
                textSize = 18f
                typeface = Typeface.MONOSPACE
                letterSpacing = 0.08f
                setPadding(0, 28, 0, 28)
                setOnClickListener {
                    val launchIntent = pm.getLaunchIntentForPackage(pkgName)
                    if (launchIntent != null) {
                        startActivity(launchIntent)
                    }
                }
            }
            appListLayout.addView(appView)
        }

        scrollView.addView(appListLayout)
        rootLayout.addView(scrollView, ViewGroup.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
        ))

        setContentView(rootLayout)
        handler.post(timeRunnable)
    }

    override fun onDestroy() {
        super.onDestroy()
        handler.removeCallbacks(timeRunnable)
    }
}
