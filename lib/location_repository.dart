import 'package:example/logger.dart';
import 'package:geolocator/geolocator.dart';

class LocationRepository {
  Future<void> sendLocation(Position position) async {
    try {
      AppLogger.log("=== SENDING LOCATION ===");
      AppLogger.log("Latitude: ${position.latitude}");
      AppLogger.log("Longitude: ${position.longitude}");
      AppLogger.log("Accuracy: ${position.accuracy} meters");
      // Simulate API call
      AppLogger.log("Starting API call to send location data...");
      await Future.delayed(const Duration(seconds: 1));

      AppLogger.log("✅ API Success - Location data sent successfully");
      AppLogger.log("=== LOCATION SENT ===");
    } catch (e) {
      AppLogger.error("❌ API Error - Failed to send location: $e");
      AppLogger.error(
        "Position data that failed to send: ${position.latitude}, ${position.longitude}",
      );
    }
  }
}
