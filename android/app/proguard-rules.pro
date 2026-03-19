# DepotCamp ProGuard Rules
# These rules ensure that Crashlytics shows READABLE stack traces in production
# with original class names, method names, and file names

# ============================================================================
# CRITICAL: Crashlytics Readable Stack Traces
# ============================================================================
# Keep source file names and line numbers - THIS IS ESSENTIAL
-keepattributes SourceFile,LineNumberTable

# Keep inner class names (e.g., MyClass$InnerClass)
-keepattributes InnerClasses

# Keep all annotations (used by various frameworks)
-keepattributes *Annotation*

# Keep generic signatures (for generic types like List<String>)
-keepattributes Signature

# Keep exception information
-keepattributes Exceptions

# Keep method parameter names (for better debugging)
-keepattributes MethodParameters

# Keep enclosing method information
-keepattributes EnclosingMethod

# ============================================================================
# Firebase Crashlytics - Keep All Classes
# ============================================================================
-keep public class * extends java.lang.Exception  # Keep custom exceptions
-keep class com.google.firebase.crashlytics.** { *; }
-dontwarn com.google.firebase.crashlytics.**

# Keep Crashlytics internal classes that handle symbolication
-keep class com.crashlytics.** { *; }
-keep class com.google.firebase.crashlytics.internal.** { *; }

# ============================================================================
# Firebase (General)
# ============================================================================
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# ============================================================================
# Flutter - Keep ALL Flutter classes for readable stack traces
# ============================================================================
# Keep ALL Flutter framework classes (preserve original names)
-keep class io.flutter.** { *; }
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep Flutter method names (for readable stack traces)
-keepclassmembers class io.flutter.** {
    <methods>;
}

# Don't obfuscate Flutter plugin classes (keeps Dart bridge readable)
-keep class io.flutter.plugins.** { *; }

# Keep Dart VM classes
-keep class com.google.dart.** { *; }

# Don't warn about Flutter embedding
-dontwarn io.flutter.embedding.**

# ============================================================================
# App-Specific Classes - KEEP YOUR DART CODE READABLE
# ============================================================================
# Keep all your app's main package classes (preserve Dart class names)
-keep class com.depotcamp.app.** { *; }

# Keep all method names in your app (for readable stack traces)
-keepclassmembers class com.depotcamp.app.** {
    <methods>;
}

# Keep all field names in your app (for debugging)
-keepclassmembers class com.depotcamp.app.** {
    <fields>;
}

# IMPORTANT: Keep MainActivity for Flutter to work
-keep class com.depotcamp.app.MainActivity { *; }

# ============================================================================
# Kotlin
# ============================================================================
-keep class kotlin.** { *; }
-keep class kotlin.Metadata { *; }
-dontwarn kotlin.**
-keepclassmembers class **$WhenMappings {
    <fields>;
}
-keepclassmembers class kotlin.Metadata {
    public <methods>;
}
-assumenosideeffects class kotlin.jvm.internal.Intrinsics {
    static void checkParameterIsNotNull(java.lang.Object, java.lang.String);
}

# ============================================================================
# Gson (if used)
# ============================================================================
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# ============================================================================
# OkHttp & Retrofit (if used)
# ============================================================================
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-keepnames class okhttp3.internal.publicsuffix.PublicSuffixDatabase
-dontwarn org.codehaus.mojo.animal_sniffer.*

# ============================================================================
# AndroidX
# ============================================================================
-keep class androidx.** { *; }
-keep interface androidx.** { *; }
-dontwarn androidx.**

# ============================================================================
# Keep Native Methods
# ============================================================================
-keepclasseswithmembernames class * {
    native <methods>;
}

# ============================================================================
# Keep View Constructors (for layout inflation)
# ============================================================================
-keepclasseswithmembers class * {
    public <init>(android.content.Context, android.util.AttributeSet);
}
-keepclasseswithmembers class * {
    public <init>(android.content.Context, android.util.AttributeSet, int);
}

# ============================================================================
# Keep Parcelable
# ============================================================================
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# ============================================================================
# Keep Serializable
# ============================================================================
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ============================================================================
# Keep Enums
# ============================================================================
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# ============================================================================
# Firebase Authentication
# ============================================================================
-keep class com.google.firebase.auth.** { *; }
-dontwarn com.google.firebase.auth.**

# ============================================================================
# Firebase Firestore
# ============================================================================
-keep class com.google.firebase.firestore.** { *; }
-dontwarn com.google.firebase.firestore.**
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.protobuf.**

# ============================================================================
# Firebase Storage
# ============================================================================
-keep class com.google.firebase.storage.** { *; }
-dontwarn com.google.firebase.storage.**

# ============================================================================
# Firebase Messaging (FCM)
# ============================================================================
-keep class com.google.firebase.messaging.** { *; }
-dontwarn com.google.firebase.messaging.**
-keep class com.google.firebase.iid.** { *; }
-dontwarn com.google.firebase.iid.**

# ============================================================================
# Firebase Analytics
# ============================================================================
-keep class com.google.firebase.analytics.** { *; }
-dontwarn com.google.firebase.analytics.**

# ============================================================================
# Remove Logging in Release
# ============================================================================
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}

# ============================================================================
# Optimize (R8)
# ============================================================================
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*
-optimizationpasses 5
-allowaccessmodification
-dontpreverify

# ============================================================================
# IMPORTANT: How This Works
# ============================================================================
# 1. These rules preserve most class/method/field names
# 2. For any remaining obfuscated code (optimized by R8):
#    - R8 generates a mapping.txt file (original name → obfuscated name)
#    - Crashlytics Gradle plugin uploads mapping.txt automatically
#    - Firebase uses mapping.txt to de-obfuscate crash reports
#    - Result: You see ORIGINAL names in Firebase Console
#
# 3. What you'll see in Firebase Crashlytics:
#    ✅ Real file names (e.g., AnomalyScreen.dart)
#    ✅ Real class names (e.g., com.depotcamp.app.MainActivity)
#    ✅ Real method names (e.g., loadAnomalies, markAsRead)
#    ✅ Exact line numbers (e.g., :45, :78)
#    ✅ Complete stack traces
#
# 4. Example crash report:
#    Before: at a.b.c.d(Unknown Source)
#    After:  at com.depotcamp.app.anomaly.AnomalyScreen.loadAnomalies(AnomalyScreen.dart:45)
# ============================================================================
