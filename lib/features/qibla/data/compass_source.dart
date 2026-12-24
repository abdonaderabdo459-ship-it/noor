import 'dart:async';
import 'dart:math' as math;

import 'package:noor/features/qibla/data/qibla_math.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// قراءة بوصلة واحدة.
class CompassReading {
  const CompassReading({required this.heading, required this.accuracyDegrees});

  /// الزاوية من الشمال المغناطيسي.
  final double heading;

  /// تقدير تقريبي لخطأ القراءة بالدرجات، من تشتت آخر القراءات.
  final double accuracyDegrees;
}

/// مصدر اتجاه الجهاز؛ قابل للاستبدال في الاختبارات.
abstract interface class CompassSource {
  Stream<CompassReading> get readings;

  void dispose();
}

/// بوصلة من حساسات الهاتف (مغناطيسية + تسارع).
class SensorCompassSource implements CompassSource {
  SensorCompassSource() {
    _accelerometer = accelerometerEventStream().listen((AccelerometerEvent event) {
      _ax = event.x;
      _ay = event.y;
      _az = event.z;
    });
    _magnetometer = magnetometerEventStream().listen((MagnetometerEvent event) {
      final double? heading = headingFromSensors(
        ax: _ax,
        ay: _ay,
        az: _az,
        mx: event.x,
        my: event.y,
        mz: event.z,
      );
      if (heading == null) {
        return;
      }
      _recent.add(heading);
      if (_recent.length > 12) {
        _recent.removeAt(0);
      }
      final double spread = _spread(_recent);
      _controller.add(
        CompassReading(heading: _smooth(_recent), accuracyDegrees: spread),
      );
    });
  }

  final StreamController<CompassReading> _controller =
      StreamController<CompassReading>.broadcast();
  final List<double> _recent = <double>[];
  StreamSubscription<AccelerometerEvent>? _accelerometer;
  StreamSubscription<MagnetometerEvent>? _magnetometer;
  double _ax = 0;
  double _ay = 0;
  double _az = 9.8;

  @override
  Stream<CompassReading> get readings => _controller.stream;

  /// متوسط دائري لآخر القراءات.
  double _smooth(List<double> values) {
    double x = 0;
    double y = 0;
    for (final double value in values) {
      x += math.cos(value * math.pi / 180);
      y += math.sin(value * math.pi / 180);
    }
    final double angle = math.atan2(y, x) * 180 / math.pi;
    return (angle + 360) % 360;
  }

  /// أقصى فرق بين القراءات الأخيرة: مقياس لثبات الإبرة.
  double _spread(List<double> values) {
    double maxDelta = 0;
    for (final double a in values) {
      for (final double b in values) {
        final double delta = angleDelta(a, b).abs();
        if (delta > maxDelta) {
          maxDelta = delta;
        }
      }
    }
    return maxDelta;
  }

  @override
  void dispose() {
    _accelerometer?.cancel();
    _magnetometer?.cancel();
    _controller.close();
  }
}
