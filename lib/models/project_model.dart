class ProjectModel {
  final String id;
  final String title;
  final String emirate;
  final String specialty;
  final String beforeImageUrl;
  final String afterImageUrl;
  final String? description;
  final String? phone;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.emirate,
    required this.specialty,
    required this.beforeImageUrl,
    required this.afterImageUrl,
    this.description,
    this.phone,
  });

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    final emirateVal = (map['emirate'] ?? map['city'] ?? '').toString();
    final specialtyVal = (map['specialty'] ?? map['category'] ?? '').toString();
    final phoneVal = (map['phone'] ?? map['whatsapp'])?.toString();

    return ProjectModel(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      emirate: emirateVal,
      specialty: specialtyVal,
      beforeImageUrl: (map['before_image_url'] ?? '').toString(),
      afterImageUrl: (map['after_image_url'] ?? '').toString(),
      description: map['description']?.toString(),
      phone: phoneVal,
    );
  }
}
