import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noor/features/qibla/data/compass_source.dart';
import 'package:noor/features/qibla/data/qibla_math.dart';

/// يدير اتجاه القبلة والمسافة إليها، ويقرأ البوصلة إن وُجدت.
class QiblaController extends ChangeNotifier {
  QiblaController({
    required double latitude,
    required double longitude,
    CompassSource? compass,
    double declination = 0,
  })  : _compass = compass,
        _declination = declination {
    _bearing = qiblaBearing(lat: latitude, lng: longitude);
    _distanceKm = qiblaDistanceKm(lat: latitude, lng: longitude);
    _subscription = _compass?.readings.listen(_onReading);
    // إن لم تصل قراءة خلال مهلة قصيرة، نعلن أن البوصلة غير متاحة بدل قرص ساكن.
    _sensorTimeout = Timer(const Duration(seconds: 3), () {
      if (!_receivedReading) {
        _waitingForSensor = false;
        notifyListeners();
      }
    });
  }

  final CompassSource? _compass;
  final double _declination;
  StreamSubscription<CompassReading>? _subscription;
  Timer? _sensorTimeout;
  bool _waitingForSensor = true;

  late final double _bearing;
  late final double _distanceKm;
  double? _heading;
  double _accuracy = 180;
  bool _receivedReading = false;

  /// اتجاه القبلة من الشمال.
  double get bearing => _bearing;

  /// المسافة إلى مكة بالكيلومترات.
  double get distanceKm => _distanceKm;

  /// اتجاه الجهاز، أو null إن لم تصل قراءة بعد.
  double? get heading => _heading;

  /// هل وصلت قراءة من الحساس؟ إن لا، تُعرض زاوية ثابتة بلا إبرة.
  bool get hasCompass => _receivedReading;

  /// ما زلنا في مهلة انتظار أول قراءة.
  bool get isWaitingForSensor => _waitingForSensor;

  /// القراءة غير ثابتة: تحتاج معايرة.
  bool get needsCalibration => _receivedReading && _accuracy > 25;

  /// الزاوية التي تُدار بها الكعبة على القرص.
  double? get dialRotationDegrees =>
      _heading == null ? null : angleDelta(_bearing, _heading!);

  void _onReading(CompassReading reading) {
    // الميل المغناطيسي: الاتجاه الحقيقي = المغناطيسي + الميل.
    _heading = (reading.heading + _declination + 360) % 360;
    _waitingForSensor = false;
    _accuracy = reading.accuracyDegrees;
    _receivedReading = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _sensorTimeout?.cancel();
    _subscription?.cancel();
    _compass?.dispose();
    super.dispose();
  }
}
