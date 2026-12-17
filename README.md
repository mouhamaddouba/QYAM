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

## Getting started

```sh
flutter pub get
flutter run
```
