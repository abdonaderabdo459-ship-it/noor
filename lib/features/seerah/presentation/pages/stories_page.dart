import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/seerah/domain/entities/seerah_event.dart';
import 'package:noor/features/seerah/presentation/controllers/seerah_controller.dart';
import 'package:noor/features/seerah/presentation/pages/story_detail_page.dart';
import 'package:provider/provider.dart';

/// قصص إسلامية من القرآن.
class StoriesPage extends StatefulWidget {
  const StoriesPage({super.key});

  @override
  State<StoriesPage> createState() => _StoriesPageState();
}

class _StoriesPageState extends State<StoriesPage> {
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
              Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.arrow_forward, color: palette.textPrimary),
                    tooltip: 'رجوع',
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'قصص إسلامية',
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
                  'قصص من القرآن والتاريخ',
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (controller.status == ViewStatus.loading)
                const Center(child: CircularProgressIndicator())
              else
                GlassPanel(
                  radius: 10,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: <Widget>[
                      for (
                        int index = 0;
                        index < controller.stories.length;
                        index++
                      ) ...<Widget>[
                        _StoryRow(
                          story: controller.stories[index],
                          onTap: () =>
                              Navigator.of(context)
                                  .push(_storyRoute(controller.stories, index)),
                        ),
                        if (index != controller.stories.length - 1)
                          Container(height: 1, color: palette.hairline),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// مسار صفحة القصة مع السابق والتالي في القسم نفسه.
Route<void> _storyRoute(List<IslamicStory> stories, int index) {
  return MaterialPageRoute<void>(
    builder: (BuildContext pageContext) {
      final IslamicStory story = stories[index];
      return StoryDetailPage(
        title: story.title,
        meta: story.subtitle,
        body: story.body,
        quote: story.quote,
        quoteRef: story.quoteRef,
        source: story.source,
        previous: index > 0
            ? DetailNeighbour(
                title: stories[index - 1].title,
                onOpen: () =>
                    Navigator.of(pageContext)
                        .pushReplacement(_storyRoute(stories, index - 1)),
              )
            : null,
        next: index < stories.length - 1
            ? DetailNeighbour(
                title: stories[index + 1].title,
                onOpen: () =>
                    Navigator.of(pageContext)
                        .pushReplacement(_storyRoute(stories, index + 1)),
              )
            : null,
      );
    },
  );
}

class _StoryRow extends StatelessWidget {
  const _StoryRow({required this.story, required this.onTap});

  final IslamicStory story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    story.title,
                    style: AppTextStyles.body.copyWith(
                      color: palette.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    story.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              color: palette.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
