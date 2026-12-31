import 'package:hacker_news/core/common/utils/web_util.dart';
import 'package:hacker_news/features/home/data/datasources/hackernews_api.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';

const kStoryCacheLifetime = Duration(minutes: 5);
const kStoryCacheCapacity = 500;

class HackernewsRepo({
  required final HackernewsApi api,
  final Duration cacheLifetime = kStoryCacheLifetime,
}) {
  final _cache = <int, ({ItemModel story, DateTime expiresAt})>{};
  final _inFlight = <int, Future<ItemModel?>>{};

  Future<List<int>> getTopstories() => api.getTopstories();

  Future<ItemModel?> getItem(int id) async {
    final cached = _cache.remove(id);
    if (cached != null && DateTime.now().isBefore(cached.expiresAt)) {
      _cache[id] = cached;
      return cached.story;
    }
    final active = _inFlight[id];
    if (active != null) return active;

    final request = _fetchAndCache(id);
    _inFlight[id] = request;
    try {
      return await request;
    } finally {
      _inFlight.remove(id);
    }
  }

  Future<ItemModel?> _fetchAndCache(int id) async {
    final response = await api.getItem(id);
    if (response == null ||
        response['deleted'] == true ||
        response['dead'] == true) {
      return null;
    }
    if (response['id'] != id ||
        response['title'] is! String ||
        response['type'] is! String ||
        response['by'] is! String ||
        response['time'] is! int ||
        response['score'] is! int ||
        (response['url'] != null && response['url'] is! String)) {
      return null;
    }

    final ItemModel story;
    try {
      story = _parseItem(response);
    } on TypeError {
      return null;
    }
    _cache[id] = (story: story, expiresAt: DateTime.now().add(cacheLifetime));
    if (_cache.length > kStoryCacheCapacity) _cache.remove(_cache.keys.first);
    return story;
  }

  ItemModel _parseItem(JSONObject json) => ItemModel.fromJSON(json);

  List<ItemModel> parseItems(List<JSONObject> jsonList) =>
      jsonList.map(_parseItem).toList();
}
