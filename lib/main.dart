import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'background_service.dart';
import 'home_page.dart';
import 'logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.log("App starting - initializing background service");

  try {
    await initBackgroundService();
    AppLogger.log("Background service initialized successfully");
  } catch (e) {
    AppLogger.error("Failed to initialize background service: $e");
  }

  AppLogger.log("Starting MyApp");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(debugShowCheckedModeBanner: false, home: HomePage());
  }
}
