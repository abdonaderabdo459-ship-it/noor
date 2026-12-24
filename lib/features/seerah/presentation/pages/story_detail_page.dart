import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/features/seerah/domain/entities/seerah_event.dart';

/// صفحة قراءة: عنوان، سطر تعريفي، ونص.
class StoryDetailPage extends StatelessWidget {
  const StoryDetailPage({
    required this.title,
    required this.meta,
    required this.body,
    this.quote,
    this.quoteSections,
    this.quoteRef,
    this.source,
    this.previous,
    this.next,
    super.key,
  });

  final String title;
  final String meta;
  final String body;

  /// نصّ منقول حرفيًا، يُعرض في صندوق منفصل عن كلام التطبيق.
  final String? quote;

  /// مقاطع منقولة كل واحد تحته عنوانه الفرعي من الطبعة، خارج الاقتباس.
  final List<QuoteSection>? quoteSections;
  final String? quoteRef;

  /// الكتاب والطبعة والجزء والصفحة.
  final String? source;

  /// المدخل السابق واللاحق في القسم نفسه.
  final DetailNeighbour? previous;
  final DetailNeighbour? next;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.arrow_forward, color: palette.textPrimary),
                    tooltip: 'رجوع',
                  ),
                ],
              ),
              Text(
                title,
                style: AppTextStyles.heading.copyWith(
                  color: palette.textPrimary,
                  fontSize: 26,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                meta,
                style: AppTextStyles.caption.copyWith(
                  color: palette.accent,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 18),
              Container(height: 1, color: palette.hairline),
              const SizedBox(height: 18),
              Text(
                body,
                style: AppTextStyles.body.copyWith(
                  color: palette.textPrimary,
                  fontSize: 16,
                  height: 2,
                ),
              ),
              if (quoteSections != null)
                for (final QuoteSection section in quoteSections!) ...<Widget>[
                  const SizedBox(height: 20),
                  if (section.heading != null) ...<Widget>[
                    Text(
                      section.heading!,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  _QuoteBlock(quote: section.text),
                ]
              else if (quote != null) ...<Widget>[
                const SizedBox(height: 20),
                _QuoteBlock(quote: quote!, reference: quoteRef),
              ],
              if (source != null) ...<Widget>[
                const SizedBox(height: 22),
                Container(height: 1, color: palette.hairline),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'المصدر: ',
                      style: AppTextStyles.caption.copyWith(
                        color: palette.accent,
                        fontSize: 13,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        source!,
                        style: AppTextStyles.caption.copyWith(
                          color: palette.textSecondary,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (previous != null || next != null) ...<Widget>[
                const SizedBox(height: 28),
                Container(height: 1, color: palette.hairline),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (previous != null)
                      Expanded(
                        child: _NeighbourTile(
                          label: 'السابق',
                          neighbour: previous!,
                        ),
                      )
                    else
                      const Spacer(),
                    if (next != null)
                      Expanded(
                        child: _NeighbourTile(
                          label: 'التالي',
                          neighbour: next!,
                          alignEnd: true,
                        ),
                      )
                    else
                      const Spacer(),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// مدخل مجاور: عنوانه وما يفعله عند الضغط.
class DetailNeighbour {
  const DetailNeighbour({required this.title, required this.onOpen});

  final String title;
  final VoidCallback onOpen;
}

class _NeighbourTile extends StatelessWidget {
  const _NeighbourTile({
    required this.label,
    required this.neighbour,
    this.alignEnd = false,
  });

  final String label;
  final DetailNeighbour neighbour;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return InkWell(
      onTap: neighbour.onOpen,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Column(
          crossAxisAlignment: alignEnd
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: palette.accent,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              neighbour.title,
              textAlign: alignEnd ? TextAlign.end : TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium.copyWith(
                color: palette.textPrimary,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// نصّ منقول: خط فاصل بلون التمييز، نص المصحف، ومرجعه تحته.
class _QuoteBlock extends StatelessWidget {
  const _QuoteBlock({required this.quote, this.reference});

  final String quote;
  final String? reference;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsetsDirectional.only(start: 14, top: 2, bottom: 2),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: palette.accent, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            quote,
            style: AppTextStyles.quran.copyWith(
              color: palette.textPrimary,
              fontSize: 19,
              height: 1.9,
            ),
          ),
          if (reference != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              reference!,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
