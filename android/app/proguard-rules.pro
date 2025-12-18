# Ignore TFLite warnings
-dontwarn org.tensorflow.lite.**
-keep class org.tensorflow.lite.** { *; }

# Keep Flutter wrappers
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
# Fix for Missing class com.google.android.play.core...
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.**
-ignorewarnings