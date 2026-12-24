import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:noor/core/storage/local_store.dart';
import 'support/fakes.dart';

/// السورة المنزّلة تُقرأ من الملف المحلي، ولا يُلمس رابط الشبكة.
void main() {
  testWidgets('السورة المنزّلة تُشغّل من الملف المحلي', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();
    final QuranRepository repository = FakeQuranRepository();
    final QuranController controller = QuranController(
      repository: repository,
      localStore: store,
    );
    final FakePlaybackController playback = FakePlaybackController();

    await controller.load();
    final Surah fatiha = controller.surahs.first;
    final String? localPath = await controller.localPathFor(fatiha);

    expect(localPath, isNotNull, reason: 'السورة المنزّلة لها مسار محلي');

    // نفس ما تفعله الصفحة: تمرّر المسار المحلي للمشغّل.
    await playback.play(
      surah: fatiha,
      reciter: controller.selectedReciter!,
      localPath: localPath,
    );

    expect(playback.lastLocalPath, localPath);
    expect(playback.lastStreamUrl, isNull, reason: 'لا يُستخدم رابط الشبكة إطلاقًا');
  });

  testWidgets('غير المنزّلة تُشغّل من الشبكة', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();
    final QuranController controller = QuranController(
      repository: FakeQuranRepository(),
      localStore: store,
    );
    final FakePlaybackController playback = FakePlaybackController();

    await controller.load();
    final Surah second = controller.surahs[1];
    final String? localPath = await controller.localPathFor(second);

    expect(localPath, isNull);

    await playback.play(
      surah: second,
      reciter: controller.selectedReciter!,
      localPath: localPath,
    );

    expect(playback.lastLocalPath, isNull);
    expect(playback.lastStreamUrl, isNotNull);
  });
}
