import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/message_panel.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:provider/provider.dart';

/// اختيار القارئ والرواية من قائمة كاملة.
class ReciterPickerPage extends StatefulWidget {
  const ReciterPickerPage({super.key});

  @override
  State<ReciterPickerPage> createState() => _ReciterPickerPageState();
}

class _ReciterPickerPageState extends State<ReciterPickerPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<Reciter> all = context.select<QuranController, List<Reciter>>(
          (QuranController c) => List<Reciter>.of(c.reciters),
    );
    final Object? selectedId = context.select<QuranController, Object?>(
          (QuranController c) => c.selectedReciter?.id,
    );
    final List<Reciter> reciters = all
        .where(
          (Reciter reciter) =>
      _query.isEmpty ||
          reciter.name.contains(_query) ||
          reciter.rewaya.contains(_query),
    )
        .toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('القرّاء')),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            sliver: SliverToBoxAdapter(
              child: GlassPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                radius: 10,
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        onChanged: (String value) =>
                            setState(() => _query = value.trim()),
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'ابحث باسم القارئ',
                          hintStyle: AppTextStyles.bodySecondary.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (reciters.isEmpty)
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: MessagePanel(
                  icon: Icons.search_off_rounded,
                  title: ' لا يوجد قارئ ب هذا الاسم ',
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.builder(
                itemCount: reciters.length,
                itemBuilder: (BuildContext context, int index) {
                  final Reciter reciter = reciters[index];
                  return ListTile(
                    onTap: () async {
                      await context.read<QuranController>().selectReciter(
                        reciter,
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    title: Text(reciter.name, style: AppTextStyles.titleMedium),
                    subtitle: Text(
                      reciter.rewaya,
                      style: AppTextStyles.caption,
                    ),
                    trailing: reciter.id == selectedId
                        ? Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: 20,
                    )
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
