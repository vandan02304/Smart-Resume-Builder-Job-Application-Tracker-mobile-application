import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'resume_service.dart';
import 'application_service.dart';

enum SyncStatus { idle, syncing, success, error, offline }

class SyncService extends ChangeNotifier {
  final ResumeService _resumeService = ResumeService();
  final ApplicationService _applicationService = ApplicationService();
  final Connectivity _connectivity = Connectivity();

  SyncStatus _status = SyncStatus.idle;
  String _message = '';
  int _pendingCount = 0;
  Timer? _retryTimer;
  int _retryCount = 0;
  static const int _maxRetries = 5;

  SyncStatus get status => _status;
  String get message => _message;
  int get pendingCount => _pendingCount;
  bool get isOnline => _status != SyncStatus.offline;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  void initialize() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_onConnectivityChanged);
    _checkPendingItems();
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final hasConnection = results.any((r) => r != ConnectivityResult.none);
    if (hasConnection) {
      _status = SyncStatus.idle;
      _retryCount = 0;
      syncNow();
    } else {
      _status = SyncStatus.offline;
      _message = 'No internet connection';
      notifyListeners();
    }
  }

  void _checkPendingItems() {
    final unsyncedResumes = _resumeService.getUnsyncedResumes();
    final unsyncedApps = _applicationService.getUnsyncedApplications();
    _pendingCount = unsyncedResumes.length + unsyncedApps.length;
    notifyListeners();
  }

  Future<void> syncNow() async {
    if (_status == SyncStatus.syncing) return;

    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult.every((r) => r == ConnectivityResult.none)) {
      _status = SyncStatus.offline;
      _message = 'No internet connection';
      notifyListeners();
      return;
    }

    _status = SyncStatus.syncing;
    _message = 'Syncing data...';
    notifyListeners();

    try {
      // Simulate sync delay (replace with actual API calls)
      final unsyncedResumes = _resumeService.getUnsyncedResumes();
      final unsyncedApps = _applicationService.getUnsyncedApplications();

      final totalItems = unsyncedResumes.length + unsyncedApps.length;

      if (totalItems == 0) {
        _status = SyncStatus.success;
        _message = 'All data is up to date';
        _pendingCount = 0;
        notifyListeners();
        return;
      }

      // Simulate uploading resumes
      for (final resume in unsyncedResumes) {
        await Future.delayed(const Duration(milliseconds: 300));
        await _resumeService.markAsSynced(resume.id);
      }

      // Simulate uploading applications
      for (final app in unsyncedApps) {
        await Future.delayed(const Duration(milliseconds: 300));
        await _applicationService.markAsSynced(app.id);
      }

      _status = SyncStatus.success;
      _message = 'Synced $totalItems items successfully';
      _pendingCount = 0;
      _retryCount = 0;
      _retryTimer?.cancel();
      notifyListeners();
    } catch (e) {
      _status = SyncStatus.error;
      _message = 'Sync failed: ${e.toString()}';
      _scheduleRetry();
      notifyListeners();
    }
  }

  void _scheduleRetry() {
    if (_retryCount >= _maxRetries) {
      _message = 'Sync failed after $_maxRetries attempts';
      return;
    }

    _retryCount++;
    // Exponential backoff: 2^retryCount seconds
    final delay = Duration(seconds: (1 << _retryCount));
    _retryTimer = Timer(delay, () {
      syncNow();
    });
    _message = 'Retrying in ${delay.inSeconds}s (attempt $_retryCount/$_maxRetries)';
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }
}
