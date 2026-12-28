# FullFitness

A fitness and simple-meal plan app. A short setup wizard turns a person's stats, goals, schedule, equipment, kitchen comfort and food rules into daily workouts, meals and check-ins.

## Stack

| Layer | Choice |
| --- | --- |
| App | Flutter (Dart) for iOS, Android and web |
| UI | Material 3, Roboto, light and dark themes from the FullFitness design tokens |
| State | Riverpod |
| Navigation | go_router |
| Backend | Firebase: Authentication, Cloud Firestore (push notifications to come) |
| Meal data | `assets/data/meals.json`, generated from the Meal Library sheet |

## First-time setup

1. Install Flutter (stable channel) and run `flutter doctor`.
2. Add the platform folders. This keeps everything already in `lib/` and `test/`:

   ```sh
   flutter create --platforms=android,ios,web --org com.shewhocodes --project-name fullfitness .
   ```

   `--project-name` is needed because the folder name has capitals, which Dart package names don't allow. Don't forget the `.` at the end.

3. Get packages: `flutter pub get` (optionally `flutter pub upgrade --major-versions` to move to the newest releases).
4. Connect Firebase. FlutterFire needs the Firebase CLI, signed in:

   ```sh
   npm install -g firebase-tools    # or the standalone installer from firebase.google.com/docs/cli
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure            # pick or create the FullFitness project; overwrites lib/firebase_options.dart
   ```

   On Windows, if `flutterfire` is "not recognized", add Dart's global tools folder to your PATH (PowerShell):

   ```powershell
   [Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path","User") + ";$env:LOCALAPPDATA\Pub\Cache\bin", "User")
   ```

   then open a new terminal. Or run it without PATH changes: `dart pub global run flutterfire_cli:flutterfire configure`.

   In the Firebase console, turn on Authentication (Email/Password, Google) and Cloud Firestore, then deploy the rules: `firebase deploy --only firestore:rules`.
   Until this step is done the app runs offline and logs "Firebase not configured yet".
5. Run it: `flutter run -d chrome`, or pick an emulator or device.
6. Tests: `flutter test`.

## Updating the meal library

The Meal Library sheet is the source of truth. Export its **Meals** tab as CSV, then:

```sh
dart run tool/import_meals.dart ~/Downloads/meals.csv
```

This rewrites `assets/data/meals.json`. The repo ships with 9 sample meals; run the import to bring in all 32.

## Project layout

```
lib/
  main.dart                 Firebase init (optional) + ProviderScope
  app.dart                  MaterialApp.router with light/dark themes
  router.dart               /welcome, /setup, /home
  theme/app_theme.dart      Material 3 color tokens and component styles
  features/
    wizard/                 12-step setup wizard
      wizard_answers.dart   answers collected so far
      wizard_controller.dart
      models/               answer models: AboutYou, HealthSafety, PlanSchedule, EquipmentSetup, WorkoutPrefs, FoodPrefs, MealTiming, DietRules, RewardPrefs, CoachingPrefs
      wizard_steps.dart     page order; a step can span several pages
                            built: About you (1), Health & safety (2), Goals (3), Plan & schedule (4), Equipment (5), Workout preferences (6), Food (7), Fasting & meal times (8), Diet rules (9), Rewards (10), Motivation & check-ins (11)
      screens/              Welcome, wizard shell (progress, Back/Continue gating)
      steps/                one widget per page
      widgets/              ChoiceCard, StepHeader, Question, NoticeCard, chips, NumberField
    safety/                 SafetyProfile: age gates, clearance, Gentle mode, deficit/fasting rules
    meals/                  Meal model, comfort levels, filtering, loader
    home/                   placeholder "Today" screen
tool/import_meals.dart      sheet CSV → meals.json
firestore.rules             per-user access rules
```

## Design sources

- Design doc: FullFitness — Setup Wizard Design (Claude project "FullFitness")
- Screens: FullFitness Setup Wizard design canvas
- Meals: FullFitness Meal Library sheet

## Next up

- Build the remaining wizard steps from the design doc, reading `SafetyProfile` for what each step may offer.
- Save wizard answers to Firestore under `/users/{uid}`.
- Plan generator: daily workouts and meals from the answers.
