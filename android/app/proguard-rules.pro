# Flutter 相关规则
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# 16KB 页面大小优化
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*
-optimizationpasses 5
-allowaccessmodification
-dontpreverify

# 保持原生方法
-keepclasseswithmembernames class * {
    native <methods>;
}

# 避免混淆泛型
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod

# Flutter InAppWebView 相关规则
-keep class com.pichillilorenzo.flutter_inappwebview.** { *; }
-keep class io.flutter.plugins.webviewflutter.** { *; }
-dontwarn com.pichillilorenzo.flutter_inappwebview.**

# WebView 相关
-keepclassmembers class * extends android.webkit.WebViewClient {
    public void *(android.webkit.WebView, java.lang.String, android.graphics.Bitmap);
    public boolean *(android.webkit.WebView, java.lang.String);
}
-keepclassmembers class * extends android.webkit.WebViewClient {
    public void *(android.webkit.WebView, java.lang.String);
}

# JavaScript 接口
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# 保持所有 JavaScript 接口
-keepattributes JavascriptInterface
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# 保持 WebView 的 JavaScript 接口
-keep public class android.webkit.JavascriptInterface

# 避免混淆 WebView 相关的类
-keep class android.webkit.** { *; }

# 额外的 InAppWebView 规则
-keep class com.pichillilorenzo.** { *; }
-keep interface com.pichillilorenzo.** { *; }
-dontwarn com.pichillilorenzo.**

# 保持所有公共类和方法
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Application
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver
-keep public class * extends android.content.ContentProvider