import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/domain/use_cases/get_top_storiy_ids_use_case.dart';
import 'package:hacker_news/features/home/domain/use_cases/load_story_use_case.dart';
import 'package:mockito/mockito.dart';

class MockGetIds() extends Mock implements GetTopStoriyIdsUseCase {
  @override
  Future<List<int>> execute() => super.noSuchMethod(
    Invocation.method(#execute, []),
    returnValue: Future.value(<int>[]),
  ) as Future<List<int>>;
}

class MockLoadStory() extends Mock implements LoadStoryUseCase {
  @override
  Future<ItemModel?> execute(int? id) => super.noSuchMethod(
    Invocation.method(#execute, [id]),
    returnValue: Future<ItemModel?>.value(),
  ) as Future<ItemModel?>;
}

ItemModel story(int id) => ItemModel(
  id: id,
  type: 'story',
  by: 'author',
  time: 0,
  url: null,
  score: 1,
  title: 'Story $id',
);
