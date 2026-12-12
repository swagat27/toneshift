# ToneShift ProGuard / R8 rules. Keep only Android entry points referenced by the
# manifest/system while letting R8 shrink and obfuscate internal app helpers.
-keep public class com.toneshift.toneshift.MainActivity { *; }
-keep public class com.toneshift.toneshift.ProcessTextActivity { *; }
-keep public class com.toneshift.toneshift.ToneShiftAccessibilityService { *; }
-keepattributes *Annotation*, Signature, Exceptions
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn com.google.android.play.core.**
