<div align="center">

# 👁️ Classroom Vision

### Grade a whole classroom from one video.

Video-based QR assessment and automated grading for teachers.
Pan your phone across the room, and let the app read every student's answer.

<br/>

![Flutter](https://img.shields.io/badge/Flutter-3157D5?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-16A477?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-17243B?style=for-the-badge&logo=apple&logoColor=white)
![Status](https://img.shields.io/badge/Status-MVP%20in%20development-E9A23B?style=for-the-badge)

<br/>

[Features](#-features) ·
[How it works](#-how-it-works) ·
[Getting started](#-getting-started) ·
[Limitations](#-current-limitations) ·
[Roadmap](#-roadmap)

</div>

---

## ✨ Overview

Grading multiple-choice tests for a class of 40 to 50 students is slow. **Classroom Vision** turns it into a single sweep of the camera.

Each student gets four unique QR placards, one each for **A, B, C and D**. For every question, students hold up the placard for their answer while the teacher records a continuous video. The app then extracts frames, decodes the QR codes, matches them to students and questions, resolves repeated sightings by majority vote, flags anything uncertain for review, and grades the class against the answer key.

> [!IMPORTANT]
> Classroom Vision is a **working MVP**. Detection accuracy with a full class of 50 students has not been established yet and needs real-classroom testing. See [Current limitations](#-current-limitations).

---

## 📱 Screenshots

> Add your screenshots to a `docs/screenshots/` folder and update the paths below.

<div align="center">

| Dashboard | Video capture | Processing |
| :---: | :---: | :---: |
| `docs/screenshots/dashboard.png` | `docs/screenshots/capture.png` | `docs/screenshots/processing.png` |

| Review | Results | PDF report |
| :---: | :---: | :---: |
| `docs/screenshots/review.png` | `docs/screenshots/results.png` | `docs/screenshots/report.png` |

</div>

---

## 🚀 Features

<table>
<tr>
<td width="50%" valign="top">

### 🏫 Classes and students
- Manage classes with up to **50 students**
- Import rosters from **CSV**
- Search, edit and remove students

### 🔳 QR placards
- **4 unique placards** per student (A/B/C/D)
- Hashed, versioned tokens. No raw student IDs in the QR
- **Print-ready PDF** of all placards

### 📝 Assessments
- Question builder with four options each
- Answer key, marks per question, negative marking
- Edit questions after creation

</td>
<td width="50%" valign="top">

### 🎥 Video capture
- Rear camera with a framing grid
- Silent recording with live timer
- **Question transition markers** tied to timestamps
- MP4 and JSON metadata saved locally

### 🧠 Processing and review
- Frame extraction at **5, 10 or 15 FPS**
- Multiple QR codes decoded per frame
- **Majority voting** across repeated sightings
- Ties and conflicts held for **manual review**

### 📊 Results and export
- Automated grading with per-student breakdown
- Question-wise accuracy chart
- **PDF** report and **JSON** exports
- Results persist between sessions

</td>
</tr>
</table>

---

## 🔄 How it works

```mermaid
flowchart LR
    A[Create class<br/>and roster] --> B[Generate and<br/>print QR placards]
    B --> C[Build assessment<br/>and answer key]
    C --> D[Record classroom<br/>video]
    D --> E[Mark question<br/>transitions]
    E --> F[Extract frames]
    F --> G[Detect QR codes]
    G --> H[Majority vote]
    H --> I{Conflicts?}
    I -- yes --> J[Manual review]
    I -- no --> K[Grade]
    J --> K
    K --> L[Results, PDF, JSON]
```

**In the classroom**

1. Students sit with their four placards.
2. Start recording and pan slowly across the room.
3. Tap **Mark transition** right after students switch placards for the next question.
4. Stop and save the recording.

**On the phone**

5. Extract frames, then scan them for QR codes.
6. Review any conflicting or missing answers.
7. Confirm. The app grades the class and opens the results.

<details>
<summary><b>🔐 QR payload format</b></summary>

<br/>

```text
CV1|<option>|<sha256 digest>

digest = sha256("CV1|<className>|<studentId>|<option>")
```

The app recomputes the token for every enrolled student and option, then matches scanned payloads against that set. Payloads that match nothing are counted as **unknown QR**.

</details>

---

## 🛠️ Tech stack

| Area | Technology |
| :-- | :-- |
| Framework | Flutter, Dart `^3.12.2` |
| QR generation | `qr_flutter` |
| QR scanning and frame analysis | `mobile_scanner` |
| Camera and video | `camera`, `video_player`, `video_thumbnail` |
| PDF | `pdf`, `printing` |
| Hashing | `crypto` |
| Local storage | `shared_preferences`, `path_provider` |

<details>
<summary><b>🗺️ Planned architecture</b></summary>

<br/>

| Layer | Technology |
| :-- | :-- |
| Teacher dashboard | Next.js + TypeScript |
| Backend API | Node.js + TypeScript |
| Database and auth | Supabase (PostgreSQL + Auth) |
| Computer vision service | Python + OpenCV |
| Detection and tracking | YOLO, SORT/Kalman filter, Hungarian assignment |

</details>

---

## 📂 Repository layout

```text
ClassroomVision/
├── mobile/              # Flutter application
│   ├── lib/main.dart    # App source
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
└── .gitignore
```

---

## ⚡ Getting started

### Prerequisites

- Flutter SDK with Dart `^3.12.2`
- Xcode (iOS) and/or Android Studio with the Android SDK
- A **physical device**. Camera recording and QR decoding are not meaningful on a simulator.

### Run the app

```bash
git clone https://github.com/SaiiiKumarrr05/ClassroomVision.git
cd ClassroomVision/mobile
flutter pub get
flutter devices
flutter run
```

<details>
<summary><b>🤖 Android setup</b></summary>

<br/>

In `mobile/android/app/src/main/AndroidManifest.xml`, add above the `<application>` element:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
```

To allow plain HTTP to a receiver on your local network (development only), add inside the opening `<application ...>` tag:

```xml
android:usesCleartextTraffic="true"
```

**Phone not detected?**

```bash
adb kill-server
adb start-server
adb devices
```

Enable USB debugging, unlock the phone, set USB mode to **File Transfer**, and accept the authorization prompt.

</details>

<details>
<summary><b>🍎 iOS setup</b></summary>

<br/>

1. Open `mobile/ios/Runner.xcworkspace` in Xcode.
2. Select your development team under **Signing & Capabilities**.
3. Make sure `Info.plist` has camera and microphone usage descriptions.
4. If you use the JSON receiver over HTTP, a local-network or HTTP exception may be needed.

</details>

<details>
<summary><b>💻 Exporting JSON to your computer</b></summary>

<br/>

Video processing can send the generated JSON files to a small HTTP receiver on your computer. Both devices must be on the same Wi-Fi network.

- The app posts each file to `http://<computer-ip>:<port>/upload/<filename>`
- Files: `frames_manifest.json`, `qr_scan_report.json`, `graded_results.json`, `scan_diagnostics.json`
- The receiver should validate the JSON and save it to an `exports/` folder

Enter the address in the app, for example `http://192.168.1.25:8765`.

> The receiver script is not included in this repository yet.

</details>

---

## 🎨 Design

A clean, light-only interface inspired by Linear and Stripe.

<div align="center">

![Primary](https://img.shields.io/badge/Primary-%233157D5-3157D5?style=flat-square)
![Success](https://img.shields.io/badge/Success-%2316A477-16A477?style=flat-square)
![Warning](https://img.shields.io/badge/Warning-%23E9A23B-E9A23B?style=flat-square)
![Error](https://img.shields.io/badge/Error-%23D9534F-D9534F?style=flat-square)
![Text](https://img.shields.io/badge/Text-%2317243B-17243B?style=flat-square)
![Muted](https://img.shields.io/badge/Muted-%23738096-738096?style=flat-square)

</div>

---

## ⚠️ Current limitations

Please read these before relying on the results.

- QR codes are decoded from extracted frames and consolidated by majority voting. There is **no** YOLO detection, **no** SORT/Kalman tracking, **no** Hungarian assignment, and **no** perspective correction or CLAHE preprocessing.
- Small, blurry, covered, overlapping or distant placards may not decode.
- Accuracy with a full class of **50 students has not been established**.
- "No response detected" means no valid placard was decoded. It does **not** confirm a student was absent.
- Review conflicts and missed detections before treating grades as final.
- Data is stored **locally on the device**. There is no sync, accounts or backend yet.
- Not every feature has been revalidated on both Android and iOS after the latest UI redesign.

---

## 🧭 Roadmap

- [x] Roster management, QR placard generation and PDF export
- [x] Assessment builder and answer key
- [x] Video capture with question markers
- [x] Frame extraction and QR detection
- [x] Majority voting, manual review and automated grading
- [x] Results history, PDF and JSON export
- [x] Light-theme UI redesign
- [ ] Validate the full workflow on physical Android and iOS devices
- [ ] Improve detection at classroom distances
- [ ] Real student and card tracking
- [ ] Test with a realistic class of up to 50 students
- [ ] Node.js/TypeScript API with Supabase and authentication
- [ ] Next.js teacher dashboard

---

## 👤 Author

**Saikumar Potturi**
GitHub: [@SaiiiKumarrr05](https://github.com/SaiiiKumarrr05)

## 📄 License

No license has been chosen yet. Until one is added, all rights are reserved.

<div align="center">
<br/>

Built with Flutter 💙

</div>
