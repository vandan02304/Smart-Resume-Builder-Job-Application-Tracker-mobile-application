# Smart Resume Builder & Job Application Tracker

A modern Flutter-based mobile application with offline-first architecture for creating professional resumes, managing job applications, and tracking application progress.

## Features

### 📝 Resume Builder
- Create, edit, delete, and manage multiple resume profiles
- Sections: Personal Info, Education, Skills, Work Experience, Projects & Certifications
- Resume version management with clone functionality
- Clean form validation and structured stepper UI
- Resume preview with formatted template display

### 💼 Job Application Management
- Add and manage job applications with auto-generated Application IDs (APP-YYYY-XXXX)
- Fields: Company Name, Job Role, Date Applied, Resume Version, Notes
- Duplicate application detection
- Resume-to-application mapping

### 📊 Application Tracking System
- Track progress: Applied → Shortlisted → Interview Scheduled → Rejected / Selected
- Dynamic status updates with timestamps and notes
- Color-coded status chips and timeline history
- Status update with optional notes

### 📈 Dashboard & Analytics
- Total Applications count with welcome card
- Status-wise distribution (Pie Chart)
- Monthly application trends (Bar Chart)
- Performance metrics: Success Rate & Interview Ratio
- Resume usage statistics
- Recent applications feed

### 🔍 Search & Filter
- Real-time search by company name, job role, or application ID
- Filter by: Status, Resume Used, Date Range
- Combined search + filter support
- Clear filter controls

### 📡 Offline-First Architecture
- Full offline functionality using Hive local database
- Automatic sync when internet becomes available
- Sync status indicators (synced/unsynced/offline)
- Retry logic with exponential backoff
- Conflict handling (last-write-wins)

### 🎨 UI/UX
- Material 3 Design with custom color system
- Dark/Light mode toggle (persisted)
- Google Fonts (Inter + Outfit)
- Animated splash screen, stat cards, and status chips
- Bottom Navigation Bar with 4 tabs
- Empty state placeholders with action buttons
- Responsive layout

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.32.0 |
| Language | Dart 3.8.0 |
| State Management | Provider |
| Local Database | Hive + Hive Flutter |
| Charts | fl_chart |
| Connectivity | connectivity_plus |
| Typography | Google Fonts |
| ID Generation | UUID |

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── core/
│   ├── theme/
│   │   ├── app_theme.dart             # Material 3 light/dark themes
│   │   └── app_colors.dart            # Color palette & status colors
│   ├── constants/
│   │   └── app_constants.dart         # App-wide constants
│   └── utils/
│       ├── validators.dart            # Form validation
│       ├── id_generator.dart          # UUID-based ID generation
│       └── date_formatter.dart        # Date formatting utilities
├── models/
│   ├── resume.dart                    # Resume model (Hive TypeId: 0)
│   ├── education.dart                 # Education model (TypeId: 1)
│   ├── experience.dart                # Experience model (TypeId: 2)
│   ├── skill.dart                     # Skill model (TypeId: 3)
│   ├── project.dart                   # Project model (TypeId: 4)
│   ├── job_application.dart           # Application model (TypeId: 5)
│   └── application_status.dart        # Status enum (TypeId: 6) + StatusUpdate (TypeId: 7)
├── services/
│   ├── hive_service.dart              # Hive initialization & box management
│   ├── resume_service.dart            # Resume CRUD operations
│   ├── application_service.dart       # Application CRUD + analytics
│   └── sync_service.dart              # Offline sync with retry logic
├── providers/
│   ├── theme_provider.dart            # Dark/Light mode state
│   ├── resume_provider.dart           # Resume state management
│   └── application_provider.dart      # Application state + analytics
├── screens/
│   ├── splash_screen.dart             # Animated splash
│   ├── main_screen.dart               # Bottom nav host
│   ├── dashboard/
│   │   └── dashboard_screen.dart      # Analytics dashboard
│   ├── resume/
│   │   ├── resume_list_screen.dart    # Resume list with cards
│   │   ├── resume_builder_screen.dart # Stepper form builder
│   │   └── resume_preview_screen.dart # Formatted preview
│   ├── application/
│   │   ├── application_list_screen.dart
│   │   ├── application_entry_screen.dart
│   │   └── application_detail_screen.dart
│   └── search/
│       └── search_filter_screen.dart  # Search + filter
└── widgets/
    ├── status_chip.dart               # Color-coded status chips
    ├── stat_card.dart                 # Animated stat cards
    ├── resume_card.dart               # Resume list card
    ├── application_card.dart          # Application list card
    ├── chart_widgets.dart             # Pie & Bar charts
    └── empty_state.dart               # Empty state placeholder
```

## Database Structure

### Hive Boxes

| Box | Type | Purpose |
|-----|------|---------|
| `resumes` | `Box<Resume>` | All resume profiles |
| `applications` | `Box<JobApplication>` | All job applications |
| `settings` | `Box<dynamic>` | Theme preference, sync state, counters |

## Resume-Application Mapping

Each `JobApplication` stores a `resumeId` and `resumeTitle` linking it to the resume version used. Resume deletion is blocked when applications reference it.

## Getting Started

```bash
# Clone the repository
git clone https://github.com/vandan02304/Smart-Resume-Builder-Job-Application-Tracker.git

# Navigate to project
cd Smart-Resume-Builder-Job-Application-Tracker

# Install dependencies
flutter pub get

# Generate Hive adapters
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

## Screenshots

The application includes the following screens:
1. **Splash Screen** - Animated gradient splash with app branding
2. **Dashboard** - Analytics with charts, stats, and recent applications
3. **Resume List** - Grid of resume cards with version badges
4. **Resume Builder** - Multi-step stepper form
5. **Resume Preview** - Formatted resume display
6. **Application List** - Status-coded application cards
7. **Application Entry** - Form with resume selector and date picker
8. **Application Detail** - Status timeline and update controls
9. **Search & Filter** - Real-time search with filter chips

## Future Scope

- PDF resume export
- Firebase/Supabase cloud sync
- Resume templates with different layouts
- Email integration for application tracking
- Interview preparation module
- AI-powered resume suggestions

## License

This project is for educational purposes.
