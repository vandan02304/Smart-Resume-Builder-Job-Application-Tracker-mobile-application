import 'package:hive/hive.dart';

part 'project.g.dart';

@HiveType(typeId: 4)
class Project extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String technologies;

  @HiveField(4)
  String? link;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.technologies,
    this.link,
  });

  Project copyWith({
    String? id,
    String? title,
    String? description,
    String? technologies,
    String? link,
  }) {
    return Project(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      technologies: technologies ?? this.technologies,
      link: link ?? this.link,
    );
  }
}
