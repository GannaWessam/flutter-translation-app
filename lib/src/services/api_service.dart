import 'dart:async';
import 'package:dio/dio.dart';
import 'package:dartx/dartx.dart';

class ApiService {
  ApiService() {
    _dio.options = BaseOptions(
      baseUrl: 'https://api.mymemory.translated.net',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    );
  }

  final Dio _dio = Dio();
  final Map<String, String> _inMemoryCache = {};
  Timer? _debounce;

  String _cacheKey(String q, String from, String to) =>
      '${from.trim().toLowerCase()}|${to.trim().toLowerCase()}|${q.trim().toLowerCase()}';

  Future<String> translate({
    required String query,
    required String from,
    required String to,
  }) async {
    final key = _cacheKey(query, from, to);
    final cached = _inMemoryCache[key]; //lw elkey da m7ttlo value abl keda bagebha
    if (cached != null) return cached;

    // debounced : b3ml delay 3lshan makhodsh elkelma w hwa lesa bykmel
    final completer = Completer<String>(); //Completer هو كأنك بتخلق Future بإيدك، وانتِ اللي بتتحكّمي إمتى “يكمّل” أو “يرجع نتيجة”.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () async {
      try {
        final resp = await _dio.get('/get', queryParameters: {
          'q': query,
          'langpair': '$from|$to',
        });
        final data = resp.data as Map<String, dynamic>;
        final translated =
            (data['responseData']?['translatedText'] as String?) ?? '';
        if (translated.isNotEmpty) {
          _inMemoryCache[key] = translated;
          completer.complete(translated);
        } else {
          completer.complete('');
        }
      } catch (e) {
        completer.completeError(e);
      }
    });
    return completer.future;
  }

  List<String> extractMatches(dynamic json) {
    final matches = (json['matches'] as List?)
            ?.map((e) => (e as Map<String, dynamic>)['translation'] as String?)
            .whereNotNull()
            .toList() ??
        <String>[];
    return matches.distinct().toList();
  }

  Future<({String translatedText, List<String> matches})> getTranslationWithMatches({
    required String query,
    required String from,
    required String to,
  }) async {
    final key = _cacheKey(query, from, to);
    final cachedText = _inMemoryCache[key];
    final resp = await _dio.get('/get', queryParameters: {
      'q': query,
      'langpair': '$from|$to',
    });
    final data = resp.data as Map<String, dynamic>;
    final translated = (data['responseData']?['translatedText'] as String?) ?? '';
    if (translated.isNotEmpty) {
      _inMemoryCache[key] = translated;
    } else if (cachedText != null) {
      // fall back to cached if API empty
      return (translatedText: cachedText, matches: extractMatches(data));
    }
    return (translatedText: translated, matches: extractMatches(data));
  }
}

