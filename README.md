# ShiftMatch

**Flexible gig work that fits a student's real schedule.**

ShiftMatch is a Flutter Android application built around a clean, student-friendly gig discovery and class-conflict detection workflow.

## Implemented Screens

1. **Welcome / Onboarding** (`lib/screens/welcome_screen.dart`) — Custom ShiftMatch calendar-clock vector logo, layered purple wave backdrop, `Get Started`, and interactive student `Log In` sheet.
2. **Home Dashboard** (`lib/screens/home_screen.dart`) — Student greeting, unread notifications drawer, hero banner, Quick Access shortcuts, and Featured Gigs.
3. **Browse Gigs** (`lib/screens/browse_gigs_screen.dart`) — Live multi-token keyword search (`employer`, `role`, `location`), filter chips (`Nearby` using Android device location via `geolocator` with campus distance fallback, `Flexible Hours`, `Highest Rating`), and infinite-scroll pagination (10 items per page).
4. **Job Details** (`lib/screens/job_details_screen.dart`) — Verified employer badge, tappable review rating link, hourly pay (`₱/hour`), job description, requirements checklist, bookmark toggle, and shift-aware `Apply Now` sheet.
5. **Schedule & Conflict Alert** (`lib/screens/schedule_screen.dart`) — Editable Monday–Sunday class/free blocks and real-time overlap detection with `View Alternative Shifts` resolution.
6. **Employer Reviews** (`lib/screens/employer_reviews_screen.dart`) — Overall score (`4.6`), category progress bars (`Pay Punctuality`, `Respect for Hours`, `Work Environment`), paginated student reviews (10 per page), and `+ Review` composer.
7. **My Applications** (`lib/screens/my_applications_screen.dart`) — Tabbed status view (`Pending`, `Accepted`, `Rejected`) with infinite-scroll pagination (10 per page), status badges, and gig details navigation.
8. **Profile** (`lib/screens/profile_screen.dart`) — Student stats (`Applications`, `Hired Gigs`, `Avg. Rating`), editable `Personal Information`, `Settings`, and `Help & Support`.

## Project Structure

```text
shiftmatch/
├── android/                  # Android Gradle Kotlin DSL & manifest/resources
├── assets/images/            # Offline gig, banner, and avatar assets
├── lib/
│   ├── data/mock_data.dart
│   ├── models/
│   ├── screens/
│   ├── state/app_state.dart
│   ├── theme/app_theme.dart
│   ├── widgets/
│   └── main.dart
├── test/widget_test.dart
└── pubspec.yaml
```

## Getting Started (Local Machine)

This repository intentionally omits build artifacts (`build/`, `.dart_tool/`, `android/local.properties`) so it is ready to push directly to GitHub.

```bash
# 1. Fetch Flutter packages
flutter pub get

# 2. Run widget tests
flutter test

# 3. Run on an Android device or emulator
flutter run

# 4. Build a release APK when ready
flutter build apk --release
```

## Pushing to GitHub

```bash
git init
git add .
git commit -m "Initial ShiftMatch Flutter Android app"
git branch -M main
git remote add origin https://github.com/<your-username>/shiftmatch.git
git push -u origin main
```
