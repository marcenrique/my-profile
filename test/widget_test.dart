import 'dart:convert';

import 'package:alejandro_unit8_exercise/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('Profile screen shows personal information and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const ProfileApp());
    await tester.pumpAndSettle();
    expect(find.text('Personal Information'), findsOneWidget);
    expect(find.text('My Biography'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('My Pet'), findsOneWidget);
  });

  testWidgets('Shelf reads picks and waits 500 ms to search books', (
    tester,
  ) async {
    var searches = 0;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(const ProfileApp());
        await tester.tap(find.text('Shelf'));
        await tester.pumpAndSettle();
        expect(find.text('My Shelf'), findsOneWidget);
        expect(
          find.text('Set SANITY_PROJECT_ID to load picks from Sanity.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Books'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'ho');
        await tester.pump(const Duration(milliseconds: 500));
        expect(searches, 0);
        await tester.enterText(find.byType(TextField), 'hob');
        await tester.pump(const Duration(milliseconds: 250));
        await tester.enterText(find.byType(TextField), 'hobbit');
        await tester.pump(const Duration(milliseconds: 499));
        expect(searches, 0);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpAndSettle();
        expect(searches, 1);
        expect(find.text('The Hobbit'), findsOneWidget);
        expect(find.byTooltip('Copy ID'), findsOneWidget);
      },
      () => MockClient((request) async {
        if (request.url.path.contains('/data/query/')) {
          return http.Response('{"result":[]}', 200);
        }
        expect(request.url.queryParameters['q'], 'hobbit');
        searches++;
        return http.Response(
          jsonEncode({
            'docs': [
              {'key': '/works/OL27482W', 'title': 'The Hobbit'},
            ],
          }),
          200,
        );
      }),
    );
  });
}
