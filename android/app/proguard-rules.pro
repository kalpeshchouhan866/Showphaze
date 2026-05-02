################################
# FLUTTER CORE
################################
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Keep Flutter Plugin Registrant
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Entry points for plugins
-keepclassmembers class * {
    @io.flutter.embedding.engine.plugins.FlutterPlugin *;
    @io.flutter.embedding.engine.plugins.activity.ActivityAware *;
    @io.flutter.embedding.engine.plugins.lifecycle.ProcessLifecycleOwner *;
    @io.flutter.embedding.engine.plugins.service.ServiceAware *;
}

################################
# FIREBASE
################################
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Crashlytics: keep exception line numbers
-keepattributes SourceFile, LineNumberTable
-keep public class * extends java.lang.Exception

################################
# NEW RELIC
################################
-keep class com.newrelic.** { *; }
-dontwarn com.newrelic.**
-keepattributes Exceptions, InnerClasses, Signature, Deprecated, SourceFile, LineNumberTable, *Annotation*, EnclosingMethod

################################
# GSON (if used)
################################
-keep class com.google.code.gson.** { *; }
-dontwarn com.google.code.gson.**

################################
# MULTIDEX
################################
-keep class androidx.multidex.** { *; }
-dontwarn androidx.multidex.**

################################
# KEEP ANNOTATED CLASSES
################################
-keep @androidx.annotation.Keep class * { *; }
-keep @com.google.firebase.components.ComponentRegistrar class * { *; }

################################
# KEEP MAIN ACTIVITY / APPLICATION CLASS
################################
# Replace with your actual classes!
-keep class your.package.name.MainActivity { *; }
-keep class your.package.name.YourApplicationClass { *; }

################################
# MISC COMMON ISSUES
################################
# Prevent stripping R classes (if reflection is used)
-keepclassmembers class **.R$* {
    public static <fields>;
}

# Prevent stripping any classes referenced via reflection
-keepclassmembers class * {
    public <init>(...);
}

################################
# APACHE TIKA (optional dependency)
################################
-dontwarn javax.xml.stream.**
-dontwarn org.apache.tika.**

################################
# OKHTTP (ucrop dependency)
################################
-dontwarn okhttp3.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
