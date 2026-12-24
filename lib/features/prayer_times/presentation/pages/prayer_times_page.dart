import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/prayer_times/presentation/widgets/city_picker_sheet.dart';
import 'package:noor/features/qibla/presentation/pages/qibla_page.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:noor/features/prayer_times/presentation/widgets/home_hero_block.dart';
import 'package:noor/features/prayer_times/presentation/widgets/home_prayer_list.dart';
import 'package:noor/features/prayer_times/presentation/widgets/home_quick_actions.dart';
import 'package:noor/features/recitation/presentation/pages/recitation_page.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';

/// الشاشة الرئيسية: الصلاة القادمة، مواقيت اليوم، واختصارات الأقسام.
class PrayerTimesPage extends StatefulWidget {
  const PrayerTimesPage({this.onNavigate, super.key});

  final ValueChanged<int>? onNavigate;

  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final PrayerTimesController controller =
          context.read<PrayerTimesController>();
      if (controller.status == ViewStatus.initial) {
        controller.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final PlaybackController playback = context.watch<PlaybackController>();
    final QuranController quran = context.watch<QuranController>();
    final AppPalette palette = AppPalette.of(context);
    final PrayerTimesController controller =
        context.watch<PrayerTimesController>();

    return ColoredBox(
      color: palette.ground,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'مواقيت الصلاة',
                      style: AppTextStyles.heading.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.formattedDate,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const QiblaPage()),
                ),
                icon: Icon(Icons.explore_outlined, color: palette.accent),
                tooltip: 'القبلة',
              ),
              _CityButton(
                label: controller.location.label,
                palette: palette,
                onTap: () => _openCityPicker(context),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (controller.status == ViewStatus.error)
            MessagePanel(
              icon: Icons.cloud_off_rounded,
              title: 'مفيش اتصال بالإنترنت',
              message: controller.errorMessage,
              actionLabel: 'إعادة المحاولة',
              onAction: controller.load,
            )
          else if (controller.status != ViewStatus.ready ||
              controller.nextEntry == null)
            const MessagePanel(
              icon: Icons.hourglass_empty_rounded,
              title: 'بنحسب مواقيت النهاردة',
              busy: true,
            )
          else
            HomeHeroBlock(
              entry: controller.nextEntry!,
              remaining: controller.remaining,
              progress: controller.progressBetweenPrayers,
              hijriLabel: controller.hijriLabel,
            ),
          const SizedBox(height: 18),
          Text(
            'صلوات اليوم',
            style: AppTextStyles.sectionHeading.copyWith(
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          if (controller.today != null)
            HomePrayerList(
              entries: controller.today!.entries,
              nextPrayer: controller.nextEntry?.prayer,
              now: controller.now,
            ),
          if (controller.isDeviceComputed) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Icon(Icons.wifi_off_rounded, size: 14, color: palette.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'المواقيت محسوبة على الهاتف لعدم وجود اتصال بالإنترنت.',
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 22),
          Container(height: 1, color: palette.hairline),
          const SizedBox(height: 16),
          Text(
            'المتابعة',
            style: AppTextStyles.sectionHeading.copyWith(
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          HomeQuickActions(
            onOpenRecitation: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RecitationPage()),
            ),
            onOpenQibla: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const QiblaPage()),
            ),
            onContinueListening: _resumeSurah(playback, quran) == null
                ? null
                : () => widget.onNavigate?.call(1),
            continueLabel: _resumeSurah(playback, quran) == null
                ? null
                : 'متابعة ${_resumeSurah(playback, quran)!.name}',
          ),
        ],
      ),
    );
  }

  /// السورة التي يفتحها اختصار «متابعة الاستماع»: المحمّلة الآن، وإلا آخر سورة.
  Surah? _resumeSurah(PlaybackController playback, QuranController quran) =>
      playback.state.surah ?? quran.lastSurah;

  Future<void> _openCityPicker(BuildContext context) async {
    final PrayerTimesController controller =
        context.read<PrayerTimesController>();
    final SettingsController settings = context.read<SettingsController>();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => CityPickerSheet(
        selectedLocation: controller.location,
        selectedMethod: controller.method,
        onLocationSelected: (PrayerLocation location) async {
          Navigator.of(sheetContext).pop();
          await settings.setLocation(location);
          await controller.reloadForNewSettings();
        },
        onMethodSelected: (CalculationMethod method) async {
          Navigator.of(sheetContext).pop();
          await settings.setMethod(method);
          await controller.reloadForNewSettings();
        },
      ),
    );
  }
}

/// زر المدينة: حدّ شعري فقط، بلا تعبئة ولا ظل.
class _CityButton extends StatelessWidget {
  const _CityButton({
    required this.label,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(color: palette.hairline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.place_outlined, size: 15, color: palette.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
