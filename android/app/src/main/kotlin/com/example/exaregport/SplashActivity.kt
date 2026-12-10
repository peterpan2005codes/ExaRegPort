package com.example.exaregport

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.ImageView

class SplashActivity : Activity() {

    private val splashDuration = 1850L

    private val handler = Handler(Looper.getMainLooper())

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        window.statusBarColor = android.graphics.Color.rgb(16, 26, 48)
        window.navigationBarColor = android.graphics.Color.rgb(16, 26, 48)

        setContentView(R.layout.activity_splash)

        val logo = findViewById<ImageView>(R.id.splashLogo)

        // Logo fade and zoom animation
        logo.alpha = 0f
        logo.scaleX = 0.7f
        logo.scaleY = 0.7f

        logo.animate()
            .alpha(1f)
            .scaleX(1f)
            .scaleY(1f)
            .setDuration(1000)
            .setInterpolator(DecelerateInterpolator())
            .start()

        // Navigate to Flutter after 3 seconds
        handler.postDelayed({

            startActivity(
                Intent(this, MainActivity::class.java)
            )

            finish()

        }, splashDuration)
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }
}