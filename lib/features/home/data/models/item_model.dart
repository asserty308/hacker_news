import 'package:hacker_news/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ItemModel({
  /// The item's unique id.
  required final int id,

  /// The type of item. One of "job", "story", "comment", "poll", or "pollopt".
  required final String type,

  /// The username of the item's author.
  required final String by,

  /// Creation date of the item, in Unix Time.
  required final int time,

  /// The URL of the story.
  required final String? url,

  /// The story's score, or the votes for a pollopt.
  required final int score,

  ///The title of the story, poll or job. HTML.
  required final String title,

  /// A list of related pollopts, in display order.
  final List<dynamic>? parts,

  /// In the case of stories or polls, the total comment count.
  final int? descendants,

  /// true if the item is deleted.
  final bool? deleted,

  /// The comment, story or poll text. HTML.
  final String? text,

  /// true if the item is dead.
  final bool? dead,

  /// The comment's parent: either another comment or the relevant story.
  final int? parent,

  /// The pollopt's associated poll.
  final int? poll,

  /// The ids of the item's comments, in ranked display order.
  final List<dynamic>? kids,
}) {
  factory fromJSON(Map<String, dynamic> json) => ItemModel(
    id: json['id'],
    type: json['type'],
    by: json['by'],
    time: json['time'],
    text: json['text'],
    dead: json['dead'],
    parent: json['parent'],
    poll: json['poll'],
    kids: json['kids'],
    url: json['url'],
    score: json['score'],
    title: json['title'],
    parts: json['parts'],
    descendants: json['descendants'],
    deleted: json['deleted'],
  );

  /// Creates a JSON Object of the [ItemModel].
  Map<String, dynamic> toJSON() => {
    'id': id,
    'deleted': deleted,
    'type': type,
    'by': by,
    'time': time,
    'text': text,
    'dead': dead,
    'parent': parent,
    'poll': poll,
    'kids': kids,
    'url': url,
    'score': score,
    'title': title,
    'parts': parts,
    'descendants': descendants,
  };

  /// Converts the unix [time] to a [DateTime] object.
  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(time * 1000);

  /// Representes the [dateTime] object as a human readable difference until now.
  ///
  /// Example: "1 hour ago" or "2 days ago"
  String formattedDifference(BuildContext context) {
    final diff = DateTime.now().difference(dateTime);

    if (diff.inSeconds < 60) {
      return context.l10n.nSecondsAgo(diff.inSeconds);
    } else if (diff.inMinutes < 60) {
      return context.l10n.nMinutesAgo(diff.inMinutes);
    } else if (diff.inHours < 24) {
      return context.l10n.nHoursAgo(diff.inHours);
    }

    return context.l10n.nDaysAgo(diff.inDays);
  }

  String get urlAuthority => Uri.tryParse(url ?? '')?.authority ?? '';

  Uri get discussionUrl =>
      Uri.https('news.ycombinator.com', '/item', {'id': '$id'});

  bool get hasExternalUrl => url?.trim().isNotEmpty ?? false;

  Uri get realUrl {
    if (!hasExternalUrl) {
      return discussionUrl;
    }

    return Uri.parse(url!.trim());
  }
}
