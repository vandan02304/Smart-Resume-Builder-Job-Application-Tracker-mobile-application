import '../models/resume.dart';
import '../core/utils/id_generator.dart';
import 'hive_service.dart';

class ResumeService {
  final HiveService _hiveService = HiveService();

  List<Resume> getAllResumes() {
    return _hiveService.resumeBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Resume? getResumeById(String id) {
    try {
      return _hiveService.resumeBox.values.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Resume> createResume(Resume resume) async {
    final newResume = resume.copyWith(
      id: IdGenerator.generateResumeId(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      version: 1,
      isSynced: false,
    );
    await _hiveService.resumeBox.put(newResume.id, newResume);
    return newResume;
  }

  Future<Resume> updateResume(Resume resume) async {
    final updated = resume.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _hiveService.resumeBox.put(updated.id, updated);
    return updated;
  }

  Future<void> deleteResume(String id) async {
    await _hiveService.resumeBox.delete(id);
  }

  Future<Resume> cloneResume(Resume original) async {
    final maxVersion = _hiveService.resumeBox.values
        .where((r) => r.title == original.title || r.title.startsWith(original.title.split(' (v')[0]))
        .fold<int>(0, (max, r) => r.version > max ? r.version : max);

    final cloned = original.copyWith(
      id: IdGenerator.generateResumeId(),
      version: maxVersion + 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _hiveService.resumeBox.put(cloned.id, cloned);
    return cloned;
  }

  int getResumeUsageCount(String resumeId) {
    return _hiveService.applicationBox.values
        .where((app) => app.resumeId == resumeId)
        .length;
  }

  bool isResumeInUse(String resumeId) {
    return _hiveService.applicationBox.values
        .any((app) => app.resumeId == resumeId);
  }

  List<Resume> getUnsyncedResumes() {
    return _hiveService.resumeBox.values
        .where((r) => !r.isSynced)
        .toList();
  }

  Future<void> markAsSynced(String id) async {
    final resume = getResumeById(id);
    if (resume != null) {
      resume.isSynced = true;
      await resume.save();
    }
  }
}
