# 🚀 BUØDO — Production Roadmap & Architecture Plan

```text
                      🚀 UPDATED BUØDO ROADMAP
 ┌────────────────────────────────────────────────────────────────────────┐
 │ Stage 1: Real Audio System (Mic Record + JustAudio Playback)          │
 ├────────────────────────────────────────────────────────────────────────┤
 │ Stage 2: Local Database (Offline Echoes & Private Journal Storage)     │
 ├────────────────────────────────────────────────────────────────────────┤
 │ Stage 3: Backend, Cloud Sync & BUØDO AI Assistant 🤖                   │
 │   • Firebase / Supabase (Cloud Database + Auth)                        │
 │   • Gemini API / AI Logic (Appointment booking + In-app Actions)      │
 ├────────────────────────────────────────────────────────────────────────┤
 │ Stage 4: Privacy, Biometrics & Medical Disclaimers                     │
 ├────────────────────────────────────────────────────────────────────────┤
 │ Stage 5: Production Launch (Keystore, Icons, Play Store AAB)           │
 └────────────────────────────────────────────────────────────────────────┘
```
~~~~
---

## 📌 Stage 1: Real Audio System (Core Feature)
- [x] **Dependencies Setup**: `permission_handler`, `record`, `just_audio`, `path_provider`
- [x] **Platform Permissions**:
  - Android: `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS` in `AndroidManifest.xml`
  - iOS: `NSMicrophoneUsageDescription` in `Info.plist`
- [x] **Audio Record Service (`AudioRecordService`)**:
  - Runtime microphone permission request & handling
  - AAC/M4A voice encoding
  - Live amplitude capturing & normalization into exactly 38 waveform bars
- [x] **Audio Playback Service (`AudioPlaybackService`)**:
  - Single global `just_audio` instance (prevents audio overlaps & memory leaks)
  - Stream-based position tracking & seeking
- [x] **Echo Model & Controller Integration**:
  - `Echo` entity updated with `audioPath` and `waveformBars`
  - `AudioPlayerController` updated with real playback & prototype fallback
  - `CreateEchoSheet` wired with live mic recording & real preview
- [ ] **Final Audio Verification**: Physical device test for record & playback

---

## 💾 Stage 2: Local Database & Offline-First Storage
- [x] **Local Database Engine**:
  - Engine: `hive_ce` + `hive_ce_generator`
- [x] **Private Journal Persistence**:
  - Local storage for journal entries (`JournalEntryAdapter`, offline-first)
  - Full CRUD: Create, read, search, edit, delete
- [x] **Echoes, Check-Ins & Appointments Caching**:
  - Local persistence for Echoes (`EchoAdapter`), Check-Ins (`CheckInAdapter`), and Appointments (`AppointmentAdapter`)
- [ ] **User Preferences Caching**:
  - Active theme accent selection & check-in streak preferences

---

## ☁️ Stage 3: Backend, Cloud Sync & BUØDO AI Assistant 🤖

### 1. Cloud Backend & Authentication
- [ ] **Auth System**:
  - Anonymous Login (for private/anonymous feelings sharing)
  - Google Sign-In & Apple Sign-In (for account linking & multi-device sync)
- [ ] **Cloud Database (Firebase Firestore / Supabase Postgres)**:
  - `users`: User profiles & settings
  - `echoes`: Public voice notes feed & metadata
  - `reactions`: Community relatable/heart counts
  - `professionals`: Directory of verified therapists/counselors
  - `appointments`: Scheduled consultations
- [ ] **Audio Cloud Storage**:
  - Cloud storage bucket (Firebase Storage / Supabase Storage) for uploading user voice notes

### 2. BUØDO AI Assistant (Conversational Copilot)
- [x] **AI Integration**: Google Gemini 2.5 Flash REST API (`.env` / `flutter_dotenv`) + offline `AssistantActionEngine` fallback
- [x] **Appointment Booking**:
  - Parse natural language & doctor/concern/slot matching (e.g. *"Book Dr. Aarav Tue 10:00"*)
  - Inline 1-tap slot booking, duplicate check, and pre-filled `BookingConsultationSheet` into `Care` tab
- [x] **In-App Action Navigation**:
  - *"Write a journal entry"* ➔ Opens `JournalComposerSheet`
  - *"Help me calm down"* ➔ Opens `CALM` breathing exercise
  - *"Record an echo"* / *"Show appointments"* / *"Open profile"* / *"Open insights"*
- [x] **Crisis & Safety Guardrails**:
  - Prompt boundaries & non-clinical wellness disclaimer

---

## 🔒 Stage 4: Privacy, Biometrics & Mental Health Compliance
- [ ] **Biometric App Lock (`local_auth`)**:
  - Fingerprint / Face ID lock for the private Journal tab
- [ ] **User Safety & Community Guidelines (Google Play UGC Policy)**:
  - Report offensive Echoes
  - Block abusive users
- [ ] **Legal & Health Disclaimers**:
  - Clear medical disclaimer: *"BUØDO is an emotional wellness platform, not clinical therapy or emergency psychiatric service"*
  - Privacy policy & terms of service hosted online (mandatory for Play Store / App Store)

---

## 🚀 Stage 5: Production Launch Preparation
- [ ] **App Icons & Adaptive Assets (`flutter_launcher_icons`)**:
  - High-res adaptive icons for Android and iOS
- [ ] **Crash Reporting & Monitoring (`firebase_crashlytics`)**:
  - Real-time crash tracking and ANR alerts
- [ ] **Android Keystore & Signing**:
  - Generate `upload-keystore.jks`
  - Configure `key.properties` and release signing in Gradle
- [ ] **Release Builds**:
  - `flutter build appbundle` (Android Play Store AAB)
  - iOS Xcode Archive & TestFlight distribution
