import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/app_background.dart';

/// صفحة المصادر: كل كتاب وطبعة استُخدمت في السيرة والقصص، وأي البطاقات منها.
class SourcesPage extends StatelessWidget {
  const SourcesPage({super.key});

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
                'المصادر',
                style: AppTextStyles.heading.copyWith(
                  color: palette.textPrimary,
                  fontSize: 26,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'الكتب والطبعات التي نقلت منها السيرة والقصص',
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Container(height: 1, color: palette.hairline),
              const SizedBox(height: 8),
              _SourceEntry(
                title: 'سيرة ابن هشام',
                detail:
                    'تحقيق مصطفى السقا وإخوانه، دار إحياء التراث العربي. '
                    'كل بطاقة من بطاقات السيرة تذكر الجزء والصفحة، والنص منقول '
                    'من نص هذه الطبعة.',
                usedFor: 'بطاقات السيرة النبوية، ست عشرة بطاقة',
                palette: palette,
              ),
              Container(height: 1, color: palette.hairline),
              _SourceEntry(
                title: 'القرآن الكريم بالرسم العثماني',
                detail:
                    'نص المصحف بالرسم العثماني، وهو الأصل الذي تُبنى عليه بطاقات القصص، '
                    'مع ذكر السورة وأرقام الآيات على كل بطاقة.',
                usedFor: 'الآيات في بطاقات القصص، تسع بطاقات',
                palette: palette,
              ),
              Container(height: 1, color: palette.hairline),
              _SourceEntry(
                title: 'تفسير ابن كثير',
                detail:
                    'مرجع الشرح والتعليق على الآيات، تُكتب منه خلاصة القصة بكلمات التطبيق '
                    'ولا يُنقل منه نص حرفي.',
                usedFor: 'شرح بطاقات القصص',
                palette: palette,
              ),
              Container(height: 1, color: palette.hairline),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceEntry extends StatelessWidget {
  const _SourceEntry({
    required this.title,
    required this.detail,
    required this.usedFor,
    required this.palette,
  });

  final String title;
  final String detail;
  final String usedFor;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: AppTextStyles.titleMedium.copyWith(
              color: palette.textPrimary,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: AppTextStyles.bodySecondary.copyWith(
              color: palette.textSecondary,
              fontSize: 13.5,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            usedFor,
            style: AppTextStyles.caption.copyWith(
              color: palette.accent,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
