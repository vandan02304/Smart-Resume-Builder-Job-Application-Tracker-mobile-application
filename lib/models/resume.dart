import 'package:hive/hive.dart';
import 'education.dart';
import 'skill.dart';
import 'experience.dart';
import 'project.dart';

part 'resume.g.dart';

@HiveType(typeId: 0)
class Resume extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String fullName;

  @HiveField(3)
  String email;

  @HiveField(4)
  String phone;

  @HiveField(5)
  String? summary;

  @HiveField(6)
  String? linkedIn;

  @HiveField(7)
  List<Education> education;

  @HiveField(8)
  List<Skill> skills;

  @HiveField(9)
  List<Experience> experience;

  @HiveField(10)
  List<Project> projects;

  @HiveField(11)
  int version;

  @HiveField(12)
  DateTime createdAt;

  @HiveField(13)
  DateTime updatedAt;

  @HiveField(14)
  bool isSynced;

  Resume({
    required this.id,
    required this.title,
    required this.fullName,
    required this.email,
    required this.phone,
    this.summary,
    this.linkedIn,
    List<Education>? education,
    List<Skill>? skills,
    List<Experience>? experience,
    List<Project>? projects,
    this.version = 1,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isSynced = false,
  })  : education = education ?? [],
        skills = skills ?? [],
        experience = experience ?? [],
        projects = projects ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get displayTitle => '$title (v$version)';

  Resume copyWith({
    String? id,
    String? title,
    String? fullName,
    String? email,
    String? phone,
    String? summary,
    String? linkedIn,
    List<Education>? education,
    List<Skill>? skills,
    List<Experience>? experience,
    List<Project>? projects,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return Resume(
      id: id ?? this.id,
      title: title ?? this.title,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      summary: summary ?? this.summary,
      linkedIn: linkedIn ?? this.linkedIn,
      education: education ?? List.from(this.education),
      skills: skills ?? List.from(this.skills),
      experience: experience ?? List.from(this.experience),
      projects: projects ?? List.from(this.projects),
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isSynced: isSynced ?? false,
    );
  }
}
