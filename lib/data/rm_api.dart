import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/character.dart';

class ApiPageResult {
  final List<Character> results;
  final int totalPages;
  final bool hasNext;
  final bool notFound;

  ApiPageResult({
    required this.results,
    required this.totalPages,
    required this.hasNext,
    required this.notFound,
  });

  factory ApiPageResult.notFound() => ApiPageResult(
        results: const [],
        totalPages: 0,
        hasNext: false,
        notFound: true,
      );
}

class RmApi {
  static const _base = 'https://rickandmortyapi.com/api';

  Future<ApiPageResult> fetchCharactersPage({
    required int page,
    String nameFilter = '',
  }) async {
    final qp = <String, String>{
      'page': '$page',
    };
    final name = nameFilter.trim();
    if (name.isNotEmpty) qp['name'] = name;

    final uri = Uri.parse('$_base/character').replace(queryParameters: qp);
    final r = await http.get(uri);

    // API отдаёт 404 если по фильтру ничего не найдено
    if (r.statusCode == 404) return ApiPageResult.notFound();

    if (r.statusCode != 200) {
      throw Exception('HTTP ${r.statusCode}');
    }

    final json = jsonDecode(r.body) as Map<String, dynamic>;
    final info = (json['info'] as Map).cast<String, dynamic>();
    final results = (json['results'] as List)
        .cast<Map>()
        .map((e) => Character.fromJson(e.cast<String, dynamic>()))
        .toList();

    final totalPages = (info['pages'] as num).toInt();
    final hasNext = info['next'] != null;

    return ApiPageResult(
      results: results,
      totalPages: totalPages,
      hasNext: hasNext,
      notFound: false,
    );
  }
}
