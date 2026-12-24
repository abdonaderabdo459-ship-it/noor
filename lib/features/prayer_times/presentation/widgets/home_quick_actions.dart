import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';

/// اختصارات لا تصلها شريط التنقّل السفلي: تسجيل التلاوة والقبلة،
/// ومتابعة الاستماع حين تكون هناك سورة محمّلة.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    this.onOpenRecitation,
    this.onOpenQibla,
    this.onContinueListening,
    this.continueLabel,
    super.key,
  });

  final VoidCallback? onOpenRecitation;
  final VoidCallback? onOpenQibla;

  /// يُعرض فقط إن كان هناك سورة محمّلة في المشغّل.
  final VoidCallback? onContinueListening;
  final String? continueLabel;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    final List<(IconData, String, VoidCallback?)> items = <(IconData, String, VoidCallback?)>[
      if (onContinueListening != null)
        (Icons.play_circle_outline, continueLabel ?? 'متابعة الاستماع', onContinueListening),
      (Icons.mic_none_rounded, 'تسجيل التلاوة', onOpenRecitation),
      (Icons.explore_outlined, 'القبلة', onOpenQibla),
    ];

    return Row(
      children: <Widget>[
        for (final (IconData icon, String label, VoidCallback? onTap) in items)
          Expanded(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: <Widget>[
                    Icon(icon, size: 22, color: palette.textSecondary),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
