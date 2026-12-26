# Auto Market — release R8/ProGuard keep rules
# Flutter core is mostly AOT Dart code; these rules protect reflection-based
# plugins (Firebase, Supabase/PostgREST serialization, Gson/Jackson) from R8.

# Flutter embedding
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase / Play services (messaging, analytics-ready)
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Supabase / ktor / kotlinx serialization
-keep class io.supabase.** { *; }
-keep class io.ktor.** { *; }
-keepclassmembers class kotlinx.serialization.json.** { *; }
-dontwarn io.supabase.**
-dontwarn io.ktor.**
-dontwarn kotlinx.serialization.**

# Gson (used transitively by several plugins)
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

# Keep native methods (JNI bridges in plugins)
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep enum values (commonly accessed via reflection)
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Flutter deferred components reference Play Core classes that are only
# present when deferred components are used; they are absent in this app.
# (R8 missing-class errors otherwise abort the release build.)
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.gms.tasks.**

# --- Native plugin entry classes (CRITICAL) ---
# GeneratedPluginRegistrant instantiates plugins by their ORIGINAL class
# names (e.g. xyz.luan.audioplayers.AudioplayersPlugin). Without these
# keeps, R8 renames them (xyz.luan... -> b1.e) and registration fails at
# launch with "Error registering plugin ...", breaking audio, database,
# connectivity, deep links and prefs on device while widget tests pass.
# Keep every plugin package used by this app, name AND members.
-keep class xyz.luan.** { *; }
-keep class com.tekartik.** { *; }
-keep class com.llfbandit.** { *; }
-keep class dev.fluttercommunity.plus.** { *; }
-keep class com.github.dart_lang.** { *; }
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-dontwarn xyz.luan.**
-dontwarn com.tekartik.**
-dontwarn com.llfbandit.**
-dontwarn dev.fluttercommunity.plus.**
