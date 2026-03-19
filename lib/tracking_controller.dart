import 'package:example/background_service.dart';
import 'package:example/logger.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'permission_service.dart';

class TrackingController extends GetxController {
  final isTracking = false.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTrackingState();
  }

  Future<void> _loadTrackingState() async {
    try {
      AppLogger.log("Loading tracking state from preferences");
      final prefs = await SharedPreferences.getInstance();
      isTracking.value = prefs.getBool('is_tracking') ?? false;
      AppLogger.log("Tracking state loaded: ${isTracking.value}");
    } catch (e) {
      AppLogger.error("Failed to load tracking state: $e");
    }
  }

  Future<void> _saveTrackingState(bool tracking) async {
    try {
      AppLogger.log("Saving tracking state: $tracking");
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_tracking', tracking);
      AppLogger.log("Tracking state saved successfully");
    } catch (e) {
      AppLogger.error("Failed to save tracking state: $e");
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    Get.snackbar(
      isError ? 'Error' : 'Success',
      message,
      backgroundColor: isError ? Colors.red[400] : Colors.green[400],
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: Icon(
        isError ? Icons.error_outline : Icons.check_circle_outline,
        color: Colors.white,
      ),
    );
  }

  Future<void> startTracking() async {
    try {
      AppLogger.log(
        "Start Tracking Clicked - beginning tracking startup sequence",
      );

      isLoading.value = true;
      errorMessage.value = '';

      await PermissionService.requestLocation();
      AppLogger.log("Permissions granted, proceeding with service start");

      await _saveTrackingState(true);
      AppLogger.log("State saved, starting background service");

      service.startService();
      isTracking.value = true;

      _showMessage('Location tracking started successfully');
    } catch (e) {
      AppLogger.error("Start Tracking Error: $e");
      errorMessage.value = e.toString();
      _showMessage('Failed to start tracking: ${e.toString()}', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> stopTracking() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _saveTrackingState(false);
      AppLogger.log("State saved, stopping background service");

      service.invoke("stopService");
      isTracking.value = false;

      _showMessage('Location tracking stopped');
    } catch (e) {
      AppLogger.error("Stop Tracking Error: $e");
      errorMessage.value = e.toString();
      _showMessage('Failed to stop tracking: ${e.toString()}', isError: true);
    } finally {
      isLoading.value = false;
    }
  }
}
