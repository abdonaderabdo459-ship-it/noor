import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';
import 'package:noor/core/constants/prayer_geo.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/features/qibla/data/compass_source.dart';
import 'package:noor/features/qibla/presentation/controllers/qibla_controller.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';

/// شاشة القبلة: الزاوية من الشمال، والمسافة، وبوصلة الهاتف إن وُجدت.
class QiblaPage extends StatefulWidget {
  const QiblaPage({this.compass, super.key});

  /// مصدر البوصلة؛ يُستبدل في الاختبارات.
  final CompassSource? compass;

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  QiblaController? _controller;

  @override
  void initState() {
    super.initState();
    final SettingsController settings = context.read<SettingsController>();
    final PrayerLocation location = settings.location;
    final PrayerGeo? geo = kPrayerGeo[location.id];
    final PrayerCoordinates? device = settings.useLocation ? settings.coordinates : null;
    final double? latitude = device?.latitude ?? geo?.lat;
    final double? longitude = device?.longitude ?? geo?.lng;
    if (latitude != null && longitude != null) {
      _controller = QiblaController(
        latitude: latitude,
        longitude: longitude,
        compass: widget.compass ?? SensorCompassSource(),
        // الميل المغناطيسي من أقرب مدينة محفوظة.
        declination: geo?.declination ?? 0,
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final PrayerLocation location = context.watch<SettingsController>().location;
    final QiblaController? controller = _controller;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.arrow_forward, color: palette.textPrimary),
                    tooltip: 'رجوع',
                  ),
                ],
              ),
              Text(
                'القبلة',
                style: AppTextStyles.heading.copyWith(
                  color: palette.textPrimary,
                  fontSize: 26,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'من ${location.label}',
                style: AppTextStyles.caption.copyWith(
                  color: palette.accent,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 22),
              if (controller == null)
                Text(
                  'لا توجد إحداثيات محفوظة لهذه المدينة.',
                  style: AppTextStyles.body.copyWith(color: palette.textSecondary),
                )
              else
                AnimatedBuilder(
                  animation: controller,
                  builder: (BuildContext context, _) => Column(
                    children: <Widget>[
                      _CompassDial(controller: controller, palette: palette),
                      const SizedBox(height: 22),
                      _Readout(
                        bearing: controller.bearing,
                        distanceKm: controller.distanceKm,
                        palette: palette,
                      ),
                      const SizedBox(height: 18),
                      if (controller.needsCalibration) ...<Widget>[
                        _Note(
                          icon: Icons.explore_off_outlined,
                          text: 'الإبرة غير ثابتة. حرّك الهاتف على شكل ∞ بعيدًا عن المعادن، ثم أعد التوجيه.',
                          palette: palette,
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (controller.isWaitingForSensor)
                        _Note(
                          icon: Icons.hourglass_empty_rounded,
                          text: 'جارٍ قراءة بوصلة الهاتف…',
                          palette: palette,
                        )
                      else if (!controller.hasCompass)
                        _Note(
                          icon: Icons.straighten,
                          text: 'لا توجد بوصلة في هذا الهاتف. الزاوية أعلاه من الشمال الحقيقي، فاضبط الهاتف على اتجاهها ببوصلة عادية.',
                          palette: palette,
                        )
                      else
                        _Note(
                          icon: Icons.info_outline,
                          text: 'البوصلة المغناطيسية في الهاتف قد تخطئ بضع درجات، وتتأثر بالمعادن والمغناطيس القريب.',
                          palette: palette,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// قرص القبلة: الشمال أعلى، والكعبة على زاويتها من الجهاز.
class _CompassDial extends StatelessWidget {
  const _CompassDial({required this.controller, required this.palette});

  final QiblaController controller;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final double? rotation = controller.dialRotationDegrees;
    // بلا بوصلة: الكعبة تُرسم على زاويتها من الشمال مباشرة.
    final double angle = rotation ?? controller.bearing;

    return Center(
      child: SizedBox(
        width: 260,
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            CustomPaint(
              size: const Size(260, 260),
              painter: _DialPainter(
                palette: palette,
                rotateByHeading: rotation != null,
                heading: controller.heading ?? 0,
              ),
            ),
            // العلامة تُوضع على محيط القرص بزاويتها، وتبقى مستقيمة لا تدور.
            Builder(
              builder: (BuildContext context) {
                const double radius = 130 - 30;
                final double rad = angle * math.pi / 180;
                return Stack(
                  children: <Widget>[
                    Positioned(
                      left: 130 + math.sin(rad) * radius - 26,
                      top: 130 - math.cos(rad) * radius - 16,
                      child: SizedBox(
                        width: 52,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(Icons.mosque, size: 26, color: palette.accent),
                            const SizedBox(height: 2),
                            Text(
                              'القبلة',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption.copyWith(
                                color: palette.accent,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: palette.textPrimary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.palette,
    required this.rotateByHeading,
    required this.heading,
  });

  final AppPalette palette;
  final bool rotateByHeading;
  final double heading;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2;
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = palette.hairline;
    canvas.drawCircle(center, radius - 2, ring);

    final Paint tick = Paint()
      ..strokeWidth = 1.2
      ..color = palette.textSecondary.withValues(alpha: 0.5);
    for (int i = 0; i < 72; i++) {
      final double angle = i * 5 * math.pi / 180;
      final double inner = i % 6 == 0 ? radius - 14 : radius - 8;
      canvas.drawLine(
        center + Offset(math.sin(angle) * inner, -math.cos(angle) * inner),
        center + Offset(math.sin(angle) * (radius - 4), -math.cos(angle) * (radius - 4)),
        tick,
      );
    }

    // الشمال يدور مع الجهاز حين تتوفر البوصلة.
    final double northAngle = rotateByHeading ? -heading * math.pi / 180 : 0;
    final Offset north = center +
        Offset(math.sin(northAngle) * (radius - 34), -math.cos(northAngle) * (radius - 34));
    final TextPainter northLabel = TextPainter(
      text: TextSpan(
        text: 'ش',
        style: AppTextStyles.caption.copyWith(
          color: palette.textPrimary,
          fontSize: 13,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    northLabel.paint(canvas, north - Offset(northLabel.width / 2, northLabel.height / 2));
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) =>
      oldDelegate.heading != heading || oldDelegate.rotateByHeading != rotateByHeading;
}

/// الزاوية والمسافة بالأرقام.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.bearing,
    required this.distanceKm,
    required this.palette,
  });

  final double bearing;
  final double distanceKm;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        Column(
          children: <Widget>[
            Text(
              '${ArabicFormatters.number(bearing.round())}°',
              style: AppTextStyles.heading.copyWith(
                color: palette.textPrimary,
                fontSize: 30,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'من الشمال',
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        Column(
          children: <Widget>[
            Text(
              '${ArabicFormatters.number(distanceKm.round())} كم',
              style: AppTextStyles.heading.copyWith(
                color: palette.textPrimary,
                fontSize: 30,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'إلى مكة المكرمة',
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, required this.palette});

  final IconData icon;
  final String text;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: palette.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: palette.textSecondary,
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }
}
