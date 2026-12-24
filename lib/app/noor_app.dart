import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:noor/app/app_providers.dart';
import 'package:noor/app/navigation/home_shell.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_theme.dart';
import 'package:noor/core/constants/app_constants.dart';
import 'package:noor/core/notifications/notification_service.dart';
import 'package:noor/core/notifications/notifications_binder.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/presentation/pages/prayer_moment_page.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';

/// جذر التطبيق: لغة عربية، اتجاه من اليمين لليسار، ومظهر يتبع الإعدادات.
class NoorApp extends StatelessWidget {
  const NoorApp({required this.localStore, super.key});

  final LocalStore localStore;

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      localStore: localStore,
      child: Consumer<SettingsController>(
        builder: (BuildContext context, SettingsController settings, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.of(AppPalette.light(accent: settings.accent)),
            darkTheme: AppTheme.of(
              AppPalette.dark(accent: settings.accent, amoled: settings.amoled),
            ),
            themeMode: switch (settings.appearance) {
              AppAppearance.system => ThemeMode.system,
              AppAppearance.light => ThemeMode.light,
              AppAppearance.dark => ThemeMode.dark,
            },
            locale: const Locale('ar'),
            supportedLocales: const <Locale>[Locale('ar')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (BuildContext context, Widget? child) {
              // ربط الألوان المختصرة باللوحة الفعّالة بعد اختيار الثيم.
              AppColors.bind(AppPalette.of(context));
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const _StartNotifications(child: HomeShell()),
          );
        },
      ),
    );
  }
}

/// يشغّل جدولة الإشعارات مرة واحدة بعد أول إطار.
class _StartNotifications extends StatefulWidget {
  const _StartNotifications({required this.child});

  final Widget child;

  @override
  State<_StartNotifications> createState() => _StartNotificationsState();
}

class _StartNotificationsState extends State<_StartNotifications> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<NotificationsBinder>().start();
      context.read<NotificationService>().onPayload = _openPayload;
    });
  }

  /// يفتح شاشة لحظة الصلاة عند الضغط على إشعار الأذان.
  void _openPayload(String payload) {
    if (!mounted) {
      return;
    }
    if (!payload.startsWith('prayer:')) {
      return;
    }
    final String name = payload.substring('prayer:'.length);
    final Prayer prayer = Prayer.values.firstWhere(
      (Prayer item) => item.name == name,
      orElse: () => Prayer.fajr,
    );
    final DateTime now = DateTime.now();
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => PrayerMomentPage(
          prayer: prayer,
          time: DateTime(now.year, now.month, now.day, now.hour, now.minute),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
