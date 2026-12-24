import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';

/// بطاقة القارئ الحالي مع زر التغيير.
class ReciterCard extends StatelessWidget {
  const ReciterCard({required this.reciter, this.onChange, super.key});

  final Reciter? reciter;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final String name = reciter?.name ?? 'جارٍ تحميل القرّاء';
    final String rewaya = reciter?.rewaya ?? '';

    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      radius: 10,
      onTap: onChange,
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.primary,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.mic_none_outlined,
              color: AppColors.background,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: AppTextStyles.titleMedium),
                const SizedBox(height: 3),
                Text(
                  rewaya.isEmpty ? 'اختر القارئ' : rewaya,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'تغيير',
              style: AppTextStyles.label.copyWith(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
