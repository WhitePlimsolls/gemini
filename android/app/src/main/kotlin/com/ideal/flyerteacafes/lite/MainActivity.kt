package com.flyert.flyert.lite
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowInsetsController
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity(){

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
//        setupSystemUI()
    }

    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        io.flutter.plugin.common.MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "flavor_channel")
            .setMethodCallHandler { call, result ->
                if (call.method == "getFlavor") {
                    result.success(BuildConfig.FLAVOR)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun onResume() {
        super.onResume()
        
        // 设置启动屏状态栏
//        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
//            window.decorView.systemUiVisibility =
//                View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
//                View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
//            window.statusBarColor = android.graphics.Color.TRANSPARENT
//        }

        // 设置沉浸式状态栏
//        setupSystemUI()

//        WindowCompat.setDecorFitsSystemWindows(window, false)
//        window.statusBarColor = android.graphics.Color.TRANSPARENT
//        window.navigationBarColor = android.graphics.Color.TRANSPARENT

    }

    private fun setupSystemUI() {
        // 设置窗口为边到边显示
        WindowCompat.setDecorFitsSystemWindows(window, false)

        // 设置状态栏和导航栏透明
        window.statusBarColor = android.graphics.Color.TRANSPARENT
        window.navigationBarColor = android.graphics.Color.TRANSPARENT

        // 获取 WindowInsetsController
        val controller = WindowCompat.getInsetsController(window, window.decorView)

        // 设置状态栏图标为浅色（白色）
        controller.isAppearanceLightStatusBars = false

        // 设置导航栏图标为浅色（白色）
        controller.isAppearanceLightNavigationBars = false

        // 如果需要隐藏系统栏（可选）
//         controller.hide(WindowInsetsCompat.Type.systemBars())

        // 设置系统栏行为（可选）
//        controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
    }
}
