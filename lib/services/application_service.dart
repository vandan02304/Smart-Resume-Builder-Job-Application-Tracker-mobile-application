import '../models/job_application.dart';
import '../models/application_status.dart';
import '../core/utils/id_generator.dart';
import 'hive_service.dart';

class ApplicationService {
  final HiveService _hiveService = HiveService();

  List<JobApplication> getAllApplications() {
    return _hiveService.applicationBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  JobApplication? getApplicationById(String id) {
    try {
      return _hiveService.applicationBox.values.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  bool isDuplicate(String companyName, String jobRole, DateTime dateApplied) {
    return _hiveService.applicationBox.values.any((app) =>
        app.companyName.toLowerCase() == companyName.toLowerCase() &&
        app.jobRole.toLowerCase() == jobRole.toLowerCase() &&
        app.dateApplied.year == dateApplied.year &&
        app.dateApplied.month == dateApplied.month &&
        app.dateApplied.day == dateApplied.day);
  }

  Future<JobApplication> createApplication(JobApplication application) async {
    final counter = _hiveService.incrementApplicationCounter();
    final appId = IdGenerator.generateApplicationId(counter);

    final newApp = application.copyWith(
      id: appId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      status: ApplicationStatus.applied,
      statusHistory: [
        StatusUpdate(
          status: ApplicationStatus.applied,
          timestamp: DateTime.now(),
          note: 'Application submitted',
        ),
      ],
      isSynced: false,
    );
    await _hiveService.applicationBox.put(newApp.id, newApp);
    return newApp;
  }

  Future<JobApplication> updateApplication(JobApplication application) async {
    final updated = application.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _hiveService.applicationBox.put(updated.id, updated);
    return updated;
  }

  Future<void> updateStatus(String id, ApplicationStatus newStatus, {String? note}) async {
    final app = getApplicationById(id);
    if (app != null) {
      app.updateStatus(newStatus, note: note);
      await app.save();
    }
  }

  Future<void> deleteApplication(String id) async {
    await _hiveService.applicationBox.delete(id);
  }

  // Analytics methods
  int getTotalApplications() {
    return _hiveService.applicationBox.values.length;
  }

  Map<ApplicationStatus, int> getStatusCounts() {
    final counts = <ApplicationStatus, int>{};
    for (final status in ApplicationStatus.values) {
      counts[status] = _hiveService.applicationBox.values
          .where((app) => app.status == status)
          .length;
    }
    return counts;
  }

  List<JobApplication> getRecentApplications({int limit = 5}) {
    final apps = getAllApplications();
    return apps.take(limit).toList();
  }

  double getSuccessRate() {
    final total = getTotalApplications();
    if (total == 0) return 0;
    final selected = _hiveService.applicationBox.values
        .where((app) => app.status == ApplicationStatus.selected)
        .length;
    return (selected / total) * 100;
  }

  double getInterviewRatio() {
    final total = getTotalApplications();
    if (total == 0) return 0;
    final interviews = _hiveService.applicationBox.values
        .where((app) =>
            app.status == ApplicationStatus.interviewScheduled ||
            app.status == ApplicationStatus.selected)
        .length;
    return (interviews / total) * 100;
  }

  Map<String, int> getMonthlyApplications() {
    final now = DateTime.now();
    final months = <String, int>{};
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final key = _getMonthName(month.month);
      months[key] = _hiveService.applicationBox.values
          .where((app) =>
              app.dateApplied.year == month.year &&
              app.dateApplied.month == month.month)
          .length;
    }
    return months;
  }

  String _getMonthName(int month) {
    const names = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return names[(month - 1) % 12];
  }

  // Search and Filter
  List<JobApplication> searchApplications(String query) {
    if (query.isEmpty) return getAllApplications();
    final lower = query.toLowerCase();
    return _hiveService.applicationBox.values
        .where((app) =>
            app.companyName.toLowerCase().contains(lower) ||
            app.jobRole.toLowerCase().contains(lower) ||
            app.id.toLowerCase().contains(lower))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<JobApplication> filterApplications({
    ApplicationStatus? status,
    String? resumeId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    var apps = _hiveService.applicationBox.values.toList();

    if (status != null) {
      apps = apps.where((app) => app.status == status).toList();
    }
    if (resumeId != null) {
      apps = apps.where((app) => app.resumeId == resumeId).toList();
    }
    if (startDate != null) {
      apps = apps.where((app) => app.dateApplied.isAfter(startDate.subtract(const Duration(days: 1)))).toList();
    }
    if (endDate != null) {
      apps = apps.where((app) => app.dateApplied.isBefore(endDate.add(const Duration(days: 1)))).toList();
    }

    return apps..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<JobApplication> getUnsyncedApplications() {
    return _hiveService.applicationBox.values
        .where((a) => !a.isSynced)
        .toList();
  }

  Future<void> markAsSynced(String id) async {
    final app = getApplicationById(id);
    if (app != null) {
      app.isSynced = true;
      await app.save();
    }
  }

  Map<String, int> getResumeUsageStats() {
    final stats = <String, int>{};
    for (final app in _hiveService.applicationBox.values) {
      stats[app.resumeTitle] = (stats[app.resumeTitle] ?? 0) + 1;
    }
    return stats;
  }
}
