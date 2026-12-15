# ==============================================================================
# Flutter Core & Engine
# ==============================================================================
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# ==============================================================================
# Generic Serialization / Models
# ==============================================================================
-keepclassmembers enum * { *; }
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ==============================================================================
# WorkManager (R8 full mode stripped WorkDatabase_Impl and crashed
# securityplusprep on open, 2026-12-15; keep it everywhere in the fleet)
# ==============================================================================
-keep class androidx.work.** { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-dontwarn androidx.work.**

# RevenueCat / Google Play Billing / AdMob keep their own consumer rules;
# these guard the reflection entry points R8 full mode can still strip.
-keep class com.revenuecat.** { *; }
-keep class com.android.billingclient.** { *; }
-dontwarn com.revenuecat.**
-dontwarn com.android.billingclient.**
