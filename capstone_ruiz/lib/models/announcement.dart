class Announcement {
  final String? id;
  final String title;
  final String date;
  final String content;
  final DateTime? createdAt;
 
  Announcement({
    this.id,
    required this.title,
    required this.date,
    required this.content,
    this.createdAt,
  });
}