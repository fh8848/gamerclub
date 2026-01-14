import 'dart:convert';

import 'package:http/http.dart' as http;

/// 使用 RAWG API 获取游戏数据
/// 文档: https://rawg.io/apidocs （需要你自己去官网申请一个 API Key）
class RawgApiClient {
  RawgApiClient({required this.apiKey});

  final String apiKey;

  static const String _baseUrl = 'https://api.rawg.io/api';

  Future<List<GameSummary>> fetchPopularGames({int page = 1}) async {
    final uri = Uri.parse(
      '$_baseUrl/games?page=$page&page_size=20&ordering=-rating&key=$apiKey',
    );

    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('加载热门游戏失败: ${resp.statusCode}');
    }

    final data = json.decode(resp.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>? ?? [];
    return results
        .map((e) => GameSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<GameSummary>> searchGames(String query, {int page = 1}) async {
    final uri = Uri.parse(
      '$_baseUrl/games?search=$query&page=$page&page_size=20&key=$apiKey',
    );

    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('搜索游戏失败: ${resp.statusCode}');
    }

    final data = json.decode(resp.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>? ?? [];
    return results
        .map((e) => GameSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class GameSummary {
  GameSummary({
    required this.id,
    required this.name,
    required this.rating,
    required this.backgroundImage,
    required this.genres,
    required this.released,
  });

  final int id;
  final String name;
  final double rating;
  final String? backgroundImage;
  final List<String> genres;
  final String? released;

  factory GameSummary.fromJson(Map<String, dynamic> json) {
    return GameSummary(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      backgroundImage: json['background_image'] as String?,
      released: json['released'] as String?,
      genres: (json['genres'] as List<dynamic>? ?? [])
          .map((e) => (e as Map<String, dynamic>)['name'] as String? ?? '')
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }
}
