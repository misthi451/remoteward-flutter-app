# RemoteWard — Employee/Lead Manager (Flutter)
**RemoteWard assignment · Misthi Jain**

Flutter app with **BLoC** state management, **Google Sign-In via Firebase
Auth**, **SQLite** local storage, and **CSV export/import**.

## Features
- Google Sign-In (Firebase Auth); auth state drives routing
  (login ↔ employee list) through `AuthBloc`.
- Employee/lead CRUD in SQLite (sqflite): add, edit, swipe-to-delete, search.
- **CSV export**: generates a CSV file and opens the share sheet.
- **CSV import**: pick a `.csv` file; rows are bulk-inserted in one
  transaction (duplicate emails replace existing rows).
- Form validation (required fields, email format, numeric salary).

## Architecture
```
lib/
  bloc/       AuthBloc, EmployeeBloc (events/states, flutter_bloc + equatable)
  services/   AuthService (Firebase + Google), CsvService (export/import)
  db/         AppDatabase (sqflite CRUD + bulk import)
  models/     Employee (DB row + CSV row mapping)
  screens/    LoginScreen, EmployeeListScreen, AddEmployeeScreen
  main.dart   Firebase init + MultiBlocProvider + auth-gated home
```
UI dispatches BLoC events only; BLoCs call services/DB and emit states.
No business logic in widgets.

## Setup
1. `flutter pub get`
2. **Firebase config** (required for Google Sign-In):
   - Create a Firebase project → add Android/iOS apps.
   - Run `flutterfire configure` (generates `lib/firebase_options.dart`),
     or manually place `google-services.json` (Android, `android/app/`)
     and `GoogleService-Info.plist` (iOS, `ios/Runner/`).
   - Firebase console → Authentication → enable **Google** provider.
   - Add your debug/release **SHA-1** fingerprints (Android) in project settings.
   - Uncomment the `firebase_options` import + `options:` line in `main.dart`.
3. `flutter run`

> Firebase config files are intentionally not committed (they are
> project-specific); everything else runs as-is.

## CSV format
```csv
id,name,email,phone,department,salary,joined_at
1,Misthi Jain,m@example.com,9999999999,Engineering,50000,2026-01-01
```
Export produces exactly this; import expects the same header.

## Tests
```bash
flutter test
```
- `test/employee_bloc_test.dart` — bloc_test + mocktail: load/add/delete flows.
- `test/csv_service_test.dart` — export header/row, import round-trip, malformed rows.
- `test/database_test.dart` — real SQLite (sqflite_common_ffi): CRUD, search, bulk import.

## Notes
- Flutter 3.22 / Dart 3.3+ (`sdk: >=3.3.0 <4.0.0`).
- Employee data is local per device (SQLite); Firebase is used for auth only,
  as per assignment scope.
