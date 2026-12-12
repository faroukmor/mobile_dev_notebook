import 'package:flutter/material.dart';
import 'package:smartnote/core/my_app.dart';
import 'package:smartnote/database/db_init.dart';
import 'package:smartnote/services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDb();
  await SettingsService.load();
  runApp(const MyApp());
}
