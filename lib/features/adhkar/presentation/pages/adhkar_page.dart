import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/core/widgets/counter_text.dart';
import 'package:noor/core/widgets/segmented_switch.dart';
import 'package:noor/core/widgets/soft_chip.dart';
import 'package:noor/features/adhkar/domain/entities/dhikr.dart';
import 'package:noor/features/adhkar/presentation/controllers/adhkar_controller.dart';
import 'package:noor/features/adhkar/presentation/controllers/tasbeeh_controller.dart';
import 'package:noor/features/adhkar/presentation/widgets/adhkar_category_card.dart';
import 'package:noor/features/adhkar/presentation/widgets/tasbeeh_ring.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart'
    show ViewStatus;
import 'package:provider/provider.dart';

/// شاشة الأذكار: أبواب الأذكار والسبحة في مكان واحد.
class AdhkarPage extends StatefulWidget {
  const AdhkarPage({super.key});

  @override
  State<AdhkarPage> createState() => _AdhkarPageState();
}

class _AdhkarPageState extends State<AdhkarPage> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdhkarController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: <Widget>[
        Text('الأذكار', style: AppTextStyles.titleLarge),
        const SizedBox(height: 4),
        Text(
          'أذكار الصباح والمساء والنوم والدعاء، وسبحة إلكترونية',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 16),
        SegmentedSwitch(
          labels: const <String>['الأذكار', 'السبحة'],
          selectedIndex: _tab,
          onChanged: (int index) => setState(() => _tab = index),
        ),
        const SizedBox(height: 18),
        if (_tab == 0) const _AdhkarTab() else const _TasbeehTab(),
      ],
    );
  }
}

class _AdhkarTab extends StatelessWidget {
  const _AdhkarTab();

  @override
  Widget build(BuildContext context) {
    final AdhkarController controller = context.watch<AdhkarController>();

    if (controller.status == ViewStatus.loading ||
        controller.status == ViewStatus.initial) {
      return const MessagePanel(
        icon: Icons.hourglass_empty_rounded,
        title: 'بنحمّل الأذكار',
        busy: true,
      );
    }

    if (controller.status == ViewStatus.error) {
      return MessagePanel(
        icon: Icons.error_outline_rounded,
        title: 'تعذّر تحميل الأذكار',
        message: 'جرّب تفتح الشاشة تاني.',
        actionLabel: 'إعادة المحاولة',
        onAction: controller.load,
      );
    }

    final List<AdhkarCategory> categories = controller.visibleCategories;
    return Column(
      children: <Widget>[
        GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          radius: 10,
          child: Row(
            children: <Widget>[
              Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: controller.search,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'ابحث في الأذكار',
                    hintStyle: AppTextStyles.bodySecondary.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              Text(
                '${ArabicFormatters.number(categories.length)} باب',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final AdhkarCategory category in categories)
          AdhkarCategoryCard(
            category: category,
            onTap: () => _openCategory(context, category),
          ),
      ],
    );
  }

  void _openCategory(BuildContext context, AdhkarCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AdhkarCategorySheet(category: category),
      ),
    );
  }
}

/// شاشة باب واحد من الأذكار مع عدّاد لكل ذكر.
class _AdhkarCategorySheet extends StatefulWidget {
  const _AdhkarCategorySheet({required this.category});

  final AdhkarCategory category;

  @override
  State<_AdhkarCategorySheet> createState() => _AdhkarCategorySheetState();
}

class _AdhkarCategorySheetState extends State<_AdhkarCategorySheet> {
  final Map<int, int> _counters = <int, int>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.category.title)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        itemCount: widget.category.items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final Dhikr dhikr = widget.category.items[index];
          final int done = _counters[index] ?? 0;
          return GlassPanel(
            onTap: () => setState(() {
              _counters[index] = (done + 1).clamp(0, dhikr.repeatCount);
            }),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(dhikr.text, style: AppTextStyles.body.copyWith(height: 1.9)),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    CounterText(
                      done: done,
                      target: dhikr.repeatCount,
                      style: AppTextStyles.caption,
                    ),
                    const Spacer(),
                    if (dhikr.repeatCount > 1)
                      Text('اضغط للتكرار', style: AppTextStyles.label),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TasbeehTab extends StatelessWidget {
  const _TasbeehTab();

  @override
  Widget build(BuildContext context) {
    final TasbeehController controller = context.watch<TasbeehController>();

    return Column(
      children: <Widget>[
        GlassPanel(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            children: <Widget>[
              Text(
                controller.preset.text,
                style: AppTextStyles.quran.copyWith(fontSize: 26),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              TasbeehRing(
                count: controller.count,
                target: controller.target,
                progress: controller.progress,
                onTap: controller.increment,
              ),
              const SizedBox(height: 18),
              Text(
                'إجمالي النهاردة ${ArabicFormatters.number(controller.dailyCount)} تسبيحة',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassPanel(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('الذكر', style: AppTextStyles.label),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (int index = 0; index < kTasbeehPresets.length; index++)
                    SoftChip(
                      label: kTasbeehPresets[index].text,
                      selected: index ==
                          kTasbeehPresets.indexOf(controller.preset),
                      onTap: () => controller.selectPreset(index),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('الهدف', style: AppTextStyles.label),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  for (final int target in <int>[33, 34, 99, 100])
                    SoftChip(
                      label: ArabicFormatters.number(target),
                      selected: controller.target == target,
                      onTap: () => controller.setTarget(target),
                    ),
                  SoftChip(
                    label: 'تصفير',
                    icon: Icons.refresh_rounded,
                    onTap: controller.reset,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
