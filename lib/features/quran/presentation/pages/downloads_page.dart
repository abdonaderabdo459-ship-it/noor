import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/core/widgets/numeric_text.dart';
import 'package:noor/features/quran/domain/entities/downloaded_surah.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:provider/provider.dart';

/// التنزيلات: ما هو محفوظ على الجهاز، وحذفه.
class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final List<DownloadedSurah> downloads = context
        .select<QuranController, List<DownloadedSurah>>(
          (QuranController c) => List<DownloadedSurah>.of(c.downloads),
    );
    final List<String> activeKeys = context
        .select<QuranController, List<String>>(
          (QuranController c) => List<String>.of(c.activeDownloadKeys),
    );
    final int bytes = context.select<QuranController, int>(
          (QuranController c) => c.downloadedBytes,
    );
    // عشان أسماء السور تظهر أول ما التحميل يخلص.
    context.select<QuranController, Object>((QuranController c) => c.status);
    final QuranController controller = context.read<QuranController>();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverList.list(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: Icon(
                            Icons.arrow_forward,
                            color: palette.textPrimary,
                          ),
                          tooltip: 'رجوع',
                        ),
                      ],
                    ),
                    Text(
                      'التنزيلات',
                      style: AppTextStyles.heading.copyWith(
                        color: palette.textPrimary,
                        fontSize: 26,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'تُحفظ داخل التطبيق وتُقرأ بلا إنترنت.',
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        NumericText(
                          ArabicFormatters.fileSize(bytes),
                          style: AppTextStyles.caption.copyWith(
                            color: palette.accent,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(height: 1, color: palette.hairline),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.builder(
                  itemCount: activeKeys.length,
                  itemBuilder: (BuildContext context, int index) => Padding(
                    key: ValueKey<String>(activeKeys[index]),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ActiveDownloadItem(downloadKey: activeKeys[index]),
                  ),
                ),
              ),
              if (downloads.isEmpty && activeKeys.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 28),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'لا توجد سور منزّلة بعد. من قائمة السور اضغط سهم التنزيل بجانب السورة، وستجدها هنا.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textSecondary,
                        fontSize: 14.5,
                        height: 1.9,
                      ),
                    ),
                  ),
                )
              else ...<Widget>[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.builder(
                    itemCount: downloads.length,
                    itemBuilder: (BuildContext context, int index) {
                      final DownloadedSurah entry = downloads[index];
                      return Column(
                        children: <Widget>[
                          _DownloadRow(
                            title: controller.surahName(entry.surahNumber),
                            subtitle: controller.reciterName(entry.reciterKey),
                            trailing: ArabicFormatters.fileSize(entry.bytes),
                            onDelete: () => controller.deleteDownload(entry),
                          ),
                          Container(height: 1, color: palette.hairline),
                        ],
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  sliver: SliverToBoxAdapter(
                    child: TextButton.icon(
                      onPressed: () => _confirmDeleteAll(context, controller),
                      icon: Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: palette.accent,
                      ),
                      label: Text(
                        'حذف كل التنزيلات',
                        style: AppTextStyles.caption.copyWith(
                          color: palette.accent,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAll(
      BuildContext context,
      QuranController controller,
      ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('حذف كل التنزيلات؟'),
        content: const Text('ستحتاج إنترنت من جديد لسماع أي سورة.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await controller.deleteAllDownloads();
    }
  }
}

/// بيتابع تقدّم تنزيل واحد بس.
class _ActiveDownloadItem extends StatelessWidget {
  const _ActiveDownloadItem({required this.downloadKey});

  final String downloadKey;

  @override
  Widget build(BuildContext context) {
    final double progress = context.select<QuranController, double>(
          (QuranController c) => c.progressFor(downloadKey),
    );
    final QuranController controller = context.read<QuranController>();

    return _ActiveDownloadRow(
      title: controller.surahName(
        int.tryParse(downloadKey.split('-').last) ?? 0,
      ),
      subtitle: controller.reciterName(
        downloadKey.substring(0, downloadKey.lastIndexOf('-')),
      ),
      progress: progress,
      onCancel: () => controller.cancelDownload(downloadKey),
    );
  }
}

/// تنزيل جارٍ: شريط تقدّم وزر إلغاء.
class _ActiveDownloadRow extends StatelessWidget {
  const _ActiveDownloadRow({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.onCancel,
  });

  final String title;
  final String subtitle;
  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      color: palette.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            NumericText(
              '${ArabicFormatters.number((progress * 100).round())}٪',
              style: AppTextStyles.caption.copyWith(
                color: palette.accent,
                fontSize: 13,
              ),
            ),
            TextButton(
              onPressed: onCancel,
              child: Text(
                'إلغاء',
                style: AppTextStyles.caption.copyWith(
                  color: palette.accent,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: palette.hairline,
            valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
          ),
        ),
      ],
    );
  }
}

class _DownloadRow extends StatelessWidget {
  const _DownloadRow({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onDelete,
  });

  final String title;
  final String subtitle;
  final String trailing;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    color: palette.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          NumericText(
            trailing,
            style: AppTextStyles.caption.copyWith(
              color: palette.textSecondary,
              fontSize: 13,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(Icons.close, size: 18, color: palette.textSecondary),
            tooltip: 'حذف',
          ),
        ],
      ),
    );
  }
}
