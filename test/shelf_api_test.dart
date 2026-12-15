import 'dart:convert';

import 'package:alejandro_unit8_exercise/data/shelf_api.dart';
import 'package:alejandro_unit8_exercise/models/shelf.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object data) => http.Response(jsonEncode(data), 200);

void main() {
  test(
    'Open Library handles missing fields and both description formats',
    () async {
      final id = 'OL27482W';
      var description = <String, String>{'value': 'A long journey.'};
      await http.runWithClient(
        () async {
          final books = await const OpenLibraryApi().search('the hobbit');
          expect(books.single.workId, id);
          expect(books.single.authors, isEmpty);
          expect(books.single.coverId, isNull);

          final details = await const OpenLibraryApi().details(id);
          expect(details.summary, 'A long journey.');
          expect(details.year, '1937');
          expect(details.image, contains('42-L.jpg'));
          description = {};
          expect(
            (await const OpenLibraryApi().details(id)).summary,
            'A journey.',
          );
        },
        () => MockClient((request) async {
          if (request.url.path == '/search.json') {
            expect(request.url.queryParameters['q'], 'the hobbit');
            return _json({
              'docs': [
                {'key': '/works/$id', 'title': 'The Hobbit'},
              ],
            });
          }
          expect(request.url.path, '/works/$id.json');
          return _json({
            'title': 'The Hobbit',
            'description': description.isEmpty ? 'A journey.' : description,
            'first_publish_date': 'September 21, 1937',
            'covers': [-1, 42],
          });
        }),
      );
    },
  );

  test(
    'OMDb distinguishes no results from API errors and missing posters',
    () async {
      final api = OmdbApi('test-key');
      await http.runWithClient(
        () async {
          expect(await api.search('missing'), isEmpty);
          await expectLater(
            api.search('wrong key'),
            throwsA(isA<ApiException>()),
          );
          final movie = (await api.search('Interstellar')).single;
          expect(movie.imdbId, 'tt0816692');
          expect(movie.poster, isNull);
          final details = await api.details(movie.imdbId);
          expect(details.summary, 'A space journey.');
          expect(details.year, '2014');
        },
        () => MockClient((request) async {
          final params = request.url.queryParameters;
          if (params['s'] == 'missing') {
            return _json({'Response': 'False', 'Error': 'Movie not found!'});
          }
          if (params['s'] == 'wrong key') {
            return _json({'Response': 'False', 'Error': 'Invalid API key!'});
          }
          const movie = {
            'Title': 'Interstellar',
            'Year': '2014',
            'imdbID': 'tt0816692',
            'Poster': 'N/A',
          };
          if (params['i'] != null) {
            expect(params['i'], 'tt0816692');
            expect(params['plot'], 'short');
            return _json({
              ...movie,
              'Response': 'True',
              'Plot': 'A space journey.',
            });
          }
          return _json({
            'Response': 'True',
            'Search': [movie],
          });
        }),
      );
    },
  );

  test('Sanity fetches and reapplies published pick updates', () async {
    var note = 'First note';
    final source = SanityPickSource('test-project');
    await http.runWithClient(
      () async {
        final picks = await source.fetchPicks();
        expect(picks.map((pick) => pick.kind), [PickKind.book, PickKind.movie]);
        expect(picks.first.note, 'First note');
        note = 'Updated note';
        expect((await source.fetchPicks()).first.note, 'Updated note');
      },
      () => MockClient((request) async {
        expect(request.url.host, 'test-project.apicdn.sanity.io');
        expect(request.url.path, '/v2025-07-11/data/query/production');
        expect(
          request.url.queryParameters['query'],
          contains('*[_type == "pick"]'),
        );
        return _json({
          'result': [
            {
              'title': 'The Hobbit',
              'kind': 'book',
              'externalId': 'OL27482W',
              'note': note,
            },
            {
              'title': 'Interstellar',
              'kind': 'movie',
              'externalId': 'tt0816692',
              'note': 'A great film.',
            },
          ],
        });
      }),
    );
  });
}
