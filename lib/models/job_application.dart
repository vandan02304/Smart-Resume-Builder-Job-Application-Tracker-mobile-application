import 'package:hive/hive.dart';
import 'application_status.dart';

part 'job_application.g.dart';

@HiveType(typeId: 5)
class JobApplication extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String companyName;

  @HiveField(2)
  String jobRole;

  @HiveField(3)
  DateTime dateApplied;

  @HiveField(4)
  String resumeId;

  @HiveField(5)
  String resumeTitle;

  @HiveField(6)
  ApplicationStatus status;

  @HiveField(7)
  String? notes;

  @HiveField(8)
  List<StatusUpdate> statusHistory;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime updatedAt;

  @HiveField(11)
  bool isSynced;

  JobApplication({
    required this.id,
    required this.companyName,
    required this.jobRole,
    required this.dateApplied,
    required this.resumeId,
    required this.resumeTitle,
    this.status = ApplicationStatus.applied,
    this.notes,
    List<StatusUpdate>? statusHistory,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isSynced = false,
  })  : statusHistory = statusHistory ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  void updateStatus(ApplicationStatus newStatus, {String? note}) {
    status = newStatus;
    updatedAt = DateTime.now();
    isSynced = false;
    statusHistory.add(StatusUpdate(
      status: newStatus,
      timestamp: DateTime.now(),
      note: note,
    ));
  }

  JobApplication copyWith({
    String? id,
    String? companyName,
    String? jobRole,
    DateTime? dateApplied,
    String? resumeId,
    String? resumeTitle,
    ApplicationStatus? status,
    String? notes,
    List<StatusUpdate>? statusHistory,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return JobApplication(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      jobRole: jobRole ?? this.jobRole,
      dateApplied: dateApplied ?? this.dateApplied,
      resumeId: resumeId ?? this.resumeId,
      resumeTitle: resumeTitle ?? this.resumeTitle,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      statusHistory: statusHistory ?? List.from(this.statusHistory),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isSynced: isSynced ?? false,
    );
  }
}
