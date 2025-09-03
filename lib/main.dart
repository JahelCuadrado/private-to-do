import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/error/global_error_handler.dart';
import 'injection.dart';

void main() {
  setupDependencies();
  setupGlobalErrorHandler();
  runApp(const ProviderScope(child: PrivToDoApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: PrivToDoApp(),
    );
  }
}
