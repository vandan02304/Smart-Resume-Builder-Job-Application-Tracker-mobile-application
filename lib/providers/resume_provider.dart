import 'package:flutter/foundation.dart';
import '../models/resume.dart';
import '../services/resume_service.dart';

class ResumeProvider extends ChangeNotifier {
  final ResumeService _service = ResumeService();

  List<Resume> _resumes = [];
  bool _isLoading = false;
  String? _error;

  List<Resume> get resumes => _resumes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void loadResumes() {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resumes = _service.getAllResumes();
      _isLoading = false;
    } catch (e) {
      _error = 'Failed to load resumes: ${e.toString()}';
      _isLoading = false;
    }
    notifyListeners();
  }

  Resume? getResumeById(String id) {
    return _service.getResumeById(id);
  }

  Future<Resume?> createResume(Resume resume) async {
    try {
      _error = null;
      final created = await _service.createResume(resume);
      _resumes.insert(0, created);
      notifyListeners();
      return created;
    } catch (e) {
      _error = 'Failed to create resume: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateResume(Resume resume) async {
    try {
      _error = null;
      final updated = await _service.updateResume(resume);
      final index = _resumes.indexWhere((r) => r.id == updated.id);
      if (index != -1) {
        _resumes[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update resume: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteResume(String id) async {
    if (_service.isResumeInUse(id)) {
      _error = 'Cannot delete: this resume is linked to job applications';
      notifyListeners();
      return false;
    }

    try {
      _error = null;
      await _service.deleteResume(id);
      _resumes.removeWhere((r) => r.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete resume: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<Resume?> cloneResume(Resume original) async {
    try {
      _error = null;
      final cloned = await _service.cloneResume(original);
      _resumes.insert(0, cloned);
      notifyListeners();
      return cloned;
    } catch (e) {
      _error = 'Failed to clone resume: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  int getUsageCount(String resumeId) {
    return _service.getResumeUsageCount(resumeId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
