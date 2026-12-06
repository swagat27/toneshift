# ToneShift ProGuard / R8 rules. Keep everything the AccessibilityService,
# PROCESS_TEXT activity and Flutter engine reach by reflection.
-keep class com.toneshift.toneshift.** { *; }
-keep class io.flutter.** { *; }
-keep class androidx.security.crypto.** { *; }
-keepattributes *Annotation*, Signature, Exceptions
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn com.google.android.play.core.**
