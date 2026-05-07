import 'package:hive/hive.dart';

part 'education.g.dart';

@HiveType(typeId: 1)
class Education extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String institution;

  @HiveField(2)
  String degree;

  @HiveField(3)
  String field;

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime? endDate;

  @HiveField(6)
  String? gpa;

  @HiveField(7)
  bool isCurrently;

  Education({
    required this.id,
    required this.institution,
    required this.degree,
    required this.field,
    required this.startDate,
    this.endDate,
    this.gpa,
    this.isCurrently = false,
  });

  Education copyWith({
    String? id,
    String? institution,
    String? degree,
    String? field,
    DateTime? startDate,
    DateTime? endDate,
    String? gpa,
    bool? isCurrently,
  }) {
    return Education(
      id: id ?? this.id,
      institution: institution ?? this.institution,
      degree: degree ?? this.degree,
      field: field ?? this.field,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      gpa: gpa ?? this.gpa,
      isCurrently: isCurrently ?? this.isCurrently,
    );
  }
}
