import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/numeric_text.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';

/// كتلة الصلاة القادمة: بلا بطاقة ولا تدرّج، يفصلها خط شعري عن ما بعدها.
class HomeHeroBlock extends StatelessWidget {
  const HomeHeroBlock({
    required this.entry,
    required this.remaining,
    required this.progress,
    required this.hijriLabel,
    super.key,
  });

  final PrayerEntry entry;
  final Duration remaining;
  final double progress;
  final String hijriLabel;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              'الصلاة القادمة',
              style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
            ),
            const Spacer(),
            if (hijriLabel.isNotEmpty)
              Text(
                hijriLabel,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Icon(entry.prayer.icon, size: 22, color: palette.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                entry.prayer.arabicLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heroTitle.copyWith(
                  color: palette.textPrimary,
                  fontSize: 40,
                ),
              ),
            ),
            const SizedBox(width: 10),
            NumericText(
              ArabicFormatters.clock(entry.time),
              suffix: ArabicFormatters.period(entry.time),
              style: AppTextStyles.heading.copyWith(
                color: palette.accent,
                fontSize: 28,
              ),
              suffixStyle: AppTextStyles.caption.copyWith(
                color: palette.accent,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Text(
              'متبقي ',
              style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
            ),
            NumericText(
              ArabicFormatters.countdown(remaining),
              style: AppTextStyles.caption.copyWith(
                color: palette.textPrimary,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // شريط تقدّم مسطّح: خط رقيق بلون التمييز وحده.
        ClipRRect(
          borderRadius: BorderRadius.circular(1),
          child: Stack(
            children: <Widget>[
              Container(height: 2, color: palette.hairline),
              if (progress > 0.001)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: progress.clamp(0.04, 1),
                    child: Container(height: 2, color: palette.accent),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
