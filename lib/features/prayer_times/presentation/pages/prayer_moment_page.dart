import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/core/widgets/numeric_text.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:provider/provider.dart';

/// شاشة لحظة الصلاة: تُفتح من إشعار الأذان، وهي الواجهة التي تحمل الشكل الحقيقي
/// بدل إشعار النظام العادي.
class PrayerMomentPage extends StatelessWidget {
  const PrayerMomentPage({
    required this.prayer,
    required this.time,
    super.key,
  });

  final Prayer prayer;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final PrayerTimesController prayerTimes =
        context.read<PrayerTimesController>();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close, color: palette.textSecondary),
                    tooltip: 'إغلاق',
                  ),
                ),
                const Spacer(flex: 2),
                Text(
                  'حان وقت الصلاة',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  prayer.arabicLabel,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heroTitle.copyWith(
                    color: palette.accent,
                    fontSize: 56,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: NumericText(
                    ArabicFormatters.clock(time),
                    suffix: ArabicFormatters.period(time),
                    style: AppTextStyles.heading.copyWith(
                      color: palette.textPrimary,
                      fontSize: 30,
                    ),
                    suffixStyle: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  prayerTimes.hijriLabel,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                Container(height: 1, color: palette.hairline),
                const SizedBox(height: 20),
                Text(
                  'دعاء بعد الأذان',
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'اللهم ربَّ هذه الدعوةِ التامّة، والصلاةِ القائمة، '
                  'آتِ محمدًا الوسيلةَ والفضيلة، وابعثه مقامًا محمودًا '
                  'الذي وعدته.',
                  style: AppTextStyles.quran.copyWith(
                    color: palette.textPrimary,
                    fontSize: 20,
                    height: 1.9,
                  ),
                ),
                const SizedBox(height: 24),
                Container(height: 1, color: palette.hairline),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Text(
                      'الصلاة القادمة',
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      prayerTimes.nextEntry?.prayer.arabicLabel ?? '',
                      style: AppTextStyles.body.copyWith(
                        color: palette.textPrimary,
                        fontSize: 14.5,
                      ),
                    ),
                    const Spacer(),
                    NumericText(
                      ArabicFormatters.countdown(prayerTimes.remaining),
                      style: AppTextStyles.caption.copyWith(
                        color: palette.accent,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(flex: 2),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.accent,
                      foregroundColor: palette.onAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'تم',
                      style: TextStyle(
                        fontFamily: AppTextStyles.uiFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
