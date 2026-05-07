import 'package:hive/hive.dart';

part 'application_status.g.dart';

@HiveType(typeId: 6)
enum ApplicationStatus {
  @HiveField(0)
  applied,

  @HiveField(1)
  shortlisted,

  @HiveField(2)
  interviewScheduled,

  @HiveField(3)
  rejected,

  @HiveField(4)
  selected;

  String get displayName {
    switch (this) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationStatus.interviewScheduled:
        return 'Interview Scheduled';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.selected:
        return 'Selected';
    }
  }

  int get sortOrder {
    switch (this) {
      case ApplicationStatus.applied:
        return 0;
      case ApplicationStatus.shortlisted:
        return 1;
      case ApplicationStatus.interviewScheduled:
        return 2;
      case ApplicationStatus.selected:
        return 3;
      case ApplicationStatus.rejected:
        return 4;
    }
  }
}

@HiveType(typeId: 7)
class StatusUpdate extends HiveObject {
  @HiveField(0)
  ApplicationStatus status;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  String? note;

  StatusUpdate({
    required this.status,
    required this.timestamp,
    this.note,
  });
}
