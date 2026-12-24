import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/features/quran/domain/entities/ayah.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:provider/provider.dart';

/// قراءة نص السورة مع إمكانية الاستماع والتنزيل.
class SurahReaderPage extends StatefulWidget {
  const SurahReaderPage({required this.surah, super.key});

  final Surah surah;

  @override
  State<SurahReaderPage> createState() => _SurahReaderPageState();
}

class _SurahReaderPageState extends State<SurahReaderPage> {
  /// عدد الآيات في كل جزء بيترسم لوحده.
  static const int _chunkSize = 8;

  late Future<List<String>> _chunks;

  @override
  void initState() {
    super.initState();
    _chunks = _loadChunks();
  }

  Future<List<String>> _loadChunks() async {
    final List<Ayah> ayahs = await context
        .read<QuranRepository>()
        .loadSurahAyahs(widget.surah.number);
    return <String>[
      for (int i = 0; i < ayahs.length; i += _chunkSize)
        _joinAyahs(ayahs.skip(i).take(_chunkSize)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // الصفحة بتتبني تاني بس لما حالة التشغيل تتغير، مش مع كل ثانية.
    final bool isPlaying = context.select<PlaybackController, bool>(
          (PlaybackController playback) =>
      playback.state.surah?.number == widget.surah.number &&
          playback.state.playing,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.surah.name),
        actions: <Widget>[
          IconButton(
            onPressed: _togglePlayback,
            icon: Icon(
              isPlaying
                  ? Icons.pause_circle_filled_rounded
                  : Icons.play_circle_fill_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<List<String>>(
        future: _chunks,
        builder: (BuildContext context, AsyncSnapshot<List<String>> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: MessagePanel(
                icon: Icons.hourglass_empty_rounded,
                title: 'بنحمّل نص السورة',
                busy: true,
              ),
            );
          }

          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: MessagePanel(
                icon: Icons.cloud_off_rounded,
                title: 'تعذّر تحميل النص',
                message: 'النص بيحتاج إنترنت أول مرة، وبعدها يبقى متاح.',
                actionLabel: 'إعادة المحاولة',
                onAction: () => setState(() {
                  _chunks = _loadChunks();
                }),
              ),
            );
          }

          final List<String> chunks = snapshot.data ?? <String>[];
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            itemCount: chunks.length + 1,
            itemBuilder: (BuildContext context, int index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${widget.surah.revelationLabel} · ${ArabicFormatters.number(widget.surah.ayahCount)} آية',
                    style: AppTextStyles.caption,
                  ),
                );
              }
              return Text(
                chunks[index - 1],
                style: AppTextStyles.quran,
                textAlign: TextAlign.justify,
              );
            },
          );
        },
      ),
    );
  }

  String _joinAyahs(Iterable<Ayah> ayahs) {
    final StringBuffer buffer = StringBuffer();
    for (final Ayah ayah in ayahs) {
      buffer.write(ayah.text);
      buffer.write(' ﴿${ArabicFormatters.number(ayah.number)}﴾ ');
    }
    return buffer.toString();
  }

  Future<void> _togglePlayback() async {
    final QuranController controller = context.read<QuranController>();
    final PlaybackController playback = context.read<PlaybackController>();
    final Reciter? reciter = controller.selectedReciter;
    if (reciter == null) {
      return;
    }
    if (playback.state.surah?.number == widget.surah.number) {
      await playback.toggle();
      return;
    }
    final String? localPath = await controller.localPathFor(widget.surah);
    await playback.play(
      surah: widget.surah,
      reciter: reciter,
      localPath: localPath,
    );
    await controller.rememberSurah(widget.surah);
  }
}
