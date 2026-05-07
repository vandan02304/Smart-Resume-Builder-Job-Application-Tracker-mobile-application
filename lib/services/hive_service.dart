import 'package:hive_flutter/hive_flutter.dart';
import '../models/resume.dart';
import '../models/education.dart';
import '../models/experience.dart';
import '../models/skill.dart';
import '../models/project.dart';
import '../models/job_application.dart';
import '../models/application_status.dart';
import '../core/constants/app_constants.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  late Box<Resume> resumeBox;
  late Box<JobApplication> applicationBox;
  late Box<dynamic> settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(ResumeAdapter());
    Hive.registerAdapter(EducationAdapter());
    Hive.registerAdapter(ExperienceAdapter());
    Hive.registerAdapter(SkillAdapter());
    Hive.registerAdapter(ProjectAdapter());
    Hive.registerAdapter(JobApplicationAdapter());
    Hive.registerAdapter(ApplicationStatusAdapter());
    Hive.registerAdapter(StatusUpdateAdapter());

    // Open boxes
    resumeBox = await Hive.openBox<Resume>(AppConstants.resumeBox);
    applicationBox = await Hive.openBox<JobApplication>(AppConstants.applicationBox);
    settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);
  }

  // Settings helpers
  bool get isDarkMode => settingsBox.get(AppConstants.themeKey, defaultValue: false);
  set isDarkMode(bool value) => settingsBox.put(AppConstants.themeKey, value);

  int get applicationCounter => settingsBox.get(AppConstants.appCounterKey, defaultValue: 0);
  set applicationCounter(int value) => settingsBox.put(AppConstants.appCounterKey, value);

  int incrementApplicationCounter() {
    final counter = applicationCounter + 1;
    applicationCounter = counter;
    return counter;
  }
}
