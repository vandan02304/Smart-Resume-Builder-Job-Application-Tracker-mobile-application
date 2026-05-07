import 'package:hive/hive.dart';

part 'skill.g.dart';

@HiveType(typeId: 3)
class Skill extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String proficiency;

  Skill({
    required this.id,
    required this.name,
    required this.proficiency,
  });

  Skill copyWith({
    String? id,
    String? name,
    String? proficiency,
  }) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      proficiency: proficiency ?? this.proficiency,
    );
  }
}
