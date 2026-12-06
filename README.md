# ReadWrite Kids: Flutter App

A cross-platform (Android/iOS) structured English literacy app for children aged
about 3-9, starting with South African English. Audio-first, short sessions,
positive feedback, no advertising and no open chat.

The web app in `../web` is a reference for the same Milestone 1 lesson. This Flutter
app is the mobile client and talks to the Spring Boot API in the repository root.

## Status

**Milestone 1: Child experience prototype (done)**
- Project scaffold, feature-first architecture, Riverpod state management
- Home dashboard, learning journey, stickers, profile
- Lesson player and the fully interactive **Letter A** lesson: welcome, meet A/a,
  hear the sound, identify, finger tracing, picture-sound word link, letter-pop
  game, celebration and save
- Transparent rule-based adaptation and spaced review (`adaptive.dart`)

**Milestone 3: Connected to the backend (done, see `../docs/MILESTONE-3.md`)**
- Caregiver sign-up, sign-in, sign-out and account deletion. Tokens in the platform
  keystore, saved session restored on launch
- Server-backed consent (only the notice version the app displays) and child profile
- Offline-first: lessons use the local copy. Results queue and upload after a lesson,
  on launch, on resume, or with "Sync now", with retry and back-off
- New device sign-in restores consent, child and progress. A different caregiver on a
  shared device starts clean
- Grown-ups area behind the parent gate: recommended next lesson with the reason,
  going well, needs practice, things to try at home, recent activity, sync, consent,
  delete child, sign out, delete account

- Forgot password: asks the server to email a reset link (opens the web reset page)
**Milestone 5 (done, see `../docs/MILESTONE-5.md`)**
- Several children per account: pick who is learning (Me tab, grown-ups area), add another child. Each child's results upload to their own profile
- Email confirmation card in the grown-ups area (the link opens the web app)
- "Download a copy of our data" through the system share sheet
- Learner cache encrypted (AES-256-GCM, key in the keystore)
**Milestone 6 (done, see `../docs/MILESTONE-6.md`)**
- Six letter lessons, a s t p i n, from one data file (`features/lessons/data/letters.dart`)
  and one set of seven step screens. Route `/lesson/:lessonId`
- Journey shows every letter; each unlocks after the one before has been practised.
  Home and the grown-ups area suggest the next lesson with the same rule
  (`features/lessons/application/letter_progress.dart`)
- One sticker per letter practised
**Milestone 7 (done, see `../docs/MILESTONE-7.md`)**
- First reading: two blending lessons after the letters (two-sound and three-sound words),
  content in `features/lessons/data/reading.dart`, steps in `presentation/steps/reading/`
- The Read tile on Home opens the next reading lesson once the letters are done
**Milestone 8 (done, see `../docs/MILESTONE-8.md`)**
- Write tile: first spelling lesson (`data/writing.dart`, `presentation/steps/reading/spell_step.dart`)
- Play tile: the letter pop game, a review of up to three known letters (`data/play_game.dart`)
- Recorded voice: plays `assets/audio/en-ZA/<cue id>.mp3` when listed in
  `core/audio/recorded_audio.dart` (written by `scripts/audio/sync_recordings.py` in the parent
  repository), otherwise text-to-speech. Package: **audioplayers**
**Milestone 9 (done, see `../docs/MILESTONE-9.md`)**
- Letter set 2 (m d g o c k), `read-cvc-2` and `write-cvc-2`. Teaching order explicit in
  `allLessons` (`data/lessons.dart`)
- Tests in `test/`: parity snapshot (`parity_test.dart`, export in `parity/lesson_content.dart`),
  lesson progress, scoring, and widget tests (parent gate, password dialog, spelling, pop game).
  The snapshot `test/parity/lesson-content.json` is written by `npm run parity:update` in the
  web app. If the parity test fails, make the same change in the web app

**Not built yet**
- Subscriptions, offline lesson downloads, content admin
- More letters and reading (sets 3 and 4, tricky words), stories, comprehension, writing
- Recorded en-ZA audio (device text-to-speech is used for now)

Content is a **draft and not yet reviewed by a literacy specialist**
(`features/lessons/data/letters.dart`). It must stay identical to `web/src/lib/letters.ts`.

## Architecture
```
lib/
  app/            # App widget, GoRouter, session_redirect (all routing rules)
  core/
    audio/        # AudioService (device TTS) + Cue
    config/       # AppConfig: API base URL via --dart-define
    network/      # ApiClient (Dio, serialised token refresh), envelope, exceptions
    providers/    # Core Riverpod providers (audio, local store, tokens, API client)
    storage/      # LocalStore (learner cache), TokenStorage (keystore)
    theme/        # AppColors, AppTheme (Andika font, large touch targets)
  features/
    auth/         # caregiver session: repository, controller, login and register screens
    home/         # shell + Home, Journey, Stickers tabs
    learner/      # local cache + server calls for consent and child (LearnerController)
    lessons/      # application (adaptive, tracing) / data (content, models) / presentation (player, steps)
    onboarding/   # welcome, consent, child setup, placement
    parent/       # grown-ups dashboard, recommendation rules, progress providers
    profile/      # child profile and entry to the grown-ups area
    sync/         # outbox upload, server skill states, retry
  shared/         # reusable widgets, constants, utils
```
State: **Riverpod** (`StateNotifier`). Routing: **go_router**. HTTP: **dio**. Secrets:
**flutter_secure_storage**. Learner cache: **shared_preferences**, AES-256-GCM encrypted with a key in the keystore (`cryptography`). Export: **share_plus** (system share sheet on phones, download in Chrome).

## Running
```bash
export PATH="$HOME/development/flutter/bin:$PATH"

flutter pub get
flutter analyze
flutter test

# Start the backend first (from the repository root, no Docker needed):
#   mvn spring-boot:test-run -Dspring-boot.run.main-class=za.co.readwritekids.DevServer

flutter run                                                      # Android emulator: host is 10.0.2.2:8080
flutter run --dart-define=API_BASE_URL=http://localhost:8080     # iOS simulator (default on iOS)
flutter run --dart-define=API_BASE_URL=http://<LAN-IP>:8080      # real phone on the same Wi-Fi
flutter run -d chrome --web-port 5175                           # Chrome: host is localhost:8080. Use port 5175, the dev backend allows it (CORS)
flutter build apk --debug                                        # Android (verified)
```
Debug builds allow plain HTTP to the local backend. Release builds are HTTPS only.

## Platform status
- **Android:** debug APK builds. Accept SDK licences once with
  `flutter doctor --android-licenses`. Not yet run on a device or emulator.
- **iOS:** not built yet. This Mac is Intel and has only the Command Line Tools.
  Build iOS on an Apple Silicon machine or CI (the sister app uses Codemagic).

## Accessibility and child safety
- Every spoken instruction also appears as a caption; replay is always available
- Minimum 60 px touch targets, Andika font, honours "reduce motion"
- No timers, lives or punitive scoring; hints and simpler tasks after errors
- Data minimisation: nickname, avatar, age band, progress. Delete child and delete
  account in the grown-ups area
- Speech recognition is deliberately not included (needs privacy, accuracy and
  child-accent testing first)

## Conventions
Follows the ServiceMarket Flutter app: feature-first folders
(`application` / `data` / `presentation`), Riverpod, go_router, `AppColors` and
`AppTheme`, `flutter_lints` with `prefer_const_constructors`,
`prefer_final_locals` and `avoid_print`. Tests go flat in `test/` as
`*_test.dart`, importing `package:readwrite_kids/...`.
