import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';

/// زر سريع لانتقال بين أقسام التطبيق.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color tint = color ?? palette.accent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: palette.panel,
                border: Border.all(color: palette.hairline),
              ),
              child: Icon(icon, size: 21, color: tint),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
