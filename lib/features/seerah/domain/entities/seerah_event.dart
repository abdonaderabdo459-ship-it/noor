import 'package:flutter/foundation.dart';

/// محطة في السيرة النبوية.
@immutable
class SeerahEvent {
  const SeerahEvent({
    required this.id,
    required this.title,
    required this.period,
    required this.summary,
    this.quote,
    this.quoteSections,
    this.source,
  });

  final String id;
  final String title;
  final String period;
  final String summary;

  /// نصّ منقول حرفيًا من المصدر، إن وُجد.
  final String? quote;

  /// مقطع منقول تحته عنوان من الطبعة نفسها (مثل عناوين ابن هشام الفرعية).
  final List<QuoteSection>? quoteSections;

  /// المرجع: الكتاب والطبعة والجزء والصفحة.
  final String? source;

  factory SeerahEvent.fromJson(Map<String, dynamic> json) => SeerahEvent(
        id: json['id'] as String,
        title: json['title'] as String,
        period: json['period'] as String,
        summary: json['summary'] as String,
        quote: json['quote'] as String?,
        quoteSections: (json['quoteSections'] as List<dynamic>?)
            ?.map((dynamic e) =>
                QuoteSection.fromJson(e as Map<String, dynamic>))
            .toList(),
        source: json['source'] as String?,
      );
}

/// قصة إسلامية من القرآن.
@immutable
class IslamicStory {
  const IslamicStory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.body,
    this.quote,
    this.quoteRef,
    this.source,
  });

  final String id;
  final String title;
  final String subtitle;
  final String body;
  final String? quote;
  final String? quoteRef;
  final String? source;

  factory IslamicStory.fromJson(Map<String, dynamic> json) => IslamicStory(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        body: json['body'] as String,
        quote: json['quote'] as String?,
        quoteRef: json['quote_ref'] as String?,
        source: json['source'] as String?,
      );
}

/// مقطع منقول مع عنوانه الفرعي كما في الطبعة: العنوان خارج علامات الاقتباس.
@immutable
class QuoteSection {
  const QuoteSection({this.heading, required this.text});

  /// عنوان فرعي من الطبعة، أو null لمقطع يتبع ما قبله.
  final String? heading;
  final String text;

  factory QuoteSection.fromJson(Map<String, dynamic> json) => QuoteSection(
        heading: json['heading'] as String?,
        text: json['text'] as String,
      );
}
