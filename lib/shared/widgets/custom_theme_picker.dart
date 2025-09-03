import 'package:flutter/material.dart';

class CustomThemePicker extends StatelessWidget {
  final ValueChanged<Color> onThemeSelected;
  final List<Color> availableColors;

  const CustomThemePicker({
    super.key,
    required this.onThemeSelected,
    required this.availableColors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: availableColors.map((color) {
        return GestureDetector(
          onTap: () => onThemeSelected(color),
          child: Container(
            margin: const EdgeInsets.all(8),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(width: 2, color: Colors.grey),
            ),
          ),
        );
      }).toList(),
    );
  }
}
