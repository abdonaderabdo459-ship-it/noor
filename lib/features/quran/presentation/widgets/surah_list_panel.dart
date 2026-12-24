import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';

/// قائمة السور: الرقم، الاسم، عدد الآيات، وحالة التنزيل.
class SurahListPanel extends StatelessWidget {
  const SurahListPanel({
    required this.surahs,
    required this.onTap,
    this.isDownloaded,
    this.onDownload,
    super.key,
  });

  final List<Surah> surahs;
  final ValueChanged<Surah> onTap;
  final bool Function(Surah surah)? isDownloaded;
  final ValueChanged<Surah>? onDownload;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < surahs.length; index++)
            _SurahRow(
              surah: surahs[index],
              downloaded: isDownloaded?.call(surahs[index]) ?? false,
              onTap: () => onTap(surahs[index]),
              onDownload: onDownload == null
                  ? null
                  : () => onDownload!(surahs[index]),
              showDivider: index != surahs.length - 1,
            ),
        ],
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({
    required this.surah,
    required this.downloaded,
    required this.onTap,
    required this.onDownload,
    required this.showDivider,
  });

  final Surah surah;
  final bool downloaded;
  final VoidCallback onTap;
  final VoidCallback? onDownload;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: <Widget>[
                _SurahNumberBadge(number: surah.number),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(surah.name, style: AppTextStyles.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${ArabicFormatters.number(surah.ayahCount)} آيات · ${surah.revelationLabel}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onDownload,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    downloaded
                        ? Icons.offline_pin_rounded
                        : Icons.download_outlined,
                    size: 19,
                    color: downloaded
                        ? AppColors.primary
                        : AppColors.textMuted,
                  ),
                ),
                Icon(
                  Icons.play_circle_outline_rounded,
                  size: 24,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(indent: 56, endIndent: 14, height: 1),
      ],
    );
  }
}

class _SurahNumberBadge extends StatelessWidget {
  const _SurahNumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.surfaceSoft,
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Text(
        ArabicFormatters.number(number),
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
