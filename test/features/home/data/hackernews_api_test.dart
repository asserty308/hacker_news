import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/home/data/datasources/hackernews_api.dart';
import 'package:hacker_news/features/home/data/repositories/hackernews_repo.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, Object> storyJson(int id) => {
  'id': id,
  'type': 'story',
  'by': 'author',
  'time': 100,
  'score': 1,
  'title': 'Story $id',
};

void main() {
  HackernewsApi apiFor(
    http.Client client, {
    Duration timeout = kHackerNewsRequestTimeout,
  }) => HackernewsApi(
    client: client,
    timeout: timeout,
    retryDelay: Duration.zero,
  );

  group('HackernewsApi', () {
    test('requests ranked IDs and item endpoints', () async {
      final requests = <Uri>[];
      final api = apiFor(
        MockClient((request) async {
          requests.add(request.url);
          return http.Response(
            request.url.path.endsWith('topstories.json')
                ? '[3,1]'
                : jsonEncode(storyJson(3)),
            200,
          );
        }),
      );
      expect(await api.getTopstories(), [3, 1]);
      expect(await api.getItem(3), storyJson(3));
      expect(requests.map((url) => url.toString()), [
        'https://hacker-news.firebaseio.com/v0/topstories.json',
        'https://hacker-news.firebaseio.com/v0/item/3.json',
      ]);
    });

    test(
      'retries transient errors and reports permanent status errors',
      () async {
        var calls = 0;
        final api = apiFor(
          MockClient(
            (_) async => ++calls < 3
                ? http.Response('busy', 503)
                : http.Response('[1]', 200),
          ),
        );
        expect(await api.getTopstories(), [1]);
        expect(calls, 3);
        calls = 0;
        final forbidden = apiFor(
          MockClient((_) async {
            calls++;
            return http.Response('forbidden', 403);
          }),
        );
        await expectLater(
          forbidden.getTopstories(),
          throwsA(
            isA<HackernewsApiException>().having(
              (e) => e.statusCode,
              'status',
              403,
            ),
          ),
        );
        expect(calls, 1);
      },
    );

    test('times out and limits retries', () async {
      var calls = 0;
      final never = Completer<http.Response>();
      final api = apiFor(
        MockClient((_) {
          calls++;
          return never.future;
        }),
        timeout: const Duration(milliseconds: 5),
      );
      await expectLater(api.getTopstories(), throwsA(isA<TimeoutException>()));
      expect(calls, kHackerNewsMaxAttempts);
      never.complete(http.Response('[]', 200));
    });

    test('handles null and missing items', () async {
      final api = apiFor(
        MockClient(
          (request) async => request.url.path.endsWith('/1.json')
              ? http.Response('null', 200)
              : http.Response('', 404),
        ),
      );
      expect(await api.getItem(1), isNull);
      expect(await api.getItem(2), isNull);
    });
  });

  group('HackernewsRepo', () {
    test('skips unavailable, dead, deleted and invalid stories', () async {
      final repo = HackernewsRepo(
        api: apiFor(
          MockClient((request) async {
            final id = int.parse(
              request.url.pathSegments.last.split('.').first,
            );
            final json = switch (id) {
              1 => null,
              2 => {...storyJson(id), 'dead': true},
              3 => {...storyJson(id), 'deleted': true},
              4 => {'id': id},
              _ => storyJson(id),
            };
            return http.Response(jsonEncode(json), 200);
          }),
        ),
      );
      for (var id = 1; id <= 4; id++) {
        expect(await repo.getItem(id), isNull);
      }
      expect((await repo.getItem(5))?.id, 5);
    });

    test(
      'deduplicates in-flight requests and caches successful items',
      () async {
        var calls = 0;
        final pending = Completer<http.Response>();
        final api = apiFor(
          MockClient((_) {
            calls++;
            return pending.future;
          }),
        );
        final repo = HackernewsRepo(api: api);
        final first = repo.getItem(1);
        final second = repo.getItem(1);
        pending.complete(http.Response(jsonEncode(storyJson(1)), 200));
        expect(await first, same(await second));
        expect(await repo.getItem(1), same(await first));
        expect(calls, 1);
      },
    );

    test(
      'expired cache entries and failed requests are fetched again',
      () async {
        var calls = 0;
        final api = apiFor(
          MockClient((_) async {
            calls++;
            return calls == 1
                ? http.Response('error', 403)
                : http.Response(jsonEncode(storyJson(1)), 200);
          }),
        );
        final repo = HackernewsRepo(api: api, cacheLifetime: Duration.zero);
        await expectLater(
          repo.getItem(1),
          throwsA(isA<HackernewsApiException>()),
        );
        expect((await repo.getItem(1))?.id, 1);
        expect((await repo.getItem(1))?.id, 1);
        expect(calls, 3);
      },
    );
  });
}
