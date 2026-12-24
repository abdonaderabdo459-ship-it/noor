# Sourcing notes (seerah + stories)

Approved shape (parent, 07:19): one quote per card, المصدر line at the bottom of every
card, plus a المصادر screen listing every book and edition. Stories keep the verses as
the spine; trim a passage that runs past about five lines to two or three verses.

## How to get the Ibn Hisham text with a page number

`https://hadits.net/ar/sirah/books/ibn-hisham/<id>`

For volume 1: `id = printed page + 23` (verified: id 262 -> "1/239" = ابتداء تنزيل القرآن;
id 210 -> "1/187" = تزويج خديجة; id 181 -> "1/158" = موت عبد الله; id 191 -> "1/168" =
وفاة آمنة). Volume 2 offset: not yet derived, compute from one known page before use.

The page body carries inline page markers like `1/187` at the start of a paragraph, so the
printed page of the passage being quoted is read off the text itself, not guessed.

Beware: some ids are missing (CRAWL_NOT_FOUND). If an id fails, step +-1 until the chapter
title matches the index entry. Do not substitute a different edition.

Citations use: السيرة النبوية لابن هشام، تحقيق مصطفى السقا، ج<vol> ص<page>، <chapter title>.
The digital text is a transcription of the printed السقا edition; the citation names the
printed edition and the volume/page, which is what the المصدر line and المصادر screen show.

## Chapter and page map (from the book index, ت السقا)

| Event | Chapter | Vol/Page | hadits id |
|---|---|---|---|
| المولد الشريف | 41 ولادة رسول الله ورضاعته | 1:158-167 | 181 |
| النشأة والصبا | 42-44 وفاة آمنة / كفالة أبي طالب | 1:168, 1:179 | 191, 202 |
| زواجه بخديجة | 47 حديث تزويج خديجة | 1:187-192 | 210 |
| نزول الوحي (done) | 56 ابتداء تنزيل القرآن | 1:239-240 | 262 |
| الدعوة السرّية | 58 ابتداء فرض الصلاة / 61 إسلام أبي بكر | 1:243, 1:249 | 266, 272 |
| الجهر بالدعوة | 63 مباداة قريش | 1:262-269 | 285 |
| الهجرة إلى الحبشة | 72 الهجرة الأولى إلى الحبشة | 1:321-332 | 344 |
| الإسراء والمعراج | 91 الإسراء والمعراج | 1:396-403 | 419 |
| بيعتا العقبة | 100 العقبة الأولى / 102 العقبة الثانية | 1:431, 1:438 | 454, 461 |
| الهجرة إلى المدينة | 110 هجرة الرسول | 1:480-504 | 503 |
| غزوة بدر | 135 بدر الكبرى | 1:606-607 | 629 |
| غزوة أحد | 157 غزوة أحد | 2:60-105 | vol2 offset TBD |
| صلح الحديبية | 177 الحديبية | 2:308-315 | vol2 offset TBD |
| فتح مكة | 192 فتح مكة | 2:389-427 | vol2 offset TBD |
| حجة الوداع | 228 حجة الوداع | 2:601-602 | vol2 offset TBD |
| الوفاة | 257 تمريض رسول الله في بيت عائشة | 2:642-656 | vol2 offset TBD |

## Stories

Every one of the nine is in the Quran, so the verses are the spine and Ibn Kathir is the
commentary, cited not quoted.

| Story | Verses |
|---|---|
| أصحاب الكهف (done) | الكهف ٩-١٠ |
| يوسف | يوسف ٧-١٠ |
| موسى وفرعون | القصص ٣-٦ |
| داود وجالوت | البقرة ٢٤٦-٢٤٩ |
| مريم | مريم ١٦-٢١ |
| أصحاب الفيل | الفيل ١-٥ |
| قارون | القصص ٧٦-٧٩ |
| سليمان | النمل ١٥-١٩ |
| لقمان | لقمان ١٢-١٥ |

Quran text: `https://api.alquran.cloud/v1/surah/<n>/quran-uthmani`.

## Ayah reference format (parent's correction, 07:19)

Never put a dash between two Arabic-Indic numbers. Use:
- pair: `سورة الكهف، الآيتان ٩ و١٠`
- run: `سورة الكهف، الآيات من ٩ إلى ١٢`
Check the rendered order on the actual PNG before calling it done.

## Per-card المصدر lines

- Seerah: `السيرة النبوية لابن هشام، تحقيق مصطفى السقا، ج١ ص٢٣٩`
- Story: `القرآن الكريم بالرسم العثماني · الشرح بتفسير ابن كثير، سورة الكهف`

## Status (updated)

All 16 seerah cards are sourced from ONE edition: سيرة ابن هشام، تحقيق مصطفى السقا وإخوانه،
دار إحياء التراث العربي. The طه عبد الرءوف edition is dropped.

Source line format on every card:
`سيرة ابن هشام، تحقيق مصطفى السقا وإخوانه، دار إحياء التراث العربي، ج<vol> ص<page>`

### The four pages the hadits.net mirror is missing, taken from the scan

archive.org item `093Pdf065` serves page images at
`https://archive.org/download/093Pdf065/page/n<index>.jpg`.
Volume 1: `index = printed page + 69` (verified on printed ١٨١, ٢٣٦, ٦٠٦).
Volume 2 offset: NOT established (two probes disagreed: ٦٥٠ and ٥٠٦). Fix before using the scan for volume 2.

RULE, after a checker caught me breaking it: a quote is either the whole passage as printed,
or the card says مختصر. Never an unmarked ellipsis inside quotation marks. If a line is hard
to read on the scan, zoom and read it, or say so - do not paper over it with "…".

Transcribed by reading the page image (no OCR), full salawat as printed:
- نزول الوحي - ج١ ص٢٣٦–٢٣٧ (n305, n306), the حراء passage in full including the threefold
  اقرأ / ما أقرأ / فغتني repetition, ending on the اقرأ verses. Verified by the checker.
- المولد الشريف - ج١ ص١٥٨, the birth line (يوم الاثنين، لاثنتي عشرة ليلة خلت من ربيع الأول، عام الفيل).
- الهجرة إلى الحبشة - ج١ ص٣٢١, the passage pointing the Muslims to أرض الحبشة.
- غزوة بدر الكبرى - ج١ ص٦٠٦, عير أبي سفيان.

Still to compare word for word against hadits.net neighbouring pages: birth, الحبشة, بدر
(نزول الوحي compared on the opening and the اقرأ verses).

### Pending: word-by-word sweep
Two words already corrected against the print (checker): card ١٨٧ زَوَّجَ not تَزَوَّجَ;
card ٢٦٢ يُبَادِئَ not يُبَادِي. The other fourteen seerah cards have NOT yet been swept
word by word against the printed pages. Do that with the page image open for each card,
and fix any word where the data and the print disagree - the print wins.

### Remaining work
1. The 8 stories: verses as spine, worded ayah refs, Ibn Kathir as reference.
2. المصادر screen: every book and edition used, with which cards use which.
3. Play-readiness list (a-e) from main: release keystore, icon candidates, mic disclosure,
   exact-alarm fallback, manifest audit.
