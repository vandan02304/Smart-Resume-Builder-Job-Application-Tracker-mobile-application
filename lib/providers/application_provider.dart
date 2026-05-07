import 'package:flutter/foundation.dart';
import '../models/job_application.dart';
import '../models/application_status.dart';
import '../services/application_service.dart';

class ApplicationProvider extends ChangeNotifier {
  final ApplicationService _service = ApplicationService();

  List<JobApplication> _applications = [];
  bool _isLoading = false;
  String? _error;

  List<JobApplication> get applications => _applications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void loadApplications() {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _applications = _service.getAllApplications();
      _isLoading = false;
    } catch (e) {
      _error = 'Failed to load applications: ${e.toString()}';
      _isLoading = false;
    }
    notifyListeners();
  }

  JobApplication? getApplicationById(String id) {
    return _service.getApplicationById(id);
  }

  bool checkDuplicate(String companyName, String jobRole, DateTime dateApplied) {
    return _service.isDuplicate(companyName, jobRole, dateApplied);
  }

  Future<JobApplication?> createApplication(JobApplication application) async {
    try {
      _error = null;
      final created = await _service.createApplication(application);
      _applications.insert(0, created);
      notifyListeners();
      return created;
    } catch (e) {
      _error = 'Failed to create application: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateApplication(JobApplication application) async {
    try {
      _error = null;
      final updated = await _service.updateApplication(application);
      final index = _applications.indexWhere((a) => a.id == updated.id);
      if (index != -1) {
        _applications[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update application: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<void> updateStatus(String id, ApplicationStatus newStatus, {String? note}) async {
    try {
      _error = null;
      await _service.updateStatus(id, newStatus, note: note);
      loadApplications();
    } catch (e) {
      _error = 'Failed to update status: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<bool> deleteApplication(String id) async {
    try {
      _error = null;
      await _service.deleteApplication(id);
      _applications.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete application: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Analytics
  int get totalApplications => _service.getTotalApplications();
  Map<ApplicationStatus, int> get statusCounts => _service.getStatusCounts();
  List<JobApplication> get recentApplications => _service.getRecentApplications();
  double get successRate => _service.getSuccessRate();
  double get interviewRatio => _service.getInterviewRatio();
  Map<String, int> get monthlyApplications => _service.getMonthlyApplications();
  Map<String, int> get resumeUsageStats => _service.getResumeUsageStats();

  // Search & Filter
  List<JobApplication> search(String query) {
    return _service.searchApplications(query);
  }

  List<JobApplication> filter({
    ApplicationStatus? status,
    String? resumeId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _service.filterApplications(
      status: status,
      resumeId: resumeId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
