# Qyam: School Management App

A Flutter app for schools, with separate experiences for **students** and **teachers**: classes, exams, payments, attendance and late records, notifications and profiles, in Arabic and English.

## Features

**Student dashboard**
- Classes
- Exams and results
- Payments
- Attendance record
- Notifications and profile

**Teacher dashboard**
- Classes
- Exams
- Late-arrival records
- Payments
- Profile

## Architecture

Feature-first **Clean Architecture**: every feature is split into `data`, `domain` and `presentation` layers, with shared code in `core`.

```
lib/app/
├── core/            # network, error handling, storage, themes, translations, use cases
├── features/
│   ├── auth/
│   ├── student_dashboard_exams/
│   │   ├── data/          # models, remote data source, repository implementation
│   │   ├── domain/        # entities, repository contract, use cases
│   │   └── presentation/  # controllers, screens, widgets
│   └── ...
├── global_widgets/
└── routes/
```

- Errors are returned as `Either<Failure, T>` (dartz), so every screen handles success and failure explicitly.
- Network calls go through one Dio client with connectivity checks and typed network responses.

## Tech stack

Flutter · Dart · GetX · Dio · dartz · Equatable · GetStorage · flutter_screenutil · table_calendar · image_picker / image_cropper · cached_network_image · Arabic/English localization

## Design and motion

- Indigo and teal palette with full light and dark color schemes.
- Depth page transitions: the new page glides in while the old one sinks back.
- Liquid bottom bar, day picker and exam tabs: the indicator stretches like a drop
  (two springs) and the active tab widens to show its label.
- List cards surface with a staggered blur-in and sink under the finger.
- Circular reveal from the finger when switching theme or language.
- Shimmer skeletons, an orbit loader, an animated splash with a Hero logo.
- Live class card (pulse, progress, minutes left), grade rings, exam countdowns,
  payment and attendance summaries.

Motion constants live in `lib/app/core/animations/app_motion.dart`.

## Backend

The original API server is offline. By default the app serves realistic data
from `MockDatabase` without any server, so it runs out of the box. A standalone
server with the same contract is in [`backend/`](backend/README.md).

Demo accounts: student `0911111111`, teacher `0922222222`, password `123456`.

## Getting started

```sh
flutter pub get
flutter run                                   # mock data, no server needed
flutter run --dart-define=USE_MOCK_API=false  # the real server
flutter test
```
