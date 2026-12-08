class Manga {
  final String id;
  String title;
  String coverUrl;
  String type;
  String status;
  bool isCompleted;
  int currentChapter;
  int totalChapters;
  String? readingUrl;

  Manga({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.type,
    required this.status,
    required this.isCompleted,
    required this.currentChapter,
    required this.totalChapters,
    this.readingUrl,
  });
}
