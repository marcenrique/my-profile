import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/shelf.dart';

const omdbKey = String.fromEnvironment('OMDB_KEY');
const sanityProjectId = String.fromEnvironment('SANITY_PROJECT_ID');
const sanityDataset = String.fromEnvironment(
  'SANITY_DATASET',
  defaultValue: 'production',
);

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

String? openLibraryCover(int? id, {String size = 'M'}) {
  if (id == null || id <= 0) return null;
  return Uri.https('covers.openlibrary.org', '/b/id/$id-$size.jpg', {
    'default': 'false',
  }).toString();
}

class OpenLibraryApi {
  const OpenLibraryApi();

  Future<List<Book>> search(String query) async {
    final json = await _getJson(
      Uri.https('openlibrary.org', '/search.json', {
        'q': query,
        'fields': 'key,title,author_name,first_publish_year,cover_i',
        'limit': '20',
      }),
      'Open Library',
    );
    return (json['docs'] as List)
        .cast<Map<String, dynamic>>()
        .map(Book.fromJson)
        .toList();
  }

  Future<PickDetails> details(String id) async {
    final json = await _getJson(
      Uri(
        scheme: 'https',
        host: 'openlibrary.org',
        pathSegments: ['works', '$id.json'],
      ),
      'Open Library',
    );
    final summary = switch (json['description']) {
      final String text when text.trim().isNotEmpty => text,
      {'value': final String text} when text.trim().isNotEmpty => text,
      _ => 'No description yet.',
    };
    final date = json['first_publish_date']?.toString();
    final year = date == null
        ? null
        : RegExp(r'\b\d{4}\b').firstMatch(date)?.group(0);
    final covers = (json['covers'] as List? ?? const []).whereType<int>();
    return PickDetails(
      title: json['title'] as String,
      summary: summary,
      year: year,
      image: openLibraryCover(
        covers.where((id) => id > 0).firstOrNull,
        size: 'L',
      ),
    );
  }
}

class OmdbApi {
  const OmdbApi(this.key);

  final String key;

  Future<List<Movie>> search(String query) async {
    final json = await _request({'s': query, 'type': 'movie'});
    final error = _error(json);
    if (error == 'Movie not found!') return const [];
    if (error != null) throw ApiException(error);
    return (json['Search'] as List)
        .cast<Map<String, dynamic>>()
        .map(Movie.fromJson)
        .toList();
  }

  Future<PickDetails> details(String id) async {
    final json = await _request({'i': id, 'plot': 'short'});
    final error = _error(json);
    if (error != null) throw ApiException(error);
    final movie = Movie.fromJson(json);
    return PickDetails(
      title: movie.title,
      summary: omdbText(json['Plot']) ?? 'No plot summary yet.',
      image: movie.poster,
      year: movie.year,
    );
  }

  String? _error(Map<String, dynamic> json) => json['Response'] == 'False'
      ? json['Error'] as String? ?? 'OMDb error.'
      : null;

  Future<Map<String, dynamic>> _request(Map<String, String> parameters) {
    if (key.isEmpty) {
      throw const ApiException('Set OMDB_KEY to load movie details.');
    }
    return _getJson(
      Uri.https('www.omdbapi.com', '/', {'apikey': key, ...parameters}),
      'OMDb',
      readUnauthorizedBody: true,
    );
  }
}

abstract interface class PickSource {
  Future<List<Pick>> fetchPicks();
}

class SanityPickSource implements PickSource {
  const SanityPickSource(this.projectId, {this.dataset = 'production'});

  final String projectId;
  final String dataset;

  @override
  Future<List<Pick>> fetchPicks() async {
    if (projectId.isEmpty) {
      throw const ApiException(
        'Set SANITY_PROJECT_ID to load picks from Sanity.',
      );
    }

    const query =
        '*[_type == "pick"] | order(title asc) {title, kind, externalId, note}';
    final json = await _getJson(
      Uri.https(
        '$projectId.apicdn.sanity.io',
        '/v2025-07-11/data/query/$dataset',
        {'query': query},
      ),
      'Sanity',
    );
    return (json['result'] as List)
        .cast<Map<String, dynamic>>()
        .map(Pick.fromJson)
        .toList();
  }
}

Future<Map<String, dynamic>> _getJson(
  Uri uri,
  String service, {
  bool readUnauthorizedBody = false,
}) async {
  final http.Response response;
  try {
    response = await http.get(uri).timeout(const Duration(seconds: 12));
  } on TimeoutException {
    throw ApiException('$service took too long to respond.');
  } on http.ClientException {
    throw ApiException('Could not connect to $service.');
  }
  if (response.statusCode != 200 &&
      !(readUnauthorizedBody && response.statusCode == 401)) {
    throw ApiException('$service returned HTTP ${response.statusCode}.');
  }
  return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
}
