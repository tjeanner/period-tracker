import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/errors/app_exception.dart';
import 'core/security/encryption_service.dart';

const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');

AppLifecycleListener? _lifecycleListener;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final key = await EncryptionService.init();
    final db = AppDatabase.open(key);
    _lifecycleListener?.dispose();
    _lifecycleListener = AppLifecycleListener(
      onExitRequested: () async {
        try {
          await db.close();
        } catch (_) {}
        return AppExitResponse.exit;
      },
    );
    runApp(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const PeriodTrackerApp(),
      ),
    );
  } on DatabaseException {
    try {
      await AppDatabase.deleteFile();
    } catch (_) {}
    try {
      await EncryptionService.deleteKey();
    } catch (_) {}
    runApp(const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Storage error — please restart the app.')),
      ),
    ));
  } catch (_) {
    runApp(const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Unexpected error — please restart the app.')),
      ),
    ));
  }
}

