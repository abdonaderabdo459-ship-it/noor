import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/numeric_text.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';

/// مشغّل السورة: اسم السورة، شريط التقدّم، وأزرار التحكم.
class PlayerCard extends StatelessWidget {
  const PlayerCard({
    required this.playback,
    required this.onToggle,
    required this.onSeek,
    required this.onPrevious,
    required this.onNext,
    required this.isDownloaded,
    this.onDownload,
    this.downloadProgress,
    super.key,
  });

  final PlaybackState playback;
  final VoidCallback onToggle;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool isDownloaded;
  final VoidCallback? onDownload;
  final double? downloadProgress;

  @override
  Widget build(BuildContext context) {
    final Duration duration = playback.duration;
    final double maxMillis = duration.inMilliseconds.toDouble().clamp(1, 1e9);
    final double currentMillis =
        playback.position.inMilliseconds.toDouble().clamp(0, maxMillis);

    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.backgroundElevated,
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(
                  Icons.menu_book_outlined,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      playback.surah?.name ?? 'اختر سورة للاستماع',
                      style: AppTextStyles.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      playback.reciter?.name ?? 'لم يتم اختيار قارئ',
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _DownloadButton(
                isDownloaded: isDownloaded,
                progress: downloadProgress,
                onTap: onDownload,
              ),
            ],
          ),
          const SizedBox(height: 6),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            ),
            child: Slider(
              value: currentMillis,
              max: maxMillis,
              onChanged: (double value) =>
                  onSeek(Duration(milliseconds: value.round())),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: <Widget>[
                NumericText(
                  ArabicFormatters.playbackDuration(playback.position),
                  style: AppTextStyles.caption,
                ),
                const Spacer(),
                NumericText(
                  ArabicFormatters.playbackDuration(duration),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton(
                onPressed: onPrevious,
                icon: const Icon(Icons.skip_next_rounded),
                color: AppColors.textSecondary,
                tooltip: 'السورة السابقة',
              ),
              const SizedBox(width: 6),
              _PlayButton(playing: playback.playing, loading: playback.loading, onTap: onToggle),
              const SizedBox(width: 6),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.skip_previous_rounded),
                color: AppColors.textSecondary,
                tooltip: 'السورة التالية',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.playing,
    required this.loading,
    required this.onTap,
  });

  final bool playing;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColors.primary,
        ),
        child: loading
            ? Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.background,
                ),
              )
            : Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: AppColors.background,
                size: 30,
              ),
      ),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton({
    required this.isDownloaded,
    required this.progress,
    required this.onTap,
  });

  final bool isDownloaded;
  final double? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (progress != null) {
      return SizedBox(
        width: 34,
        height: 34,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: CircularProgressIndicator(strokeWidth: 2.2, value: progress),
        ),
      );
    }

    return IconButton(
      onPressed: onTap,
      tooltip: isDownloaded ? 'منزّلة داخل التطبيق' : 'تنزيل السورة',
      icon: Icon(
        isDownloaded
            ? Icons.offline_pin_rounded
            : Icons.download_rounded,
        color: isDownloaded ? AppColors.primary : AppColors.textSecondary,
        size: 21,
      ),
    );
  }
}
