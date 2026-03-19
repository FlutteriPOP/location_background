# Location Tracker App

A Flutter app that tracks location in the background, even when the app is killed.

## Features

- ✅ Background location tracking
- ✅ Persists tracking state across app restarts
- ✅ Works even when app is killed
- ✅ Foreground service with notification
- ✅ Detailed logging for debugging
- ✅ Permission handling

## Setup

1. Install dependencies:
```bash
flutter pub get
```

2. For Android, add these permissions to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

3. For iOS, add to `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access for tracking</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs background location access for tracking</string>
<key>UIBackgroundModes</key>
<array>
    <string>location</string>
    <string>background-fetch</string>
</array>
```

## How to Test

### 1. Basic Functionality Test
```bash
flutter run
```
- Click "Start" button
- Grant location permissions
- Verify notification appears
- Check console logs for location data

### 2. Background Persistence Test
1. Start tracking in the app
2. Put app in background (home button)
3. Verify tracking continues (check logs/notification)
4. Kill app from recent apps
5. Wait 30+ seconds
6. Reopen app
7. Verify tracking is still active

### 3. State Recovery Test
1. Start tracking
2. Force kill the app
3. Restart phone (optional)
4. Open app
5. Verify tracking state is restored

### 4. Location Accuracy Test
- Move around while tracking is active
- Verify location updates in logs
- Check notification updates with new coordinates

## Testing Commands

### Run in Debug Mode
```bash
flutter run --debug
```

### Run in Release Mode
```bash
flutter run --release
```

### Check Logs
```bash
# For Android
adb logcat | grep flutter

# For iOS Simulator
flutter logs
```

### Test Build
```bash
# Android APK
flutter build apk --debug
flutter build apk --release

# iOS
flutter build ios --debug
flutter build ios --release
```

## Expected Behavior

### When Tracking Starts:
- Location permissions requested
- Background service starts
- Foreground notification appears
- Location updates every 30 seconds
- State saved to preferences

### When App is Killed:
- Background service continues running
- Location tracking persists
- Notification remains active
- State preserved in preferences

### When App Reopens:
- Previous tracking state restored
- UI shows correct tracking status
- Service continues if tracking was active

## Debugging

### Console Logs
The app provides detailed logs including:
- App startup sequence
- Permission status
- Service initialization
- Location data (lat/lng, accuracy)
- API call status
- Error conditions

### Common Issues

**Location not updating:**
- Check permissions in settings
- Verify location is enabled on device
- Check console for permission errors

**Service stops after app kill:**
- Verify Android permissions
- Check battery optimization settings
- Review background service configuration

**Notifications not showing:**
- Check notification permissions
- Verify foreground service configuration

## Key Files

- `lib/main.dart` - App entry point
- `lib/background_service.dart` - Background service logic
- `lib/tracking_controller.dart` - UI state management
- `lib/permission_service.dart` - Permission handling
- `lib/location_repository.dart` - Location data processing
- `lib/logger.dart` - Logging utility

## Dependencies

- `flutter_background_service` - Background execution
- `geolocator` - Location services
- `permission_handler` - Permission management
- `shared_preferences` - State persistence
- `get` - State management
