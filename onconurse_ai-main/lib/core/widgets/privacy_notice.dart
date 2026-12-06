import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PrivacyNotice extends StatelessWidget {
  const PrivacyNotice({super.key, this.onDark = false});

  /// true כשההודעה מוצגת על רקע כהה (מסך הנעילה).
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = onDark ? Colors.white.withValues(alpha: 0.9) : scheme.onSurface;
    final iconColor = onDark ? Colors.white70 : const Color(0xFFB45309);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.10)
            : AppColors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.18)
              : AppColors.amber.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.shield_outlined, size: 20, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'אין להזין או לצלם פרטים מזהים של מטופלים. מידע קליני דורש אימות מול הנחיות מקומיות והצוות המטפל.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: textColor, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
