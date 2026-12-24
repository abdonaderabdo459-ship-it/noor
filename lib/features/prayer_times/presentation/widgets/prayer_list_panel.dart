import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/numeric_text.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';

/// قائمة صلوات اليوم مع تمييز الصلاة القادمة.
class PrayerListPanel extends StatelessWidget {
  const PrayerListPanel({
    required this.entries,
    required this.nextPrayer,
    required this.now,
    super.key,
  });

  final List<PrayerEntry> entries;
  final Prayer? nextPrayer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < entries.length; index++)
            _PrayerRow(
              entry: entries[index],
              isNext: entries[index].prayer == nextPrayer,
              isPast: entries[index].time.isBefore(now),
              showDivider: index != entries.length - 1,
            ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.entry,
    required this.isNext,
    required this.isPast,
    required this.showDivider,
  });

  final PrayerEntry entry;
  final bool isNext;
  final bool isPast;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final Color accentColor =
        isNext ? AppColors.primary : AppColors.textSecondary;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isNext
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.prayer.icon, size: 17, color: accentColor),
              ),
              const SizedBox(width: 12),
              Text(
                entry.prayer.arabicLabel,
                style: AppTextStyles.titleMedium.copyWith(
                  color: isNext ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (isNext) ...<Widget>[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    'القادمة',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              NumericText(
                ArabicFormatters.clock(entry.time),
                suffix: ArabicFormatters.period(entry.time),
                style: AppTextStyles.body.copyWith(
                  color: isPast && !isNext
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                suffixStyle: AppTextStyles.caption.copyWith(
                  color: isPast && !isNext
                      ? AppColors.textMuted
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(indent: 58, endIndent: 16, height: 1),
      ],
    );
  }
}
