import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/features/adhkar/presentation/controllers/tasbeeh_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('عدّاد اليوم يُصفّر عند تغيّر التاريخ والتطبيق مفتوح', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();

    DateTime now = DateTime(2026, 12, 15, 23, 58);
    final TasbeehController controller = TasbeehController(store, clock: () => now);

    controller.increment();
    controller.increment();
    expect(controller.dailyCount, 2);

    // بعد منتصف الليل: أول ضغطة تبدأ عدًّا جديدًا.
    now = DateTime(2026, 12, 16, 0, 2);
    controller.increment();
    expect(controller.dailyCount, 1);
  });
}
