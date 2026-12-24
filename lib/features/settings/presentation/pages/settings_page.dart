import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/notifications/muezzin.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/soft_chip.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';
import 'package:noor/core/location/location_service.dart';
import 'package:noor/core/notifications/notification_service.dart';
import 'package:noor/core/notifications/notifications_binder.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/prayer_times/presentation/widgets/city_picker_sheet.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:noor/features/settings/presentation/widgets/settings_controls.dart';
import 'package:noor/features/settings/presentation/widgets/settings_section.dart';
import 'package:provider/provider.dart';

/// الإعدادات: المظهر، لوحة الألوان، وحساب المواقيت.
/// كل اختيار يُحفظ محليًا ويُطبَّق على التطبيق كله.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final SettingsController settings = context.watch<SettingsController>();
    final PrayerTimesController prayerTimes =
        context.read<PrayerTimesController>();

    return Scaffold(
      backgroundColor: palette.ground,
      appBar: AppBar(
        title: Text(
          'الإعدادات',
          style: AppTextStyles.heading.copyWith(color: palette.textPrimary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          SettingsSection(
            title: 'المظهر',
            rows: <Widget>[
              SettingsField(
                label: 'وضع العرض',
                child: SegmentedPicker(
                  labels: const <String>['نظام', 'فاتح', 'داكن'],
                  selectedIndex: settings.appearance.index,
                  onChanged: (int index) {
                    settings.setAppearance(AppAppearance.values[index]);
                  },
                ),
              ),
              SettingsSwitchRow(
                label: 'أسود نقي للشاشات (AMOLED)',
                value: settings.amoled,
                onChanged: (bool value) {
                  settings.setAmoled(enabled: value);
                },
              ),
              SettingsField(
                label: 'لوحة الألوان',
                child: AccentSwatches(
                  selected: settings.accent,
                  onSelected: settings.setAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SettingsSection(
            title: 'حساب المواقيت',
            rows: <Widget>[
              SettingsNavRow(
                label: 'المدينة',
                value: settings.location.label,
                onTap: () => _openCityPicker(context),
              ),
              SettingsSwitchRow(
                label: 'استخدم موقعي الحالي',
                value: settings.useLocation,
                onChanged: (bool value) => _toggleLocation(context, value),
              ),
              SettingsNavRow(
                label: 'طريقة الحساب',
                value: settings.method.label,
                onTap: () => _openMethodPicker(context),
              ),
              SettingsField(
                label: 'التاريخ الهجري',
                child: SegmentedPicker(
                  labels: const <String>['− ١ يوم', 'كما هي', '+ ١ يوم'],
                  selectedIndex: settings.hijriOffset + 1,
                  onChanged: (int index) async {
                    await settings.setHijriOffset(index - 1);
                  },
                ),
              ),
              SettingsField(
                label: 'مذهب العصر',
                child: SegmentedPicker(
                  labels: const <String>['الجمهور', 'الحنفي'],
                  selectedIndex: settings.asrHanafi ? 1 : 0,
                  onChanged: (int index) async {
                    await settings.setAsrHanafi(enabled: index == 1);
                    await prayerTimes.reloadForNewSettings();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SettingsSection(
            title: 'الأذان والتنبيهات',
            rows: <Widget>[
              SettingsNavRow(
                label: 'المؤذن',
                value: settings.muezzin.label,
                onTap: () => _openMuezzinPicker(context),
              ),
              // إسناد الصوت: مطلوب لترخيص CC BY، ومفيد للمستخدم في الحالتين.
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'الصوت: ${settings.muezzin.label} · '
                    '${settings.muezzin.license} · ويكيميديا كومنز',
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ),
              SettingsSwitchRow(
                label: 'الأذان عند كل صلاة',
                value: settings.adhanEnabled,
                onChanged: (bool value) =>
                    settings.setAdhanEnabled(enabled: value),
              ),
              if (!settings.exactAlarmsAllowed)
                SettingsNavRow(
                  label: 'دقة الإشعارات',
                  value: 'قد تتأخر دقائق · اضغط للسماح',
                  onTap: () => _requestExactAlarms(context),
                ),
              SettingsSwitchRow(
                label: 'الصلاة على النبي',
                value: settings.salawatEnabled,
                onChanged: (bool value) =>
                    settings.setSalawatEnabled(enabled: value),
              ),
              if (settings.salawatEnabled)
                SettingsNavRow(
                  label: 'كل',
                  value:
                      '${ArabicFormatters.number(settings.salawatMinutes)} دقيقة',
                  onTap: () => _openSalawatInterval(context),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openMuezzinPicker(BuildContext context) async {
    final SettingsController settings = context.read<SettingsController>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => _OptionSheet<Muezzin>(
        title: 'المؤذن',
        values: Muezzin.values,
        selected: settings.muezzin,
        labelOf: (Muezzin item) => item.label,
        subtitleOf: (Muezzin item) => '${item.license} · ${item.source}',
        footer: 'الأصوات الأربعة من ويكيميديا كومنز وملفاتها مرفقة داخل التطبيق، فتعمل بلا إنترنت. الترخيص والمصدر مكتوبان تحت كل صوت كما يشترطه الترخيص.',
        onSelected: (Muezzin item) async {
          Navigator.of(sheetContext).pop();
          await settings.setMuezzin(item);
        },
      ),
    );
  }

  Future<void> _openSalawatInterval(BuildContext context) async {
    final SettingsController settings = context.read<SettingsController>();
    const List<int> minutes = <int>[15, 30, 60];
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => _OptionSheet<int>(
        title: 'كل',
        values: minutes,
        selected: settings.salawatMinutes,
        labelOf: (int item) => '${ArabicFormatters.number(item)} دقيقة',
        onSelected: (int item) async {
          Navigator.of(sheetContext).pop();
          await settings.setSalawatMinutes(item);
        },
      ),
    );
  }

  Future<void> _openCityPicker(BuildContext context) async {
    final SettingsController settings = context.read<SettingsController>();
    final PrayerTimesController prayerTimes =
        context.read<PrayerTimesController>();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => CityPickerSheet(
        selectedLocation: settings.location,
        selectedMethod: settings.method,
        onLocationSelected: (PrayerLocation location) async {
          Navigator.of(sheetContext).pop();
          await settings.setLocation(location);
          await prayerTimes.reloadForNewSettings();
        },
        onMethodSelected: (CalculationMethod method) async {
          Navigator.of(sheetContext).pop();
          await settings.setMethod(method);
          await prayerTimes.reloadForNewSettings();
        },
      ),
    );
  }

  /// يطلب من أندرويد السماح بالإشعارات الدقيقة ثم يعيد الجدولة.
  Future<void> _requestExactAlarms(BuildContext context) async {
    final NotificationService service = context.read<NotificationService>();
    final NotificationsBinder binder = context.read<NotificationsBinder>();
    await service.requestExactAlarmsPermission();
    await binder.sync();
  }

  /// يشغّل الموقع بعد إذن المستخدم؛ وإن رُفض يبقى الاختيار اليدوي كما هو.
  Future<void> _toggleLocation(BuildContext context, bool enabled) async {
    final SettingsController settings = context.read<SettingsController>();
    final PrayerTimesController prayerTimes =
        context.read<PrayerTimesController>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    if (!enabled) {
      await settings.setUseLocation(enabled: false);
      await prayerTimes.reloadForNewSettings();
      return;
    }

    final LocationResult result = await const LocationService().current();
    final PrayerCoordinates? coordinates = result.coordinates;
    if (coordinates == null) {
      await settings.setUseLocation(enabled: false);
      messenger.showSnackBar(
        SnackBar(content: Text(result.message ?? 'تعذّر قراءة الموقع.')),
      );
      return;
    }
    await settings.setCoordinates(coordinates);
    await settings.setUseLocation(enabled: true);
    await prayerTimes.reloadForNewSettings();
  }

  Future<void> _openMethodPicker(BuildContext context) async {
    final SettingsController settings = context.read<SettingsController>();
    final PrayerTimesController prayerTimes =
        context.read<PrayerTimesController>();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => _MethodSheet(
        selected: settings.method,
        onSelected: (CalculationMethod method) async {
          Navigator.of(sheetContext).pop();
          await settings.setMethod(method);
          await prayerTimes.reloadForNewSettings();
        },
      ),
    );
  }
}

/// ورقة اختيار طريقة الحساب وحدها.
class _MethodSheet extends StatelessWidget {
  const _MethodSheet({required this.selected, required this.onSelected});

  final CalculationMethod selected;
  final ValueChanged<CalculationMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 36,
                    height: 3,
                    decoration: BoxDecoration(
                      color: palette.hairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'طريقة الحساب',
                  style: AppTextStyles.body.copyWith(
                    color: palette.textPrimary,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final CalculationMethod method in kCalculationMethods)
                          SoftChip(
                            label: method.label,
                            selected: method.id == selected.id,
                            onTap: () => onSelected(method),
                          ),
                      ],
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

/// ورقة اختيار عامة: قائمة قيم بعلامة صح على المختار.
class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.subtitleOf,
    this.footer,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  /// سطر ثانٍ صغير تحت كل خيار (نسبة الصوت وترخيصه مثلًا).
  final String Function(T)? subtitleOf;

  /// سطر توضيحي أسفل الورقة.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        border: Border.all(color: palette.hairline),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  title,
                  style: AppTextStyles.heading.copyWith(
                    color: palette.textPrimary,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            for (final T value in values)
              InkWell(
                onTap: () => onSelected(value),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          labelOf(value),
                          style: AppTextStyles.body.copyWith(
                            color: value == selected
                                ? palette.accent
                                : palette.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (value == selected)
                        Icon(Icons.check, size: 18, color: palette.accent),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
