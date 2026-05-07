import 'package:hive/hive.dart';

part 'experience.g.dart';

@HiveType(typeId: 2)
class Experience extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String company;

  @HiveField(2)
  String role;

  @HiveField(3)
  String description;

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime? endDate;

  @HiveField(6)
  bool isCurrently;

  Experience({
    required this.id,
    required this.company,
    required this.role,
    required this.description,
    required this.startDate,
    this.endDate,
    this.isCurrently = false,
  });

  Experience copyWith({
    String? id,
    String? company,
    String? role,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCurrently,
  }) {
    return Experience(
      id: id ?? this.id,
      company: company ?? this.company,
      role: role ?? this.role,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrently: isCurrently ?? this.isCurrently,
    );
  }
}
