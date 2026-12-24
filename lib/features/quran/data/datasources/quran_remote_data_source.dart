import 'package:noor/core/constants/api_endpoints.dart';
import 'package:noor/core/network/api_client.dart';
import 'package:noor/features/quran/data/models/reciter_model.dart';
import 'package:noor/features/quran/domain/entities/ayah.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';

/// قراءة القرّاء ونص السور من الخدمات العامة.
class QuranRemoteDataSource {
  const QuranRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Reciter>> fetchReciters() async {
    final dynamic response =
        await _apiClient.getJson(ApiEndpoints.reciters());
    if (response is! Map<String, dynamic>) {
      throw const ApiException('تعذّر تحميل قائمة القرّاء.');
    }
    return ReciterModel.fromMp3Quran(response);
  }

  Future<List<Ayah>> fetchSurahAyahs(int surahNumber) async {
    final dynamic response =
        await _apiClient.getJson(ApiEndpoints.surahText(surahNumber));
    final Map<String, dynamic>? data =
        (response as Map<String, dynamic>?)?['data'] as Map<String, dynamic>?;
    final List<dynamic> ayahs = (data?['ayahs'] as List<dynamic>?) ?? <dynamic>[];

    return ayahs.whereType<Map<String, dynamic>>().map((Map<String, dynamic> item) {
      final String text = (item['text'] ?? '').toString();
      return Ayah(
        number: (item['numberInSurah'] as num?)?.toInt() ?? 0,
        text: text.replaceAll('\uFEFF', '').trim(),
      );
    }).toList(growable: false);
  }
}
