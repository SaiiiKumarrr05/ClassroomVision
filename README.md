# Classroom Vision

Video-based QR assessment and automated grading for teachers.

A teacher records one continuous video while panning across a classroom. Each student holds a unique QR placard (A, B, C or D) for their answer. The app extracts frames, decodes the QR codes, matches them to students and questions, grades the responses against the answer key, and exports the results.

> **Status: working MVP, under active development.** The mobile app is the current focus. The backend, web dashboard and advanced computer vision are planned but not built yet. See [Current limitations](#current-limitations).

---

## Features

**Classes and students**
- Create classes and manage a roster of up to 50 students
- Import students from CSV (`Name, Roll Number, Student ID`)
- Search, edit and remove students

**QR placards**
- Four unique placards per student (A/B/C/D)
- Tokens are versioned and hashed, so a QR never contains the raw student ID
- Print-ready PDF export of all placards

**Assessments**
- Assessment builder with questions, four options each, and an answer key
- Marks per question and negative marking
- Edit questions after creation

**Video capture**
- Rear-camera preview with a framing grid
- Silent video recording with an elapsed timer
- Question transition markers (Q1, Q2, ...) tied to video timestamps
- Saves the MP4 and a JSON metadata file locally

**Video processing**
- Frame extraction at 5, 10 or 15 FPS (default 10) as JPEG
- Timestamped output folders, so earlier runs are never overwritten
- QR detection on every extracted frame, including multiple QR codes per frame
- Majority voting across repeated sightings of the same placard
- Tied or conflicting responses are held back for manual review
- Unknown QR payloads and failed frames are counted and reported

**Review and grading**
- Manual review screen with A / B / C / D / No response per student and question
- Automated grading: correct, incorrect and unanswered counts, scores and percentages
- Results history that persists after the app is closed
- Class performance view with per-student breakdown and question-wise accuracy

**Export**
- PDF report (class info, averages, student scores, question-wise breakdown, review flags)
- JSON exports: `frames_manifest.json`, `qr_scan_report.json`, `graded_results.json`, `scan_diagnostics.json`
- Optional upload of the JSON files to a receiver on your computer over local Wi-Fi

---

## How it works

1. Create or select a class and add the roster.
2. Generate and print the QR placards. Give each student their four cards.
3. Create an assessment and enter the answer key.
4. Open **Prepare classroom scan**, choose the class and assessment, then start video capture.
5. Pan slowly across the room. Tap **Mark transition** right after students switch placards for the next question.
6. Stop and save the recording.
7. Open video processing, choose the frame rate and extract frames.
8. Scan the frames for QR codes. Review any conflicts or missing answers.
9. Confirm the answers. The app grades them and opens the results.
10. Export a PDF or JSON.

### QR payload format

```
CV1|<option>|<sha256 digest>
digest = sha256("CV1|<className>|<studentId>|<option>")
```

The app recomputes the token for each enrolled student and option and matches scanned payloads against that set. Payloads that match nothing are counted as unknown.

---

## Tech stack

**Current (mobile app)**

| Area | Choice |
| --- | --- |
| Framework | Flutter (Dart `^3.12.2`) |
| QR generation | `qr_flutter` |
| QR scanning / frame analysis | `mobile_scanner` |
| Camera and video | `camera`, `video_player`, `video_thumbnail` |
| PDF | `pdf`, `printing` |
| Hashing | `crypto` |
| Local storage | `shared_preferences`, `path_provider` |

**Planned**

- Teacher web dashboard: Next.js + TypeScript
- Backend API: Node.js + TypeScript
- Database and auth: Supabase (PostgreSQL + Auth)
- Computer vision service: Python + OpenCV
- Object detection and tracking: YOLO, SORT/Kalman filtering, Hungarian assignment

---

## Repository layout

```
ClassroomVision/
├── mobile/            # Flutter application
│   ├── lib/main.dart  # App source
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
└── .gitignore
```

---

## Getting started

### Prerequisites

- Flutter SDK with Dart `^3.12.2`
- Xcode (for iOS) and/or Android Studio / Android SDK (for Android)
- A physical device is strongly recommended. Camera recording and QR decoding are not meaningful on a simulator.

### Run

```bash
git clone https://github.com/SaiiiKumarrr05/ClassroomVision.git
cd ClassroomVision/mobile
flutter pub get
flutter devices
flutter run
```

### Android setup

In `mobile/android/app/src/main/AndroidManifest.xml`, add these above the `<application>` element:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
```

To allow plain HTTP to a receiver on your local network during development, add this inside the opening `<application ...>` tag:

```xml
android:usesCleartextTraffic="true"
```

Use this for local development only.

If the phone is not detected:

```bash
adb kill-server
adb start-server
adb devices
```

Enable USB debugging on the phone, unlock it, set USB mode to File Transfer, and accept the authorization prompt.

### iOS setup

Open `mobile/ios/Runner.xcworkspace` in Xcode, select your development team under **Signing & Capabilities**, and make sure `Info.plist` contains camera and microphone usage descriptions. A local-network or HTTP exception may also be needed if you use the JSON receiver.

---

## Exporting JSON to your computer

Video processing can send the generated JSON files to a small HTTP receiver running on your computer. Both devices must be on the same Wi-Fi network.

- The app posts each file to `http://<computer-ip>:<port>/upload/<filename>`
- Only these filenames are used: `frames_manifest.json`, `qr_scan_report.json`, `graded_results.json`, `scan_diagnostics.json`
- The receiver should validate the JSON and save it to an `exports/` directory

Enter the receiver address in the app, for example `http://192.168.1.25:8765`. The receiver script is not included in this repository yet.

---

## Design

The interface uses a light theme only, with a consistent design system.

| Token | Value |
| --- | --- |
| Primary | `#3157D5` |
| Background | `#F6F8FC` |
| Surface | `#FFFFFF` |
| Primary text | `#17243B` |
| Secondary text | `#738096` |
| Success | `#16A477` |
| Warning | `#E9A23B` |
| Error | `#D9534F` |
| Border | `#E7EBF2` |

---

## Current limitations

Please read these before relying on the results.

- QR codes are decoded from extracted frames and consolidated by majority voting. There is **no** YOLO-based student or card detection, **no** SORT/Kalman tracking, **no** Hungarian assignment, and **no** perspective correction or CLAHE preprocessing.
- Small, blurry, covered, overlapping or distant placards may not decode.
- Detection accuracy with a full class of 50 students has **not** been established. It needs testing in a real classroom.
- "No response detected" means no valid placard was decoded. It is not confirmation that a student was absent.
- Grades use the detected placard per student and question. Conflicts and missed detections should be reviewed before results are treated as final.
- Data is stored locally on the device. There is no sync, accounts or backend yet.
- Not every feature has been revalidated on both Android and iOS after the latest UI redesign.

---

## Roadmap

1. Stabilize the mobile build on Android and iOS
2. Validate the full video-to-results workflow on physical devices
3. Improve QR detection at classroom distances (frame sampling, image quality, perspective correction)
4. Add real student/card tracking and better association of cards to students and question timestamps
5. Test with a realistic class of up to 50 students
6. Node.js/TypeScript API with Supabase and authentication, syncing students, assessments, placard hashes and results
7. Next.js teacher dashboard

---

## Author

Saikumar Potturi
GitHub: [@SaiiiKumarrr05](https://github.com/SaiiiKumarrr05)

## License

No license has been chosen yet. Until one is added, all rights are reserved.
