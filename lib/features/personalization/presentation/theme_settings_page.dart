import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:priv_to_do/shared/widgets/custom_theme_picker.dart';
import 'theme_provider.dart';

class ThemeSettingsPage extends ConsumerWidget {
  const ThemeSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedColor = ref.watch(themeColorProvider);
    final colors = [Colors.blue, Colors.red, Colors.green, Colors.purple, Colors.orange];
    return Scaffold(
      appBar: AppBar(title: const Text('Personalizar Tema')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Selecciona un color de tema:'),
          CustomThemePicker(
            availableColors: colors,
            onThemeSelected: (color) {
              ref.read(themeColorProvider.notifier).state = color;
            },
          ),
          const SizedBox(height: 24),
          Text('Color seleccionado:', style: const TextStyle(fontWeight: FontWeight.bold)),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: selectedColor,
              shape: BoxShape.circle,
              border: Border.all(width: 2, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
