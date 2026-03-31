import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection.dart';
import 'core/security/app_lock_service.dart';
import 'core/utils/debug_transaction_seeder.dart';
import 'presentation/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait for security & UX consistency
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive for local non-sensitive data (token cache, preferences)
  await Hive.initFlutter();

  // Pre-open all Hive boxes eagerly so the first read is synchronous
  await Future.wait([
    Hive.openBox(AppConstants.settingsBox),
    Hive.openBox(AppConstants.transactionHistoryBox),
  ]);

  // Seed fake transactions in debug builds for UI testing
  await seedDebugTransactions();

  // Wire up all services, repositories, and blocs via get_it
  await configureDependencies();

  // Start the inactivity auto-lock service (reads persisted timeout from Hive)
  await getIt<AppLockService>().initialize();

  runApp(const MyCryptoVaultApp());
}
