# Fix R8 stripping ML Kit & Firebase ComponentRegistrar constructors in release builds.
# Without these rules, BarcodeRegistrar.<init>() is removed by R8, causing
# NullPointerException: Attempt to invoke virtual method 'zzh zzg.zza(BarcodeScannerOptions)'
# on a null object reference when opening the QR code scanner.
-keep class * implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
    public java.util.List getComponents();
}

# mobile_scanner 6.0.11 ships `-keep class com.google.mlkit.* { *; }` (single wildcard),
# which misses subpackages such as com.google.mlkit.vision.barcode.internal.*.
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.libraries.barhopper.** { *; }
