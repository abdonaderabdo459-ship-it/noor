import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/constants/app_constants.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/features/recitation/domain/entities/recording.dart';
import 'package:noor/features/recitation/presentation/controllers/recitation_controller.dart';
import 'package:provider/provider.dart';

/// تسجيل التلاوة: سجّل صوتك، اسمعه، واحذفه. كل الملفات داخل مساحة التطبيق.
class RecitationPage extends StatefulWidget {
  const RecitationPage({super.key});

  @override
  State<RecitationPage> createState() => _RecitationPageState();
}

class _RecitationPageState extends State<RecitationPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RecitationController>().load();
      }
    });
  }

  /// إفصاح واضح قبل أول استخدام للميكروفون، مرة واحدة فقط.
  Future<bool> _showMicDisclosureIfNeeded(BuildContext context) async {
    final LocalStore store = context.read<LocalStore>();
    if (store.readBool(AppConstants.keyMicDisclosureShown)) {
      return true;
    }
    final bool? agreed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('قبل التسجيل: استخدام الميكروفون'),
        content: const Text(
          'نور يستخدم الميكروفون لتسجيل تلاوتك فقط. '
          'التسجيلات تُحفظ داخل مساحة التطبيق على جهازك، ولا تُرسل إلى أي مكان، '
          'ويمكنك حذف أي تسجيل في أي وقت. '
          'سيطلب أندرويد إذن الميكروفون بعد هذه الرسالة.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('ليس الآن'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    if (agreed ?? false) {
      await store.writeBool(AppConstants.keyMicDisclosureShown, value: true);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final RecitationController controller =
        context.watch<RecitationController>();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.arrow_forward, color: palette.textPrimary),
                    tooltip: 'رجوع',
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'تسجيل التلاوة',
                    style: AppTextStyles.heading.copyWith(
                      color: palette.textPrimary,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'سجّل تلاوتك واحفظها داخل التطبيق',
                textAlign: TextAlign.end,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              RecorderPanel(
                isRecording: controller.isRecording,
                elapsed: controller.elapsed,
                permissionDenied: controller.permissionDenied,
                onTap: () async {
                  if (controller.isRecording) {
                    await controller.stop();
                    return;
                  }
                  if (await _showMicDisclosureIfNeeded(context)) {
                    await controller.start();
                  }
                },
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Text(
                    'تسجيلاتي',
                    style: AppTextStyles.sectionHeading.copyWith(
                      color: palette.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  if (controller.recordings.isNotEmpty)
                    Text(
                      '${ArabicFormatters.number(controller.recordings.length)} تسجيل',
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (controller.recordings.isEmpty)
                GlassPanel(
                  radius: 10,
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      'لسه مفيش تسجيلات',
                      style: AppTextStyles.body.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                GlassPanel(
                  radius: 10,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: <Widget>[
                      for (int index = 0;
                          index < controller.recordings.length;
                          index++) ...<Widget>[
                        _RecordingRow(
                          recording: controller.recordings[index],
                          playing: controller.playingPath ==
                              controller.recordings[index].path,
                          onPlay: () => controller.togglePlayback(
                            controller.recordings[index],
                          ),
                          onDelete: () => controller.delete(
                            controller.recordings[index],
                          ),
                        ),
                        if (index != controller.recordings.length - 1)
                          Container(height: 1, color: palette.hairline),
                      ],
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

class _RecordingRow extends StatelessWidget {
  const _RecordingRow({
    required this.recording,
    required this.playing,
    required this.onPlay,
    required this.onDelete,
  });

  final Recording recording;
  final bool playing;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final DateTime at = recording.createdAt;

    return InkWell(
      onTap: onPlay,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: palette.accent,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'تلاوة ${ArabicFormatters.number(recording.bytes ~/ 1024)} كيلوبايت',
                    style: AppTextStyles.body.copyWith(
                      color: palette.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${ArabicFormatters.gregorianDate(at)} · '
                    '${ArabicFormatters.clock(at)} '
                    '${ArabicFormatters.period(at)}',
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: palette.textSecondary),
              tooltip: 'حذف',
            ),
          ],
        ),
      ),
    );
  }
}

/// لوحة التسجيل: الزر والحالة والعدّاد.
class RecorderPanel extends StatelessWidget {
  const RecorderPanel({
    required this.isRecording,
    required this.elapsed,
    required this.permissionDenied,
    required this.onTap,
    super.key,
  });

  final bool isRecording;
  final Duration elapsed;
  final bool permissionDenied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return GlassPanel(
      radius: 10,
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: <Widget>[
          Text(
            isRecording ? 'جاري التسجيل' : 'جاهز للتسجيل',
            style: AppTextStyles.caption.copyWith(
              color: isRecording ? palette.accent : palette.textSecondary,
            ),
          ),
          // قبل التسجيل لا نعرض عدّادًا أصفارُه نقاطٌ لا تُقرأ.
          if (isRecording) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              ArabicFormatters.elapsedWords(elapsed),
              textAlign: TextAlign.center,
              style: AppTextStyles.heading.copyWith(
                color: palette.textPrimary,
                fontSize: 28,
              ),
            ),
          ],
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: isRecording ? palette.panel : palette.accent,
                border: Border.all(color: palette.accent, width: isRecording ? 1.5 : 1),
              ),
              child: Icon(
                isRecording ? Icons.stop_rounded : Icons.mic_none_outlined,
                size: 34,
                color: isRecording ? palette.accent : palette.onAccent,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isRecording ? 'اضغط للإيقاف والحفظ' : 'اضغط لبدء التسجيل',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
          if (permissionDenied) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'محتاج إذن الميكروفون من إعدادات الجهاز',
              style: AppTextStyles.caption.copyWith(color: palette.textPrimary),
            ),
          ],
        ],
      ),
    );
  }
}
