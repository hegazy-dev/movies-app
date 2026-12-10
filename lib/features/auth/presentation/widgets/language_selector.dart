import 'package:flutter/material.dart';
import 'package:movies/core/theme/app_colors.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'English is the available language',
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary, width: 2),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: const Text(
                '🇺🇸',
                style: TextStyle(fontSize: 18, height: 1),
              ),
            ),
            const SizedBox(width: 6),
            const Opacity(
              opacity: 0.55,
              child: Text('🇪🇬', style: TextStyle(fontSize: 18, height: 1)),
            ),
            const SizedBox(width: 2),
          ],
        ),
      ),
    );
  }
}
