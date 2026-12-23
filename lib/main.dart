import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'data/local/database_helper.dart';
import 'data/repositories/ipc_hindi_preview_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.initialize();
  await IpcHindiPreviewRepository.ensureLoaded();
  runApp(
    const ProviderScope(
      child: ChittorTechLegalApp(),
    ),
  );
}
