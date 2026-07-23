# Keep rules for release builds with R8/ProGuard shrinking enabled.

# flutter_local_notifications persists scheduled notifications via Gson, so its
# model classes and Gson's generic type machinery must survive shrinking.
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes InnerClasses,EnclosingMethod
-dontwarn com.google.gson.**

# Flutter deferred components / Play Core (safe no-op if unused).
-dontwarn com.google.android.play.core.**
