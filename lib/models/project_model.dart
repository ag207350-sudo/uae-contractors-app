class ProjectModel {
  final String id;
  final String title;
  final String emirate;
  final String specialty;
  final String beforeImageUrl;
  final String afterImageUrl;
  final String? description;

  ProjectModel({
    required this.id,
    required this.title,
    required this.emirate,
    required this.specialty,
    required this.beforeImageUrl,
    required this.afterImageUrl,
    this.description,
  });

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? 'مشروع بدون عنوان',
      emirate: map['emirate']?.toString() ?? 'غير محددة',
      specialty: map['specialty']?.toString() ?? 'مقاولات عامة',
      beforeImageUrl: map['before_image_url']?.toString() ?? '',
      afterImageUrl: map['after_image_url']?.toString() ?? '',
      description: map['description']?.toString(),
    );
  }
}
