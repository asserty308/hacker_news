import 'dart:async';
import 'dart:convert';

import 'package:hacker_news/core/common/utils/web_util.dart';
import 'package:http/http.dart' as http;

const kHackerNewsHost = 'hacker-news.firebaseio.com';
const kHackerNewsRequestTimeout = Duration(seconds: 10);
const kHackerNewsRetryDelay = Duration(milliseconds: 300);
const kHackerNewsMaxAttempts = 3;

class HackernewsApi({
  required final http.Client client,
  final Duration timeout = kHackerNewsRequestTimeout,
  final Duration retryDelay = kHackerNewsRetryDelay,
}) {
  Future<Object?> _getEndpoint(
    String endpoint, {
    bool allowMissing = false,
  }) async {
    final uri = Uri.https(kHackerNewsHost, '/v0/$endpoint.json');
    for (var attempt = 1; ; attempt++) {
      try {
        final response = await client.get(uri).timeout(timeout);
        if (allowMissing && response.statusCode == 404) return null;
        if (response.statusCode == 200) return jsonDecode(response.body);
        if (attempt == kHackerNewsMaxAttempts ||
            (response.statusCode != 429 && response.statusCode < 500)) {
          throw HackernewsApiException(response.statusCode);
        }
      } on TimeoutException {
        if (attempt == kHackerNewsMaxAttempts) rethrow;
      } on http.ClientException {
        if (attempt == kHackerNewsMaxAttempts) rethrow;
      }
      await Future<void>.delayed(retryDelay * attempt);
    }
  }

  /// Returns the IDs of the current top stories in ranked order.
  Future<List<int>> getTopstories() async =>
      List<int>.from(await _getEndpoint('topstories') as List);

  /// The latest item ID.
  Future<int> getMaxItem() async => await _getEndpoint('maxitem') as int;

  /// Returns null if the item is no longer available.
  Future<JSONObject?> getItem(int id) async =>
      await _getEndpoint('item/$id', allowMissing: true) as JSONObject?;
}

class const HackernewsApiException(final int statusCode) implements Exception {
  @override
  String toString() => 'Hacker News HTTP error ($statusCode)';
}
