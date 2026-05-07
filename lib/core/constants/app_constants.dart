class AppConstants {
  static const String appName = 'ResumeTracker';
  static const String appTagline = 'Build. Apply. Track.';

  // Hive Box Names
  static const String resumeBox = 'resumes';
  static const String applicationBox = 'applications';
  static const String settingsBox = 'settings';

  // Settings Keys
  static const String themeKey = 'isDarkMode';
  static const String lastSyncKey = 'lastSyncTimestamp';
  static const String appCounterKey = 'applicationCounter';

  // Application Statuses
  static const List<String> statuses = [
    'Applied',
    'Shortlisted',
    'Interview Scheduled',
    'Rejected',
    'Selected',
  ];

  // Skill Proficiency Levels
  static const List<String> proficiencyLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  // Degree Types
  static const List<String> degreeTypes = [
    'High School',
    'Diploma',
    'Bachelor\'s',
    'Master\'s',
    'PhD',
    'Other',
  ];
}
