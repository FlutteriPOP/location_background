import 'package:example/logger.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<void> requestLocation() async {
    AppLogger.log("=== REQUESTING LOCATION PERMISSIONS ===");

    try {
      AppLogger.log("Requesting location permission...");
      final locationStatus = await Permission.location.request();
      AppLogger.log("Location permission status: ${locationStatus.name}");

      AppLogger.log("Requesting location always permission...");
      final locationAlwaysStatus = await Permission.locationAlways.request();
      AppLogger.log(
        "Location always permission status: ${locationAlwaysStatus.name}",
      );

      if (locationStatus.isGranted && locationAlwaysStatus.isGranted) {
        AppLogger.log("✅ All location permissions granted successfully");
        AppLogger.log("=== PERMISSIONS COMPLETE ===");
      } else {
        AppLogger.error("❌ Location permissions denied or partially granted");
        AppLogger.error("Location permission: ${locationStatus.name}");
        AppLogger.error(
          "Location always permission: ${locationAlwaysStatus.name}",
        );
        AppLogger.error("=== PERMISSIONS FAILED ===");
        throw Exception("Location permissions are required for tracking");
      }
    } catch (e) {
      AppLogger.error("❌ Permission request failed: $e");
      AppLogger.error("=== PERMISSIONS ERROR ===");
      rethrow;
    }
  }
}
