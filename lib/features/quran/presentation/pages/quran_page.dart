import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/core/widgets/numeric_text.dart';
import 'package:noor/core/widgets/section_title.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart'
    show ViewStatus;
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:noor/features/quran/presentation/pages/downloads_page.dart';
import 'package:noor/features/quran/presentation/pages/reciter_picker_page.dart';
import 'package:noor/features/quran/presentation/pages/surah_reader_page.dart';
import 'package:noor/features/quran/presentation/widgets/player_card.dart';
import 'package:noor/features/quran/presentation/widgets/reciter_card.dart';
import 'package:noor/features/quran/presentation/widgets/surah_list_panel.dart';
import 'package:provider/provider.dart';

/// شاشة المصحف: القارئ، المشغّل، وقائمة السور مع التنزيل.
class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  final ValueNotifier<Map<int, double>> _downloadProgress =
  ValueNotifier<Map<int, double>>(<int, double>{});
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final QuranController controller = context.read<QuranController>();
      if (controller.status == ViewStatus.initial) {
        controller.load();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _downloadProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // كل select بيعيد بناء الصفحة بس لو القيمة دي نفسها اتغيرت.
    final Reciter? reciter = context.select<QuranController, Reciter?>(
          (QuranController c) => c.selectedReciter,
    );
    final ViewStatus status = context.select<QuranController, ViewStatus>(
          (QuranController c) => c.status,
    );
    final List<Surah> surahs = context.select<QuranController, List<Surah>>(
          (QuranController c) => List<Surah>.of(c.visibleSurahs),
    );
    final int downloadedBytes = context.select<QuranController, int>(
          (QuranController c) => c.downloadedBytes,
    );
    final QuranController controller = context.read<QuranController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('المصحف', style: AppTextStyles.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    '${ArabicFormatters.number(114)} سورة · كل القرّاء · تنزيل داخل التطبيق',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const DownloadsPage()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.download_done,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    NumericText(
                      downloadedBytes > 0
                          ? ArabicFormatters.fileSize(downloadedBytes)
                          : 'التنزيلات',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ReciterCard(
          reciter: reciter,
          onChange: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ReciterPickerPage()),
          ),
        ),
        const SizedBox(height: 12),
        _PlayerSection(
          downloadProgress: _downloadProgress,
          onStep: _step,
          onDownload: _download,
        ),
        const SizedBox(height: 18),
        GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          radius: 10,
          child: Row(
            children: <Widget>[
              Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: controller.search,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'ابحث عن سورة',
                    hintStyle: AppTextStyles.bodySecondary.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _searchController,
                builder: (BuildContext context, TextEditingValue value, _) {
                  if (value.text.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    onPressed: () {
                      _searchController.clear();
                      controller.search('');
                    },
                    icon: const Icon(Icons.close_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionTitle(
          title: 'السور',
          actionLabel: '${ArabicFormatters.number(surahs.length)} سورة',
        ),
        const SizedBox(height: 10),
        if (status == ViewStatus.loading)
          const MessagePanel(
            icon: Icons.hourglass_empty_rounded,
            title: 'بنحمّل المصحف',
            busy: true,
          )
        else
          SurahListPanel(
            surahs: surahs,
            isDownloaded: reciter == null
                ? null
                : (Surah surah) => controller.isDownloaded(reciter, surah),
            onDownload: _download,
            onTap: _openSurah,
          ),
      ],
    );
  }

  Future<void> _openSurah(Surah surah) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SurahReaderPage(surah: surah)),
    );
  }

  Future<void> _download(Surah surah) async {
    final QuranController controller = context.read<QuranController>();
    if (_downloadProgress.value.containsKey(surah.number)) {
      return;
    }
    _setProgress(surah.number, 0);

    try {
      await controller.downloadSurah(
        surah,
        onProgress: (double progress) {
          final double last = _downloadProgress.value[surah.number] ?? 0;
          // تحديث كل 1% كفاية.
          if (mounted && (progress - last >= 0.01 || progress >= 1)) {
            _setProgress(surah.number, progress);
          }
        },
      );
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('تعذّر التنزيل: $error')));
      }
    } finally {
      if (mounted) {
        _downloadProgress.value = Map<int, double>.of(_downloadProgress.value)
          ..remove(surah.number);
      }
    }
  }

  void _setProgress(int surahNumber, double progress) {
    _downloadProgress.value = <int, double>{
      ..._downloadProgress.value,
      surahNumber: progress,
    };
  }

  Future<void> _step(int delta) async {
    final QuranController controller = context.read<QuranController>();
    final PlaybackController playback = context.read<PlaybackController>();
    final Surah? current = playback.state.surah;
    if (current == null) {
      return;
    }
    final int index = controller.surahs.indexWhere(
          (Surah surah) => surah.number == current.number,
    );
    final int nextIndex = index + delta;
    if (nextIndex < 0 || nextIndex >= controller.surahs.length) {
      return;
    }
    final Reciter? reciter = controller.selectedReciter;
    if (reciter == null) {
      return;
    }
    final Surah target = controller.surahs[nextIndex];
    final String? localPath = await controller.localPathFor(target);
    await playback.play(surah: target, reciter: reciter, localPath: localPath);
    await controller.rememberSurah(target);
  }
}

/// المشغّل لوحده، عشان تحديثات التشغيل ما تعيدش بناء الصفحة كلها.
class _PlayerSection extends StatelessWidget {
  const _PlayerSection({
    required this.downloadProgress,
    required this.onStep,
    required this.onDownload,
  });

  final ValueNotifier<Map<int, double>> downloadProgress;
  final void Function(int delta) onStep;
  final void Function(Surah surah) onDownload;

  @override
  Widget build(BuildContext context) {
    final QuranController controller = context.watch<QuranController>();
    final PlaybackController playback = context.watch<PlaybackController>();
    final Reciter? reciter = controller.selectedReciter;
    final Surah? surah = playback.state.surah;

    return RepaintBoundary(
      child: ValueListenableBuilder<Map<int, double>>(
        valueListenable: downloadProgress,
        builder: (BuildContext context, Map<int, double> progress, _) {
          return PlayerCard(
            playback: playback.state,
            isDownloaded:
            surah != null &&
                reciter != null &&
                controller.isDownloaded(reciter, surah),
            downloadProgress: surah == null ? null : progress[surah.number],
            onToggle: playback.toggle,
            onSeek: playback.seek,
            onPrevious: () => onStep(-1),
            onNext: () => onStep(1),
            onDownload: surah == null ? null : () => onDownload(surah),
          );
        },
      ),
    );
  }
}
