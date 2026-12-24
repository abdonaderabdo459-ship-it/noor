import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/features/hadith/domain/entities/hadith.dart';
import 'package:noor/features/hadith/presentation/controllers/hadith_controller.dart';
import 'package:noor/features/hadith/presentation/pages/hadith_detail_page.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart'
    show ViewStatus;
import 'package:provider/provider.dart';

/// أحاديث قسم واحد، بتحميل تدريجي أثناء التمرير.
class HadithListPage extends StatefulWidget {
  const HadithListPage({required this.category, super.key});

  final HadithCategory category;

  @override
  State<HadithListPage> createState() => _HadithListPageState();
}

class _HadithListPageState extends State<HadithListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HadithController>().openCategory(widget.category);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 320) {
      context.read<HadithController>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HadithController controller = context.watch<HadithController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.category.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${ArabicFormatters.number(widget.category.count)} حديث',
              style: AppTextStyles.caption,
            ),
          ),
        ),
      ),
      body: _buildBody(controller),
    );
  }

  Widget _buildBody(HadithController controller) {
    if (controller.listStatus == ViewStatus.loading && controller.items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: MessagePanel(
          icon: Icons.hourglass_empty_rounded,
          title: 'بنحمّل الأحاديث',
          busy: true,
        ),
      );
    }

    if (controller.listStatus == ViewStatus.error && controller.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: MessagePanel(
          icon: Icons.cloud_off_rounded,
          title: 'تعذّر تحميل الأحاديث',
          message: controller.errorMessage,
          actionLabel: 'إعادة المحاولة',
          onAction: controller.loadMore,
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      itemCount: controller.items.length + (controller.hasMore ? 1 : 0),
      itemBuilder: (BuildContext context, int index) {
        if (index >= controller.items.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            ),
          );
        }

        final HadithSummary item = controller.items[index];
        return GlassPanel(
          radius: 10,
          margin: const EdgeInsets.only(bottom: 10),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => HadithDetailPage(hadithId: item.id),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.title,
                style: AppTextStyles.body.copyWith(height: 1.8),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Text(
                    'اقرأ الحديث',
                    style: AppTextStyles.label.copyWith(fontSize: 12.5),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
