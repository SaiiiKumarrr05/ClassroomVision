# Classroom Vision — Update 6

## What's new
- Automatic grading when a scan is finished.
- Correct, incorrect, unanswered and absent classifications.
- Configurable positive and negative marks are applied from the assessment.
- Class performance summary: average percentage, present/absent counts, response count and scan anomalies.
- Individual student scores and per-question captured answers.
- Local result history saved with `shared_preferences`; results remain on this device after app restart.
- Existing live QR scanning and assessment workflow retained.

## Install

From the Flutter app directory (`~/Projects/ClassroomVision/mobile`), run:

```bash
flutter pub add shared_preferences
flutter pub get
```

## Replace the app source

1. Make a backup of `lib/main.dart`.
2. Replace `lib/main.dart` with the `lib/main.dart` included in this update.
3. Keep your existing `test/widget_test.dart` unchanged.

## Format, analyze and test

```bash
dart format lib/main.dart
flutter analyze
flutter test
```

## Run on your iPhone

```bash
flutter devices
flutter run -d YOUR_DEVICE_ID
```

## Test Update 6

1. Open an assessment and ensure every question has a correct answer selected.
2. Launch the live scanner.
3. Scan different students' placards for Q1.
4. Tap **Next question**, then scan responses for the next question.
5. Finish the scan.
6. Return to the dashboard and open the **Results** tab.
7. Open the saved assessment to inspect class average, attendance, scores and per-question answers.
8. Fully close and reopen the app, then check that the result remains in Results history.

## Grading rules

- Correct response: adds the assessment's configured marks per question.
- Incorrect response: subtracts the configured negative marks.
- Unanswered question: zero marks.
- Absent student: no placard response was captured for any question.
- Present student: at least one response was captured.

Class average is calculated across students detected as present in that scan.

## Current limitations

- Results are stored locally on this device only. They are not synced to Supabase or another device.
- Classes, students and assessment definitions are still prototype in-memory data; this update persists completed results only.
- The scanner still reads live QR placards. Continuous video recording, frame extraction, multi-object tracking and offline video processing are not implemented in this update.
- A student with no captured placard response is classified as absent; the app cannot independently verify physical attendance.
