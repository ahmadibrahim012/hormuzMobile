class Video {
  final int id;
  final String title;
  final String thumbnail;
  final String categoryNameAr;

  Video({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.categoryNameAr,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['ID'] ?? 0,
      title: json['Title'] ?? '',
      thumbnail: json['Thumbnail'] ?? '',
      categoryNameAr: json['CategoryNameAr'] ?? '',
    );
  }
}
