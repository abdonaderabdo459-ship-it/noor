import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/features/hadith/domain/entities/hadith.dart';
import 'package:noor/features/hadith/presentation/controllers/hadith_controller.dart';
import 'package:provider/provider.dart';

/// حديث واحد كامل: النص، الدرجة، الشرح، والمرجع.
class HadithDetailPage extends StatefulWidget {
  const HadithDetailPage({required this.hadithId, super.key});

  final int hadithId;

  @override
  State<HadithDetailPage> createState() => _HadithDetailPageState();
}

class _HadithDetailPageState extends State<HadithDetailPage> {
  late final Future<Hadith> _hadith =
      context.read<HadithController>().loadHadith(widget.hadithId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الحديث')),
      body: FutureBuilder<Hadith>(
        future: _hadith,
        builder: (BuildContext context, AsyncSnapshot<Hadith> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: MessagePanel(
                icon: Icons.hourglass_empty_rounded,
                title: 'بنحمّل الحديث',
                busy: true,
              ),
            );
          }

          final Hadith? hadith = snapshot.data;
          if (hadith == null) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: MessagePanel(
                icon: Icons.cloud_off_rounded,
                title: 'تعذّر تحميل الحديث',
                message: 'اتأكد من الاتصال وجرّب تاني.',
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            hadith.grade.isEmpty ? 'حديث' : hadith.grade,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            hadith.attribution,
                            style: AppTextStyles.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(hadith.text, style: AppTextStyles.quran.copyWith(fontSize: 22)),
                  ],
                ),
              ),
              if (hadith.explanation.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                GlassPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('الشرح', style: AppTextStyles.label),
                      const SizedBox(height: 10),
                      Text(hadith.explanation, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ],
              if (hadith.reference.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                GlassPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('المرجع', style: AppTextStyles.label),
                      const SizedBox(height: 10),
                      Text(hadith.reference, style: AppTextStyles.bodySecondary),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
