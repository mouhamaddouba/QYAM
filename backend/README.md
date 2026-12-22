# Qyam mock backend

The original API (`http://104.238.159.155:4041/qiam-api`, ASP.NET) is offline and its
source is not in this repository. This folder gives the app a working backend with the
same contract (`{ succeeded, key, message, pagedList, data }`) and realistic Arabic data.

All the data lives in one pure Dart file shared by the app and this server:
`lib/app/core/network/mock/mock_database.dart`.

## Option 1: no server at all (default)

The app answers its own requests through `MockApiInterceptor`, so `flutter run` shows data
right away, even offline.

## Option 2: run the server

```sh
dart run backend/bin/server.dart          # http://localhost:8080/qiam-api
PORT=4041 dart run backend/bin/server.dart
```

Point the app at it:

```sh
# Android emulator (10.0.2.2 is the host machine)
flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:8080/qiam-api

# iOS simulator / desktop
flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://localhost:8080/qiam-api
```

Docker (from the repository root), handy for any host that runs containers:

```sh
docker build -f backend/Dockerfile -t qyam-mock-api .
docker run -p 8080:8080 qyam-mock-api
```

## Option 3: the real server comes back

```sh
flutter run --dart-define=USE_MOCK_API=false
```

`API_BASE_URL` defaults to the original address, so nothing else is needed.

## Demo accounts

| Role    | Phone        | Password |
|---------|--------------|----------|
| Student | `0911111111` | `123456` |
| Teacher | `0922222222` | `123456` |

On the login screens, tap the demo card to fill them in.

## Endpoints

| Method | Path | Notes |
|--------|------|-------|
| POST | `/api/MobAccounts/Login` | `phoneNumber`, `password` |
| GET | `/api/MobWeekPrograms/GetFiltered` | weekly timetable |
| GET | `/api/MobPayments/GetFiltered` | paged, with totals |
| GET | `/api/MobAttendances/GetFiltered` | `year`, `month`, one record per day |
| GET | `/api/MobTeacherLates/GetFiltered` | paged, `fromDate`, `toDate` |
| GET | `/api/MobExams/GetFilteredStudent` | `status=new|done` |
| GET | `/api/MobExams/GetFiltered` | teacher exams, `status=new|done` |
| GET | `/api/MobNotifications/GetFiltered` | paged |
| POST | `/api/MobUsers/Update` | updates the profile fields |

Every request except login needs `Authorization: Bearer <token from login>`.
