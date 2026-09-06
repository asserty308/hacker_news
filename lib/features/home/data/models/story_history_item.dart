import 'package:flutter_core/flutter_core.dart';

class StoryHistoryItem({
  required final int storyId,
  required final DateTime dateAdded,
}) {
  factory fromJSON(Map<String, dynamic> json) => StoryHistoryItem(
    storyId: json['story_id'],
    dateAdded: DateTime.parse(json['date_added']),
  );

  Map<String, dynamic> toJSON() => {
    'story_id': storyId,
    'date_added': dateAdded.formatDate('yyyy-MM-dd HH:mm'),
  };
}
