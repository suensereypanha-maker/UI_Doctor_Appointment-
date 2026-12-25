# Doctor Appointment App (`assflutter`)

A Flutter UI application for browsing doctors and departments, booking appointments with an interactive calendar and time-wheel picker, consulting doctors via chat, managing medical records, and picking clinic/user locations on a custom vector map.

> **Full Technical Documentation:** See [DOCUMENTATION.md](DOCUMENTATION.md) for architecture diagrams, screen-by-screen references, data schemas, CI/CD setup, platform config, and known limitations.

## Features

- **Home Dashboard** — Welcome header, location picker, unread notifications badge, shift quick-links (`Morning`, `Afternoon`, `Evening`, `Night`), and a 3×3 menu grid.
- **Location Picker** — Custom-painted Phnom Penh map with pan/zoom, search suggestions, highway badges, and preset Cambodia locations.
- **Doctors & Departments** — Searchable doctor directory with detail modals and a 2-column specialty departments grid.
- **Appointment Booking** — Inline month calendar, synchronized 3-wheel `From`/`To` time picker, notes, fee preview, and instant notification creation.
- **Appointments & History** — Filter/search appointments, reschedule, cancel, delete, review completed visits, and re-book.
- **Consultations (Chat)** — Searchable doctor chat list with unread counts and simulated replies.
- **Medical Records** — Searchable, category-filtered records vault with add/view/delete actions.
- **Notifications, Profile & Settings** — Filtered alerts, editable profile summary, preferences toggles, and live English/Khmer language switching.

## Project Structure

```text
lib/
├── main.dart                     # App entry point (LanguageScope -> MyApp -> home)
├── data/
│   └── dummy_data.dart           # In-memory mock data & CRUD helper methods
├── translate/                    # English / Khmer translation folder
│   ├── app_translate.dart        # Language controller, helpers & LanguageScope
│   ├── en.dart                   # English strings
│   └── km.dart                   # Khmer (ភាសាខ្មែរ) strings
└── component/                    # All screens and custom UI widgets (13 files)
assets/img/                       # Local images (gdoctor.png, doctor.png)
test/widget_test.dart             # Widget test file
.github/workflows/telegram.yml    # GitHub push -> Telegram notification workflow
```

## Getting Started

**Requirements:** Flutter SDK compatible with Dart `^3.13.4`.

```bash
flutter pub get
flutter analyze
flutter run
```

## Notes

- All data is stored in memory via `DummyData` and resets on app restart.
- Android (`com.example.assflutter`), Linux, macOS, and Windows targets are included in this repository.
- See [DOCUMENTATION.md](DOCUMENTATION.md#12-known-limitations--improvement-opportunities) for current caveats (outdated template test, UI-only dark mode toggle, and static department counts).
