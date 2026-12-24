import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/seerah/domain/entities/seerah_event.dart';
import 'package:noor/features/seerah/presentation/controllers/seerah_controller.dart';
import 'package:noor/features/seerah/presentation/pages/sources_page.dart';
import 'package:noor/features/seerah/presentation/pages/story_detail_page.dart';
import 'package:provider/provider.dart';

/// السيرة النبوية: محطات مرتّبة من المولد إلى الوفاة.
class SeerahPage extends StatefulWidget {
  const SeerahPage({super.key});

  @override
  State<SeerahPage> createState() => _SeerahPageState();
}

class _SeerahPageState extends State<SeerahPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SeerahController>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final SeerahController controller = context.watch<SeerahController>();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: <Widget>[
              _Header(
                title: 'السيرة النبوية',
                subtitle: 'محطات من حياة النبي ﷺ',
              ),
              const SizedBox(height: 16),
              if (controller.status == ViewStatus.loading)
                const Center(child: CircularProgressIndicator())
              else
                for (
                  int index = 0;
                  index < controller.seerah.length;
                  index++
                ) ...<Widget>[
                  Builder(
                    builder: (BuildContext tileContext) {
                      final SeerahEvent event = controller.seerah[index];
                      return GlassPanel(
                        radius: 10,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        onTap: () =>
                            Navigator.of(tileContext)
                                .push(_seerahRoute(controller.seerah, index)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              event.period,
                              style: AppTextStyles.caption.copyWith(
                                color: palette.accent,
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              event.title,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              event.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySecondary.copyWith(
                                color: palette.textSecondary,
                                fontSize: 13.5,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SourcesPage()),
                ),
                icon: Icon(
                  Icons.menu_book_outlined,
                  size: 18,
                  color: palette.accent,
                ),
                label: Text(
                  'المصادر',
                  style: AppTextStyles.caption.copyWith(color: palette.accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// مسار صفحة التفصيل مع السابق والتالي في القسم نفسه.
Route<void> _seerahRoute(List<SeerahEvent> events, int index) {
  return MaterialPageRoute<void>(
    builder: (BuildContext pageContext) {
      final SeerahEvent event = events[index];
      return StoryDetailPage(
        title: event.title,
        meta: event.period,
        body: event.summary,
        quote: event.quote,
        quoteSections: event.quoteSections,
        source: event.source,
        previous: index > 0
            ? DetailNeighbour(
                title: events[index - 1].title,
                onOpen: () =>
                    Navigator.of(pageContext)
                        .pushReplacement(_seerahRoute(events, index - 1)),
              )
            : null,
        next: index < events.length - 1
            ? DetailNeighbour(
                title: events[index + 1].title,
                onOpen: () =>
                    Navigator.of(pageContext)
                        .pushReplacement(_seerahRoute(events, index + 1)),
              )
            : null,
      );
    },
  );
}

/// رأس الصفحة: زر رجوع في البداية (يمين) ثم العنوان.
class _Header extends StatelessWidget {
  const _Header({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.arrow_forward, color: palette.textPrimary),
              tooltip: 'رجوع',
            ),
            const SizedBox(width: 4),
            Text(
              title,
              style: AppTextStyles.heading.copyWith(
                color: palette.textPrimary,
                fontSize: 24,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 56),
          child: Text(
            subtitle,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ),
      ],
    );
  }
}
