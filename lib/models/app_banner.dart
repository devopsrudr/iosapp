class AppBanner {
  final String id;
  final String title;
  final String imageUrl;
  final String description;
  final bool isActive;

  AppBanner({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.description,
    required this.isActive,
  });

  factory AppBanner.fromJson(Map<String, dynamic> json) {
    return AppBanner(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image'] ?? '',
      description: json['description'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'description': description,
      'isActive': isActive,
    };
  }
}
