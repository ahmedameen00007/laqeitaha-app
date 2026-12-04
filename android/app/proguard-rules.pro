# Flutter embedding and app entrypoints
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.laqeitaha.campus.** { *; }
-dontwarn com.google.android.play.core.**

# Keep JNI native methods and classes invoked from native code
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}

# flutter_secure_storage & Google Tink
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.crypto.tink.**

-dontwarn javax.annotation.**
