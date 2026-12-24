import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/features/adhkar/domain/entities/dhikr.dart';

/// بطاقة باب أذكار مع عدد الأذكار داخله.
class AdhkarCategoryCard extends StatelessWidget {
  const AdhkarCategoryCard({required this.category, this.onTap, super.key});

  final AdhkarCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      radius: 8,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Icon(
            Icons.auto_stories_outlined,
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  category.title,
                  style: AppTextStyles.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${ArabicFormatters.number(category.count)} ذكر',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_left_rounded,
            color: AppColors.textMuted,
            size: 22,
          ),
        ],
      ),
    );
  }
}
