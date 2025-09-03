import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';

class MyDayPage extends StatelessWidget {
  const MyDayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.myDay ?? 'Mi Día'),
      ),
      body: Center(
        child: Text('Bienvenido a Priv To Do'),
      ),
    );
  }
}
