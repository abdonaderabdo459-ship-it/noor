import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/features/hadith/domain/entities/hadith.dart';
import 'package:noor/features/hadith/presentation/controllers/hadith_controller.dart';
import 'package:noor/features/hadith/presentation/pages/hadith_list_page.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart'
    show ViewStatus;
import 'package:provider/provider.dart';

/// مكتبة الأحاديث: أقسام رئيسية، وكل قسم فيه قائمة أحاديث كاملة.
class HadithPage extends StatefulWidget {
  const HadithPage({super.key});

  @override
  State<HadithPage> createState() => _HadithPageState();
}

class _HadithPageState extends State<HadithPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HadithController>().loadCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final HadithController controller = context.watch<HadithController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: <Widget>[
        Text('الأحاديث', style: AppTextStyles.titleLarge),
        const SizedBox(height: 4),
        Text(
          'أحاديث صحيحة مع درجتها وشرحها ومرجعها',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 18),
        if (controller.categoriesStatus == ViewStatus.loading ||
            controller.categoriesStatus == ViewStatus.initial)
          const MessagePanel(
            icon: Icons.hourglass_empty_rounded,
            title: 'بنحمّل الأقسام',
            busy: true,
          )
        else if (controller.categoriesStatus == ViewStatus.error)
          MessagePanel(
            icon: Icons.cloud_off_rounded,
            title: 'مفيش اتصال بالإنترنت',
            message: controller.errorMessage,
            actionLabel: 'إعادة المحاولة',
            onAction: controller.loadCategories,
          )
        else
          for (final HadithCategory category in controller.categories)
            GlassPanel(
              radius: 10,
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              margin: const EdgeInsets.only(bottom: 10),
              onTap: () => _openCategory(category),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.library_books_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          category.title,
                          style: AppTextStyles.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${ArabicFormatters.number(category.count)} حديث',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textMuted,
                    size: 22,
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Future<void> _openCategory(HadithCategory category) async {
    final HadithController controller = context.read<HadithController>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HadithListPage(category: category),
      ),
    );
    controller.clearCategory();
  }
}
