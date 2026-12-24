import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/numeric_text.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';

/// صلوات اليوم: صفوف مفتوحة تفصل بينها خطوط شعرية، بلا بطاقات.
class HomePrayerList extends StatelessWidget {
  const HomePrayerList({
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
    final AppPalette palette = AppPalette.of(context);

    return Column(
      children: <Widget>[
        for (int index = 0; index < entries.length; index++)
          _Row(
            entry: entries[index],
            isNext: entries[index].prayer == nextPrayer,
            isPast: entries[index].time.isBefore(now),
            showDivider: index != entries.length - 1,
            palette: palette,
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.entry,
    required this.isNext,
    required this.isPast,
    required this.showDivider,
    required this.palette,
  });

  final PrayerEntry entry;
  final bool isNext;
  final bool isPast;
  final bool showDivider;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final Color nameColor = isNext
        ? palette.accent
        : (isPast ? palette.textSecondary : palette.textPrimary);
    final Color iconColor = isNext ? palette.accent : palette.textSecondary;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: <Widget>[
              Icon(entry.prayer.icon, size: 19, color: iconColor),
              const SizedBox(width: 12),
              Text(
                entry.prayer.arabicLabel,
                style: AppTextStyles.body.copyWith(
                  color: nameColor,
                  fontSize: 15.5,
                  fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              if (isNext) ...<Widget>[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.hairline),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'القادمة',
                    style: AppTextStyles.caption.copyWith(
                      color: palette.accent,
                      fontSize: 10,
                      height: 1.2,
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
                      ? palette.textSecondary
                      : palette.textPrimary,
                  fontSize: 15,
                ),
                suffixStyle: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Container(height: 1, color: palette.hairline),
      ],
    );
  }
}
