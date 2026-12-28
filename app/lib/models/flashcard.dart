import 'package:app/models/check.dart';

class Flashcard {
  final String url;
  final List<Check> answer;

  String get postId => Uri.parse(url).pathSegments.last;

  Flashcard({
    required this.url,
    required this.answer,
  });
}
