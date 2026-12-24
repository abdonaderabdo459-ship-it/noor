import 'package:flutter/material.dart';
import 'package:noor/core/network/api_client.dart';
import 'package:noor/core/notifications/notification_service.dart';
import 'package:noor/core/notifications/notifications_binder.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/features/adhkar/data/datasources/adhkar_local_data_source.dart';
import 'package:noor/features/adhkar/data/repositories/adhkar_repository_impl.dart';
import 'package:noor/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:noor/features/adhkar/presentation/controllers/adhkar_controller.dart';
import 'package:noor/features/adhkar/presentation/controllers/tasbeeh_controller.dart';
import 'package:noor/features/hadith/data/datasources/hadith_remote_data_source.dart';
import 'package:noor/features/hadith/data/repositories/hadith_repository_impl.dart';
import 'package:noor/features/hadith/domain/repositories/hadith_repository.dart';
import 'package:noor/features/hadith/presentation/controllers/hadith_controller.dart';
import 'package:noor/features/prayer_times/data/datasources/prayer_times_remote_data_source.dart';
import 'package:noor/features/prayer_times/data/repositories/prayer_times_repository_impl.dart';
import 'package:noor/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/quran/data/datasources/quran_local_data_source.dart';
import 'package:noor/features/quran/data/datasources/quran_remote_data_source.dart';
import 'package:noor/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:noor/features/quran/data/services/quran_storage_service.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';
import 'package:noor/features/quran/presentation/controllers/just_audio_playback_controller.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:noor/features/recitation/presentation/controllers/recitation_controller.dart';
import 'package:noor/features/seerah/data/datasources/seerah_local_data_source.dart';
import 'package:noor/features/seerah/data/repositories/seerah_repository_impl.dart';
import 'package:noor/features/seerah/domain/repositories/seerah_repository.dart';
import 'package:noor/features/seerah/presentation/controllers/seerah_controller.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';

/// تجميع التبعيات: الطبقات تُبنى هنا مرة واحدة وتُمرّر عبر `provider`.
class AppProviders extends StatelessWidget {
  const AppProviders({
    required this.localStore,
    required this.child,
    super.key,
  });

  final LocalStore localStore;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocalStore>.value(value: localStore),
        Provider<ApiClient>(
          create: (_) => ApiClient(),
          dispose: (_, ApiClient client) => client.dispose(),
        ),
        Provider<QuranStorageService>(create: (_) => QuranStorageService()),

        // مواقيت الصلاة.
        Provider<PrayerTimesRepository>(
          create: (BuildContext context) => PrayerTimesRepositoryImpl(
            remoteDataSource: PrayerTimesRemoteDataSource(
              context.read<ApiClient>(),
            ),
          ),
        ),
        ChangeNotifierProvider<SettingsController>(
          create: (BuildContext context) =>
              SettingsController(context.read<LocalStore>()),
        ),
        ChangeNotifierProvider<PrayerTimesController>(
          create: (BuildContext context) => PrayerTimesController(
            repository: context.read<PrayerTimesRepository>(),
            settings: context.read<SettingsController>(),
          ),
        ),

        Provider<NotificationService>(create: (_) => NotificationService()),
        Provider<NotificationsBinder>(
          create: (BuildContext context) => NotificationsBinder(
            service: context.read<NotificationService>(),
            settings: context.read<SettingsController>(),
            prayerTimes: context.read<PrayerTimesController>(),
          ),
        ),

        // المصحف.
        Provider<QuranRepository>(
          create: (BuildContext context) => QuranRepositoryImpl(
            localDataSource: const QuranLocalDataSource(),
            remoteDataSource: QuranRemoteDataSource(context.read<ApiClient>()),
            storageService: context.read<QuranStorageService>(),
          ),
        ),
        ChangeNotifierProvider<QuranController>(
          create: (BuildContext context) => QuranController(
            repository: context.read<QuranRepository>(),
            localStore: context.read<LocalStore>(),
          ),
        ),
        ChangeNotifierProvider<PlaybackController>(
          create: (_) => JustAudioPlaybackController(),
        ),

        // مكتبة الأحاديث.
        Provider<HadithRepository>(
          create: (BuildContext context) =>
              HadithRepositoryImpl(HadithRemoteDataSource(context.read<ApiClient>())),
        ),
        ChangeNotifierProvider<HadithController>(
          create: (BuildContext context) =>
              HadithController(context.read<HadithRepository>()),
        ),

        // السيرة والقصص.
        Provider<SeerahRepository>(
          create: (_) => const SeerahRepositoryImpl(SeerahLocalDataSource()),
        ),
        ChangeNotifierProvider<SeerahController>(
          create: (BuildContext context) =>
              SeerahController(context.read<SeerahRepository>()),
        ),

        // تسجيل التلاوة.
        ChangeNotifierProvider<RecitationController>(
          create: (_) => RecitationController(),
        ),

        // الأذكار والسبحة.
        Provider<AdhkarRepository>(
          create: (_) =>
              const AdhkarRepositoryImpl(AdhkarLocalDataSource()),
        ),
        ChangeNotifierProvider<AdhkarController>(
          create: (BuildContext context) =>
              AdhkarController(context.read<AdhkarRepository>()),
        ),
        ChangeNotifierProvider<TasbeehController>(
          create: (BuildContext context) =>
              TasbeehController(context.read<LocalStore>()),
        ),
      ],
      child: child,
    );
  }
}
