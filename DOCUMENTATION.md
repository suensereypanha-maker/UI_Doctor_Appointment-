# Doctor Appointment App (`assflutter`) — Project Documentation

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Tech Stack & Environment](#2-tech-stack--environment)
3. [Project Structure](#3-project-structure)
4. [Architecture & Navigation Flow](#4-architecture--navigation-flow)
5. [Screen-by-Screen Reference](#5-screen-by-screen-reference)
6. [Data Layer & Models](#6-data-layer--models)
7. [Design System & Assets](#7-design-system--assets)
8. [Platform Configuration](#8-platform-configuration)
9. [CI/CD Automation](#9-cicd-automation)
10. [Getting Started](#10-getting-started)
11. [Testing & Static Analysis](#11-testing--static-analysis)
12. [Known Limitations & Improvement Opportunities](#12-known-limitations--improvement-opportunities)

---

## 1. Project Overview

**Doctor Appointment App** (package name: `assflutter`, repository: `UI_Doctor_Appointment-`) is a Flutter UI prototype for booking and managing medical appointments. It provides a complete patient-facing experience built with Material Design widgets and an in-memory mock data store (`DummyData`), tailored with Phnom Penh / Cambodia sample data (including Khmer address text and an optional Khmer language option in settings).

### Key Capabilities

- **Dashboard & Shift Quick-Access** — Welcome banner, current location picker, unread notification badge, horizontal shift pills (`Morning`, `Afternoon`, `Evening`, `Night`), and a 3×3 feature grid.
- **Interactive Location Picker** — Custom-painted Phnom Penh vector map (`CustomPainter`) with pan/zoom gestures, search suggestions, highway badges, and preset Cambodia locations.
- **Doctor Discovery & Departments** — Searchable doctor directory with ratings, fees, and detail bottom sheets; specialty department grid with filtered doctor lists.
- **Appointment Booking & Scheduling** — Inline month calendar, synchronized 3-wheel `From`/`To` time picker, notes input, fee preview, and instant booking confirmation that adds both an appointment and a notification.
- **Appointment Management & History** — Filterable upcoming/past appointments with search, reschedule (date & time pickers), cancel, delete, review dialog, and re-booking actions.
- **Doctor Consultation Chat** — Searchable conversation list with unread counts and chat detail view featuring simulated auto-replies.
- **Medical Records Vault** — Category-filterable and searchable records list (`Lab Report`, `Prescription`, `X-Ray`, `Doctor Note`) with add, detail preview, simulated download, and delete flows.
- **Notifications Center** — Filterable alerts (`All`, `Unread`, `Appointments`, `System`), mark-all-read, individual mark-read, and clear-all confirmation.
- **Profile & Settings** — Editable patient details, appointment/record summary stats, medical summary dialog, payment placeholder (Visa / ABA Pay / Wing), preferences toggles, and language selector.

---

## 2. Tech Stack & Environment

| Category | Details |
| :--- | :--- |
| **Framework** | Flutter (Channel: `stable`, revision `6a19cca56475dbfba1478ee68d7bd0c2ef891da1`) |
| **Language / Dart SDK** | Dart `^3.13.4` |
| **Package Name** | `assflutter` (`publish_to: 'none'`) |
| **Version** | `1.0.0+1` |
| **UI Toolkit** | Flutter Material Design (`uses-material-design: true`) |
| **Runtime Dependencies** | `flutter` SDK, `cupertino_icons: ^1.0.8` |
| **Dev Dependencies** | `flutter_test` SDK, `flutter_lints: ^6.0.0` |
| **State Management** | Local `StatefulWidget` (`setState`) + static in-memory `DummyData` store |
| **Configured Platforms** | Android, Linux, macOS, Windows *(no `ios/` or `web/` directories in repository)* |

---

## 3. Project Structure

```text
UI_Doctor_Appointment-/
├── .github/
│   └── workflows/
│       └── telegram.yml              # GitHub Actions push notification to Telegram
├── android/                          # Android platform project (com.example.assflutter)
│   └── app/
│       ├── build.gradle.kts          # Gradle Kotlin DSL config (Java/Kotlin 17)
│       └── src/main/AndroidManifest.xml
├── assets/
│   ├── fonts/
│   │   ├── Siemreap-Regular.ttf      # Khmer OS Siemreap v8.00 Regular (SIL OFL)
│   │   └── Siemreap-Bold.ttf         # Khmer OS Siemreap v8.00 Bold (weight 700)
│   └── img/
│       ├── doctor.png                # Bundled image asset (currently unused in lib/)
│       └── gdoctor.png               # Hero banner image rendered on Home dashboard
├── lib/
│   ├── main.dart                     # Application entry point (LanguageScope -> MyApp -> home)
│   ├── data/
│   │   └── dummy_data.dart           # Static in-memory mock data & helper methods
│   ├── translate/                    # English / Khmer localization module
│   │   ├── app_translate.dart        # AppLanguage, AppTranslate controller & LanguageScope
│   │   ├── en.dart                   # English translations map (201 keys)
│   │   └── km.dart                   # Khmer (ភាសាខ្មែរ) translations map (201 keys)
│   └── component/                    # All UI screens & supporting widgets
│       ├── home.dart                 # Main shell, dashboard, bottom navigation (423 lines)
│       ├── doctor.dart               # Doctor directory & detail bottom sheet (425 lines)
│       ├── departments.dart          # Specialty departments grid & doctor list modal (271 lines)
│       ├── available_time.dart       # Shift filter & doctor time-slot viewer (256 lines)
│       ├── bookingappointment.dart   # Calendar + wheel time picker booking flow (941 lines)
│       ├── my_appointments.dart      # Active/all appointments CRUD screen (526 lines)
│       ├── appointment_history.dart  # Completed/cancelled history & review modal (304 lines)
│       ├── medical_records.dart      # Medical records CRUD & search screen (458 lines)
│       ├── messages.dart             # Consultations list & ChatDetailScreen (415 lines)
│       ├── notifications.dart        # Notifications list & bulk actions (255 lines)
│       ├── profile.dart              # User profile, stats & account actions (422 lines)
│       ├── settings.dart             # Preferences, dark mode toggle & legal dialogs (250 lines)
│       └── set_location.dart         # Custom-painted map picker & LocationItem model (1204 lines)
├── linux/                            # Linux desktop runner
├── macos/                            # macOS desktop runner
├── windows/                          # Windows desktop runner
├── test/
│   └── widget_test.dart              # Default Flutter counter smoke test (outdated)
├── analysis_options.yaml             # Lint configuration (package:flutter_lints/flutter.yaml)
├── pubspec.yaml                      # Package manifest & asset declarations
├── pubspec.lock                      # Locked dependency versions
├── .metadata                         # Flutter tool version & migration metadata
├── README.md                         # Project quick-start guide
└── DOCUMENTATION.md                  # Full technical documentation (this file)
```

---

## 4. Architecture & Navigation Flow

The app uses a single-layer UI architecture without external state management or named routes:

- **Entry Point**: `main()` launches `MyApp` (`MaterialApp` with `debugShowCheckedModeBanner: false`), whose `home` is `home()` in `lib/component/home.dart`.
- **Root Shell**: `_homeState` manages a 4-tab `BottomNavigationBar`:
  - Index `0` — **Home** (`buildHomeDashboard()`) — displays the green `AppBar` (location picker + notification badge).
  - Index `1` — **Booking** (`MyAppointments`) — hides the root `AppBar`.
  - Index `2` — **Messages** (`MessagesScreen`) — hides the root `AppBar`.
  - Index `3` — **Profile** (`ProfileScreen`) — hides the root `AppBar`.
- **Imperative Routing**: All secondary navigation uses `Navigator.push(context, MaterialPageRoute(...))`. Screens that mutate `DummyData` rely on `await Navigator.push(...)` followed by `setState(() {})` in the caller to refresh displayed state.

```mermaid
flowchart TD
    Main["main() / MyApp"] --> Home["home (BottomNav Shell)"]

    subgraph Tabs["Bottom Navigation Tabs"]
        T0["Home Dashboard"]
        T1["MyAppointments"]
        T2["MessagesScreen"]
        T3["ProfileScreen"]
    end

    Home --> T0
    Home --> T1
    Home --> T2
    Home --> T3

    T0 -->|AppBar location| SetLoc["SetLocationScreen (returns LocationItem)"]
    T0 -->|AppBar bell| Notif["NotificationsScreen"]
    T0 -->|Shift chips| Avail["AvailableTimeScreen(initialShift)"]
    T0 -->|Grid 0| Book["bookingappointment(selectedDoctor?)"]
    T0 -->|Grid 1| MyApp["MyAppointments"]
    T0 -->|Grid 2| Doc["doctor"]
    T0 -->|Grid 3| Dept["DepartmentsScreen"]
    T0 -->|Grid 4| Avail
    T0 -->|Grid 5| Hist["AppointmentHistoryScreen"]
    T0 -->|Grid 6| Notif
    T0 -->|Grid 7| MedRec["MedicalRecordsScreen"]
    T0 -->|Grid 8| Settings["SettingsScreen"]

    Doc -->|Book button / Modal| Book
    Dept -->|Doctor modal Book| Book
    Avail -->|Time slot chip| Book
    MyApp -->|FAB Book New| Book
    Hist -->|Re-book button| Book
    T2 -->|Tap conversation| Chat["ChatDetailScreen(chatData)"]
    T3 -->|Settings tile| Settings
```

---

## 5. Screen-by-Screen Reference

### `lib/main.dart`
- **Primary Widget**: `MyApp` (`StatelessWidget`).
- **Role**: Boots `MaterialApp` with debug banner disabled and renders `home()`.

### `lib/component/home.dart`
- **Primary Widget**: `home` (`StatefulWidget`).
- **Top-level Constants**: `shifts` (`Morning`, `Afternoon`, `Evening`, `Night`), `menu` (9 dashboard items), `logo` (9 matching Material `IconData` entries).
- **State**: `selectedIndex`, `currentCity` (default `'Phnom Penh'`), `currentAddress` (default Khmer Monivong Blvd address).
- **Features**:
  - Top `AppBar` (visible only on tab 0) opens `SetLocationScreen` and updates `DummyData.userProfile['address']` when a `LocationItem` is returned.
  - Notification icon displays live unread count badge via `DummyData.getUnreadNotificationCount()`.
  - Rounded dark-green welcome header displaying `assets/img/gdoctor.png`.
  - Horizontal shift selector passing `initialShift` to `AvailableTimeScreen`.
  - 3×3 bordered `GridView` menu routing to 9 screens.
  - 4-item fixed `BottomNavigationBar`.

### `lib/component/set_location.dart`
- **Classes**: `LocationItem`, `SetLocationScreen`, `_BubbleTailPainter`, `_RedMapPin`, `_MockMapCanvas`, `_HighwayBadge`, `_PhnomPenhMapPainter`.
- **Preset Locations (9)**: Phnom Penh, Wat Phnom, Royal Palace, Central Market (Psar Thmei), Independence Monument, Sisowath Quay (Riverside), Battambang, Siem Reap, Kampot.
- **Features**:
  - Custom vector map canvas built with `_PhnomPenhMapPainter` (roads, Tonle Sap/Mekong river, parks, grid) and `_HighwayBadge` shields (`1`, `4`, `5`).
  - Pan gestures clamped to `[-220.0, 220.0]` with nearest-preset snapping within distance `< 55`.
  - Zoom controls clamped between `0.75` and `2.4`.
  - Search bar with focus-driven autocomplete suggestions list.
  - Recenter button resetting to Phnom Penh.
  - Confirm button returns the selected `LocationItem` via `Navigator.pop(context, _selectedLocation)`.

### `lib/component/doctor.dart`
- **Primary Widget**: `doctor` (`StatefulWidget`).
- **Features**:
  - Live search filtering `DummyData.doctors` by `name` or `specialization`.
  - Cards showing network portrait (with fallback icon), specialization, experience, rating, fee, and **Book Appointment** button.
  - Tapping a card opens a modal bottom sheet (`openDoctorDetailModal`) with full bio, phone number, and **Book Appointment Now** button.
  - Both booking CTAs pass `selectedDoctor: item` to `bookingappointment`.

### `lib/component/departments.dart`
- **Primary Widget**: `DepartmentsScreen` (`StatefulWidget`).
- **Features**:
  - 2-column `GridView` displaying all 8 departments from `DummyData.departments` with themed circular icons, description, and configured `doctorCount`.
  - Tapping a department opens a bottom sheet listing matching doctors from `DummyData.doctors` (filtered by `departmentName` or `departmentId`) with quick-book actions.

### `lib/component/available_time.dart`
- **Primary Widget**: `AvailableTimeScreen` (`StatefulWidget`, optional `initialShift`).
- **Shift Slots Map**:
  - `Morning`: `08:00 AM`, `09:00 AM`, `10:00 AM`, `11:00 AM`
  - `Afternoon`: `01:00 PM`, `02:00 PM`, `03:00 PM`, `04:00 PM`
  - `Evening`: `05:00 PM`, `06:00 PM`, `07:00 PM`
  - `Night`: `08:00 PM`, `09:00 PM`, `10:00 PM`
- **Features**:
  - Horizontal `FilterChip` bar (`All`, `Morning`, `Afternoon`, `Evening`, `Night`).
  - Lists matching doctors with available days, shifts, and interactive `ActionChip` time slots that push `bookingappointment`.

### `lib/component/bookingappointment.dart`
- **Primary Widget**: `bookingappointment` (`StatefulWidget`, optional `selectedDoctor`).
- **Default Doctor Fallback**: If `selectedDoctor` is `null`, defaults to Dr. John Smith (Cardiologist, `$25`, Cardiology).
- **UI Builders**:
  - `buildInlineCalendar()` — Interactive month calendar with previous/next month navigation and day selection.
  - `buildStatusRow()` / `buildTogglePill()` — Toggle between `From` (default `09:00 AM`) and `To` (default `09:30 AM`) times.
  - `buildWheelTimePicker()`, `wheelHighlightBox()`, `buildSingleWheel()` — Synchronized 3-column wheel picker (Hour 1–12, Minute 00–59, AM/PM) using `FixedExtentScrollController`.
  - `isSyncingWheels` and `syncVersion` prevent feedback loops during programmatic wheel animation.
- **Validation & Submission**:
  - Ensures end time (`toTime`) is strictly after start time (`fromTime`).
  - Displays confirmation `AlertDialog` with doctor, date, time range, fee, and note.
  - On confirm: inserts a new `Upcoming` entry via `DummyData.addAppointment(...)`, inserts an unread `Appointment Booked` notification directly into `DummyData.notifications`, shows a `SnackBar`, and pops back.

### `lib/component/my_appointments.dart`
- **Primary Widget**: `MyAppointments` (`StatefulWidget`).
- **Features**:
  - Search input filtering by doctor name or specialization.
  - Status filter pills (`All`, `Upcoming`, `Completed`, `Cancelled`).
  - Actions: **Cancel** (`DummyData.cancelAppointment`), **Reschedule** (chained `showDatePicker` + `showTimePicker`, calls `DummyData.rescheduleAppointment`), and **Delete** (`DummyData.deleteAppointment`).
  - Extended `FloatingActionButton` (**Book New**) pushing `bookingappointment`.

### `lib/component/appointment_history.dart`
- **Primary Widget**: `AppointmentHistoryScreen` (`StatefulWidget`).
- **Features**:
  - Displays only `Completed` and `Cancelled` appointments with filter (`All`, `Completed`, `Cancelled`).
  - Shows consultation note if present.
  - `Completed` items show a **Review** button opening a 5-star rating & feedback dialog (shows confirmation `SnackBar`).
  - All items show a **Re-book** button navigating to `bookingappointment`.

### `lib/component/medical_records.dart`
- **Primary Widget**: `MedicalRecordsScreen` (`StatefulWidget`).
- **Features**:
  - Search by record title or doctor name; filter by category (`All`, `Lab Report`, `Prescription`, `X-Ray`, `Doctor Note`).
  - Category-specific icons (`biotech`, `medication`, `camera`, `description`).
  - **Add Medical Record** modal bottom sheet appending to `DummyData.medicalRecords` with generated timestamp ID, current date, and default file size `'1.5 MB'`.
  - Detail preview dialog with simulated **Download** `SnackBar`.
  - **Delete** confirmation dialog calling `DummyData.deleteMedicalRecord`.

### `lib/component/messages.dart`
- **Widgets**: `MessagesScreen` and `ChatDetailScreen` (`chatData` parameter).
- **Features**:
  - Searchable conversation list showing doctor avatar, green online indicator, specialization, last message preview, timestamp, and unread badge.
  - Opening a chat resets `unreadCount` to `0`.
  - `ChatDetailScreen` appends user messages immediately, updates `lastMessage` and `time` (`'Just now'`), and triggers a simulated doctor reply after 1 second.

### `lib/component/notifications.dart`
- **Primary Widget**: `NotificationsScreen` (`StatefulWidget`).
- **Features**:
  - Filter pills: `All`, `Unread`, `Appointments` (`type` is `'appointment'` or `'reminder'`), `System`.
  - Overflow `PopupMenuButton` with **Mark All Read** and **Clear All** (with confirmation dialog).
  - Tapping a notification marks it as read (`item['isRead'] = true`).

### `lib/component/profile.dart`
- **Primary Widget**: `ProfileScreen` (`StatefulWidget`).
- **Features**:
  - Header card showing user details from `DummyData.userProfile` and live summary counters (total appointments, completed appointments, medical records).
  - **Personal Details** / Edit Profile dialog updating `name`, `email`, `phone`, and `address` in `DummyData.userProfile`.
  - **Medical History** dialog showing blood group, age, gender, address, and emergency contact.
  - **Payment Methods** placeholder `SnackBar` (ABA Pay / Visa).
  - **Settings** tile navigating to `SettingsScreen`.
  - **Help & Support** dialog displaying hotline (`1800-200-888`), emergency (`119`), and email (`support@doctorappointment.com`).
  - **Logout** confirmation dialog showing confirmation `SnackBar`.

### `lib/component/settings.dart`
- **Primary Widget**: `SettingsScreen` (`StatefulWidget`).
- **Local State (not persisted)**: `pushNotifications` (`true`), `emailReminders` (`true`), `darkMode` (`false`), `soundEnabled` (`true`).
- **Live Localization**: Language picker updates `AppTranslate.setLanguage(...)` (`English` / `Khmer (ភាសាខ្មែរ)`), immediately rebuilding all open screens via `LanguageScope`.
- **Features**:
  - Toggle switches for notifications, email reminders, sound & vibration, and dark theme.
  - Language picker dialog (`English`, `Khmer (ភាសាខ្មែរ)`) wired to `lib/translate/app_translate.dart`.
  - Privacy Policy and Terms of Service dialogs.
  - Static app version info (`Version 1.0.0+1 (Build 2025)`).

---

## 6. Data Layer & Models

All application data lives in static mutable collections inside `DummyData` (`lib/data/dummy_data.dart`), plus the immutable `LocationItem` value class (`lib/component/set_location.dart`).

### `LocationItem` Fields
| Field | Type | Description |
| :--- | :--- | :--- |
| `title` | `String` | Display name of city/landmark |
| `subtitle` | `String` | Country or region label |
| `fullAddress` | `String` | Full address written to `userProfile['address']` |
| `shortAddress` | `String` | Compact label shown in Home `AppBar` |
| `mapOffset` | `Offset` | Anchor coordinate on `_MockMapCanvas` |

### `DummyData` Collections

| Collection | Initial Count | Key Schema |
| :--- | :---: | :--- |
| `userProfile` (`Map<String, dynamic>`) | 1 | `name`, `email`, `phone`, `gender`, `age`, `bloodGroup`, `address`, `emergencyContact` |
| `doctors` (`List<Map>`) | 6 | `id`, `name`, `specialization`, `departmentId`, `departmentName`, `experience`, `rating`, `price`, `image`, `phone`, `about`, `shifts`, `availableDays` |
| `departments` (`List<Map>`) | 8 | `id`, `name`, `icon` (`IconData`), `description`, `doctorCount`, `color` (`Color`) |
| `appointments` (`List<Map>`) | 4 | `id`, `doctorName`, `doctorSpecialization`, `doctorImage`, `date`, `fromTime`, `toTime`, `shift`, `status` (`Upcoming` / `Completed` / `Cancelled`), `note`, `fee`, `department` |
| `notifications` (`List<Map>`) | 4+ | `id`, `title`, `message`, `time`, `isRead`, `type` (`appointment` / `medical` / `reminder` / `system`), `icon` (`IconData`) |
| `medicalRecords` (`List<Map>`) | 4 | `id`, `title`, `doctorName`, `date`, `category`, `fileSize`, `notes` |
| `messages` (`List<Map>`) | 3 | `id`, `doctorId`, `doctorName`, `doctorSpecialization`, `doctorImage`, `lastMessage`, `time`, `unreadCount`, `chatHistory` (`List<{sender, text, time}>`) |

### `DummyData` Helper Methods
- `addAppointment(Map<String, dynamic> newAppointment)` — inserts at index `0`.
- `cancelAppointment(int id)` — sets `status = 'Cancelled'`.
- `rescheduleAppointment(int id, String newDate, String newFrom, String newTo)` — updates date/time and sets `status = 'Upcoming'`.
- `deleteAppointment(int id)` — removes matching appointment.
- `addMedicalRecord(Map<String, dynamic> record)` — inserts at index `0`.
- `deleteMedicalRecord(int id)` — removes matching record.
- `markNotificationRead(int id)` — sets `isRead = true` for matching notification.
- `clearAllNotifications()` — empties `notifications`.
- `getUnreadNotificationCount()` — counts entries where `isRead == false`.

> **Note**: Because all state is stored in memory, any edits, new bookings, chat messages, or medical records reset when the app restarts.

---

## 7. Design System & Assets

### Color Palette
| Token / Usage | Value | Where Used |
| :--- | :--- | :--- |
| Primary Brand Green | `Color(0xFF1B5E20)` / `Colors.green[900]` | AppBars, buttons, chips, active nav, chat bubbles |
| Location Header Green | `Color(0xFF1B6B28)` / `Color(0xFF1B7A2C)` | `SetLocationScreen` |
| Destructive / Alert Red | `Color(0xFFEF5350)` / `Colors.red` | Cancel actions, validation errors, unread dot |
| Screen Background | `Color(0xFFF8F9FA)` / `Color(0xFFF4F6F8)` | Secondary screens & chat view |
| Input / Neutral Surface | `Color(0xFFF0F1F2)` | Booking controls & message input |

### Assets
- **Local Assets** (`pubspec.yaml`):
  - `assets/fonts/Siemreap-Regular.ttf` & `assets/fonts/Siemreap-Bold.ttf` — Registered as font family `'Khmer OS Siemreap'` (v8.00 from `danhhong/Siemreap` with complete OpenType `abvs`, `blwf`, `clig`, `pref`, `pstf` shaping tables) and applied globally via `ThemeData(fontFamily: 'Khmer OS Siemreap')` in `lib/main.dart`.
  - `assets/img/gdoctor.png` — Used in the Home welcome banner.
  - `assets/img/doctor.png` — Bundled in `assets/img/` but currently not referenced in `lib/`.
- **Remote Images**: Doctor portraits load via `Image.network` / `NetworkImage` from `https://randomuser.me/api/portraits/...` (with fallback `Icons.person` error builders on most cards).

---

## 8. Platform Configuration

### Android (`android/app/`)
- **Application ID / Namespace**: `com.example.assflutter`
- **App Label**: `assflutter` (`AndroidManifest.xml`)
- **Java / Kotlin Target**: Java 17 (`JavaVersion.VERSION_17`, `JvmTarget.JVM_17`)
- **SDK Versions**: Inherited from Flutter (`flutter.compileSdkVersion`, `flutter.minSdkVersion`, `flutter.targetSdkVersion`, `flutter.ndkVersion`)
- **Signing**: Release build currently uses debug signing config (`TODO` placeholder in `build.gradle.kts`).
- **Permissions**: No explicit `<uses-permission android:name="android.permission.INTERNET"/>` is declared in `src/main/AndroidManifest.xml` (required for release Android builds to fetch `randomuser.me` network images; debug builds inherit it from `src/debug/AndroidManifest.xml`).

### Other Platforms
- Desktop runners exist for `linux/`, `macos/`, and `windows/`.
- No `ios/` or `web/` platform directories are present in the repository (though `.metadata` lists `ios/Runner.xcodeproj/project.pbxproj` under `unmanaged_files`).

---

## 9. CI/CD Automation

### Telegram Push Notification (`.github/workflows/telegram.yml`)
- **Triggers**: Every `push` to any branch (`"**"`) and manual `workflow_dispatch`.
- **Runner**: `ubuntu-latest` (`contents: read` permission).
- **Required GitHub Secrets**:
  - `TELEGRAM_BOT_TOKEN` — Validated against regex `^[0-9]+:[A-Za-z0-9_-]+$`.
  - `TELEGRAM_CHAT_ID` — Validated against regex `^-?[0-9]+$`.
- **Behavior**: Sends a formatted notification containing repository name, actor, branch, timestamp in `Asia/Phnom_Penh`, commit message, and repository URL via the Telegram Bot `sendMessage` API.
- **Note**: The workflow currently does not run `flutter analyze`, `flutter test`, or build steps.

---

## 10. Getting Started

### Prerequisites
- Flutter SDK compatible with Dart `^3.13.4`
- Android Studio / VS Code with Flutter & Dart plugins
- An Android emulator, connected device, or desktop toolchain

### Setup & Run Commands

```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run the app on a connected device/emulator
flutter run

# 4. Build a debug or release APK (Android)
flutter build apk --debug
flutter build apk --release
```

---

## 11. Testing & Static Analysis

- **Linter Config**: `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` and excludes `build/**`, `android/**`, `windows/**`, `macos/**`, and `linux/**`.
- **Widget Tests**: `test/widget_test.dart` still contains the default Flutter template counter smoke test (asserting `0` / `1` and tapping `Icons.add`), which does not match `MyApp` (`home`).

---

## 12. Known Limitations & Improvement Opportunities

1. **Outdated Widget Test**: `test/widget_test.dart` fails against the current `home()` screen and should be replaced with smoke tests covering navigation, booking, and filtering.
2. **Dark Mode Is UI-Only**: `SettingsScreen` toggles `darkMode` in local state without wiring it to `MaterialApp.themeMode`. *(Language switching is live via `lib/translate/`; persisting the chosen language across restarts requires local storage.)*
3. **No Data Persistence / Backend**: All state resets on restart because `DummyData` is in-memory only. Introducing local storage (`shared_preferences` / `sqflite`) or a REST/Firebase backend would persist user data.
4. **Lost Doctor Context in Two Routes**:
   - In `available_time.dart`, tapping a time-slot chip pushes `const bookingappointment()` without passing `selectedDoctor` or the chosen shift/time.
   - In `appointment_history.dart`, tapping **Re-book** pushes `const bookingappointment()` without pre-filling the previous doctor.
5. **Departments Count Mismatch**: `DummyData.departments` lists static `doctorCount` totals (e.g., Cardiology: 4, Pediatrics: 5), while `DummyData.doctors` contains only 6 doctors total (1 per department for IDs 1–6, and 0 for Ophthalmology and General Medicine).
6. **Review Submission Not Persisted**: Submitting a star rating in `AppointmentHistoryScreen.showReviewDialog` displays a `SnackBar` without storing the review or updating the doctor's rating.
7. **Chat Avatar Network Error Handling**: `ChatDetailScreen` uses `CircleAvatar(backgroundImage: NetworkImage(...))` without an `onBackgroundImageError` handler, and Android release builds require `INTERNET` permission in `android/app/src/main/AndroidManifest.xml`.
8. **Missing `iOS` / `Web` Targets & Generic Naming**: Package/app label remain `assflutter` / `com.example.assflutter`, and `doctor` / `home` / `bookingappointment` class names use lowercase instead of Dart `UpperCamelCase`.
9. **Unused Asset**: `assets/img/doctor.png` is bundled via `pubspec.yaml` but unused in Dart code.
