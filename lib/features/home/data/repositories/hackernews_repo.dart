import 'package:hacker_news/core/common/utils/web_util.dart';
import 'package:hacker_news/features/home/data/datasources/hackernews_api.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';

class HackernewsRepo({required final HackernewsApi api}) {
  Future<List<int>> getTopstories() => api.getTopstories();

  Future<ItemModel?> getItem(int id) async {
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
    return story;
  }

  ItemModel _parseItem(JSONObject json) => ItemModel.fromJSON(json);

  List<ItemModel> parseItems(List<JSONObject> jsonList) =>
      jsonList.map(_parseItem).toList();
}
