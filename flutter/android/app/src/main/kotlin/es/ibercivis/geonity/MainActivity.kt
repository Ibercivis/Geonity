package es.ibercivis.geonity

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Build
import android.os.Bundle
import android.window.SplashScreenView
import android.animation.ValueAnimator
import androidx.core.view.WindowCompat

class MainActivity : FlutterActivity() {
    private var nativeSplashReady = Build.VERSION.SDK_INT < Build.VERSION_CODES.S
    private var waitingForSplash: MethodChannel.Result? = null
    private var nativeSplash: SplashScreenView? = null
    private var releaseRequested = false

    private fun releaseSplash(animate: Boolean) {
        releaseRequested = true
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val view = nativeSplash ?: return
            nativeSplash = null
            if (animate && ValueAnimator.areAnimatorsEnabled()) {
                view.animate().alpha(0f).setDuration(240).withEndAction { view.remove() }.start()
            } else {
                view.remove()
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "geonity/startup")
            .setMethodCallHandler { call, result ->
                if (call.method == "releaseNativeSplash") {
                    releaseSplash(call.argument<Boolean>("animate") == true)
                    result.success(null)
                } else if (call.method != "waitForNativeSplash") {
                    result.notImplemented()
                } else if (nativeSplashReady) {
                    result.success(mapOf("nativeOwnsSplash" to (nativeSplash != null)))
                } else {
                    waitingForSplash?.success(null)
                    waitingForSplash = result
                }
            }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Native and Flutter use the same edge-to-edge, centered logo frame.
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android animates the original blue paths while the engine boots.
            // Keep that SAME animation until Flutter has painted its destination.
            splashScreen.setOnExitAnimationListener { view ->
                nativeSplash = view
                nativeSplashReady = true
                waitingForSplash?.success(mapOf("nativeOwnsSplash" to !releaseRequested))
                waitingForSplash = null
                if (releaseRequested) releaseSplash(false)
            }
        }
    }
}
