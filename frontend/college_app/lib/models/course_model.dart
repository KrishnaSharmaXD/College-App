class Course {
  final int id;
  final String name;
  final String code;
  final String description;
  final int numberOfSemesters;

  Course({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.numberOfSemesters,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    code: json['code'] ?? '',
    description: json['description'] ?? '',
    numberOfSemesters: json['number_of_semesters'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'description': description,
    'number_of_semesters': numberOfSemesters,
  };
}
