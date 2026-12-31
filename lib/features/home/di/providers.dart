import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hacker_news/features/home/data/datasources/hackernews_api.dart';
import 'package:hacker_news/features/home/data/repositories/hackernews_repo.dart';
import 'package:hacker_news/features/home/domain/services/reader_preferences.dart';
import 'package:hacker_news/features/home/domain/use_cases/get_top_storiy_ids_use_case.dart';
import 'package:hacker_news/features/home/domain/use_cases/load_story_use_case.dart';
import 'package:hacker_news/features/home/domain/use_cases/show_story_use_case.dart';
import 'package:hacker_news/features/home/ui/blocs/top_stories/top_stories_cubit.dart';
import 'package:http/http.dart' as http;

// MARK: Datasources

final _httpClientProvider = Provider((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final _hackernewsApiProvider = Provider(
  (ref) => HackernewsApi(client: ref.watch(_httpClientProvider)),
);

// MARK: Repositories

final hackerNewsRepoProvider = Provider(
  (ref) => HackernewsRepo(api: ref.watch(_hackernewsApiProvider)),
);

final readerPreferencesProvider = Provider((ref) => ReaderPreferences());

// MARK: Use cases

final loadTopStoriesUseCaseProvider = Provider(
  (ref) => LoadStoryUseCase(newsRepo: ref.watch(hackerNewsRepoProvider)),
);

final getTopStoryIdsUseCaseProvider = Provider(
  (ref) => GetTopStoriyIdsUseCase(newsRepo: ref.watch(hackerNewsRepoProvider)),
);

final showStoryUseCaseProvider = Provider((ref) => ShowStoryUseCase());

// MARK: Blocs

final topStoriesCubitProvider = Provider.autoDispose((ref) {
  final cubit = TopStoriesCubit(
    getTopStoriyIdsUseCase: ref.watch(getTopStoryIdsUseCaseProvider),
    loadStoryUseCase: ref.watch(loadTopStoriesUseCaseProvider),
  );
  ref.onDispose(() => unawaited(cubit.close()));
  return cubit;
});
