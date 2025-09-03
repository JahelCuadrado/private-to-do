import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/app_localizations.dart';
import 'features/task_lists/presentation/home_lists_page.dart';
import 'features/personalization/presentation/theme_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class PrivToDoApp extends ConsumerWidget {
  const PrivToDoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeColor = ref.watch(themeColorProvider);
    return MaterialApp(
      title: 'Priv To Do',
      theme: AppTheme.light.copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: themeColor),
      ),
      darkTheme: AppTheme.dark.copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: themeColor, brightness: Brightness.dark),
      ),
      themeMode: ThemeMode.system,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es'), Locale('en')],
      home: const HomeListsPage(),
    );
  }
}
