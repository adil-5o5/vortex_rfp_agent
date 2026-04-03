import 'package:flutter/material.dart';
import 'app.dart';
import 'core/storage/local_storage_service.dart';
import 'core/network/api_client.dart';

// Global singletons
late final ApiClient apiClient;
late final LocalStorageService localStorage;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local storage
  localStorage = LocalStorageService();
  await localStorage.init();

  // Initialize API client
  // Using machine IP for device/emulator compatibility
  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.22.255.19:8000',
  );
  apiClient = ApiClient(baseUrl: baseUrl);

  runApp(const VortexApp());
}
