import 'dart:ui';

import 'package:example/location_repository.dart';
import 'package:example/logger.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FlutterBackgroundService service = FlutterBackgroundService();

Future<void> initBackgroundService() async {
  AppLogger.log("Initializing background service configuration");

  try {
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true,
        foregroundServiceNotificationId: 101,
        initialNotificationTitle: "Location Tracker",
        initialNotificationContent: "Service is ready",
      ),
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
    AppLogger.log("Background service configured successfully");

    // Check if tracking was active before app was killed
    final prefs = await SharedPreferences.getInstance();
    final wasTracking = prefs.getBool('is_tracking') ?? false;

    AppLogger.log("Previous tracking state: $wasTracking");

    if (wasTracking) {
      AppLogger.log("Auto-starting service - tracking was active");
      service.startService();
    } else {
      AppLogger.log(
        "Service configured but not started - tracking was inactive",
      );
    }
  } catch (e) {
    AppLogger.error("Failed to configure background service: $e");
    rethrow;
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  AppLogger.log("Background service onStart called");
  DartPluginRegistrant.ensureInitialized();

  if (service is AndroidServiceInstance) {
    AppLogger.log("Setting up Android foreground notification");
    service.setForegroundNotificationInfo(
      title: "Location Tracker",
      content: "Initializing service...",
    );
  }

  AppLogger.log("Background service started successfully");

  final prefs = await SharedPreferences.getInstance();
  final repo = LocationRepository();

  service.on('stopService').listen((event) {
    AppLogger.log("Stop service command received in background");
    service.stopSelf();
  });

  AppLogger.log("Starting location tracking loop");

  // Location tracking loop
  while (true) {
    try {
      final isTracking = prefs.getBool('is_tracking') ?? false;
      AppLogger.log("Checking tracking state: $isTracking");

      if (!isTracking) {
        AppLogger.log("Tracking is paused, waiting 5 seconds");
        await Future.delayed(const Duration(seconds: 5));
        continue;
      }

      AppLogger.log("Getting current location...");
      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10),
        ),
      );

      AppLogger.log(
        "Location retrieved: ${position.latitude}, ${position.longitude}",
      );
      await repo.sendLocation(position);

      // Update notification
      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: "Tracking Active",
          content:
              "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}",
        );
        AppLogger.log("Android notification updated with new location");
      }
    } catch (e) {
      AppLogger.error("Location tracking error: $e");
    }

    AppLogger.log("Location tracking cycle completed, waiting 30 seconds");
    await Future.delayed(const Duration(seconds: 30));
  }
}
