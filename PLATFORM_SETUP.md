# Platform Yapılandırma Notları

## Android — `android/app/src/main/AndroidManifest.xml`

`<manifest>` etiketinin içine, `<application>` bloğunun **dışına** şunları ekle:

```xml
<!-- Bildirim izni (Android 13+) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

<!-- Zamanlanmış bildirimler için -->
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
```

`<application>` bloğu içine ekle:

```xml
<!-- Cihaz yeniden başladığında bildirimleri geri yükle -->
<receiver android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
          android:exported="true">
  <intent-filter>
    <action android:name="android.intent.action.BOOT_COMPLETED"/>
    <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
    <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
  </intent-filter>
</receiver>

<receiver android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
          android:exported="false"/>
```

---

## iOS — `ios/Runner/Info.plist`

```xml
<key>UIBackgroundModes</key>
<array>
  <string>fetch</string>
  <string>remote-notification</string>
</array>
```

---

## `android/app/build.gradle`

Minimum SDK versiyonu en az **21** olmalı:

```gradle
android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```
