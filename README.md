# water_app
A local-first hydration reminder app for Android and iOS.

## Local data and privacy

Water stores hydration events, schedule settings, reminder state, and streak data
only on the device. It does not require an account or send hydration data to a
server. It does not use analytics, advertising, location, or HealthKit/Google Fit data.
Notification permissions are used to deliver scheduled reminders and snooze or
completion actions.

On Android, reminders request a full-screen wake-up alert. The first reminder
uses sound; after snoozing, subsequent reminders use sound and vibration. Allow
notifications, alarms, and full-screen reminders in system settings. Android
may limit full-screen alerts based on permission, device state, and system or
store policies. iOS does not guarantee a full-screen lock-screen takeover.

## Validation

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

iOS device testing requires macOS/Xcode, signing, and notification entitlements.
