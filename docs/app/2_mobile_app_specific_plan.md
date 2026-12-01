# TECHNOLOGY STACK UPDATE — FLUTTER

## 1. Mobile application

**Framework:** Flutter  
**Language:** Dart  
**Navigation:** GoRouter  
**State management:** Riverpod  
**Networking:** Dio  
**Local database:** Drift (SQLite)  
**Backend:** Supabase  
**Authentication:** Supabase Auth  
**Notifications:** Firebase Cloud Messaging  
**Video playback:** video_player  
**Secure storage:** flutter_secure_storage  
**Purchases:** StoreKit / Google Play Billing through a suitable Flutter purchase integration  
**Background functionality:** Flutter-compatible background services and native platform integrations where required.

Platforms:
- iOS
- Android
- watchOS
- Wear OS

## 2. Updated AI model responsibilities

| Development task | AI model |
|---|---|
| Flutter architecture | Claude Opus |
| Flutter project setup | Grok 4.7 |
| Dart implementation | Grok 4.7 |
| Flutter UI and widgets | Grok 4.7 / Claude Sonnet |
| Riverpod state management | Grok 4.7 |
| GoRouter navigation | Grok 4.7 |
| Advanced workout timers | Claude Opus + Grok |
| Background timer behavior | Claude Opus |
| Video playback | Grok 4.7 |
| Local SQLite database | Grok 4.7 |
| Polar integration | Claude Opus + Grok |
| Garmin integration | Claude Opus + Grok |
| StoreKit / Google Play Billing | Claude Opus + Grok |
| Flutter debugging | Claude Opus / GPT |
| Flutter testing and code review | GPT |

## 3. Updated mobile application requirements

### Onboarding
- Welcome screen
- Registration
- Login
- User profile
- Training preferences
- Purchased program synchronization

### Home dashboard
- Active training programs
- Next training session
- Weekly progress
- Recent activity
- Premium status

### Training programs
- Purchased programs
- Premium programs
- Program overview
- Weekly schedule
- Training day details
- Exercise list
- Exercise videos
- Training instructions

### Workout execution
- Start workout
- Pause workout
- Resume workout
- Finish workout
- Exercise-by-exercise navigation
- Set tracking
- Repetition tracking
- Weight tracking
- Rest timer
- Training duration
- Workout completion
- Save workout history

### Advanced timer
- Countdown timer
- Stopwatch
- Interval timer
- Work/rest intervals
- Multiple rounds
- Configurable cycles
- Sound notifications
- Vibration notifications
- Background timer behavior
- Lock-screen behavior where supported

### Training history
- Completed workouts
- Workout calendar
- Training duration
- Exercise performance
- Training frequency
- Personal records
- Weekly statistics
- Monthly statistics

### Exercise video library
- Video playback
- Video controls
- Exercise instructions
- Full-screen mode
- Streaming quality
- Video thumbnails

### Offline functionality
- Download purchased programs
- Offline exercise instructions
- Cached videos where licensing and storage permit
- Local workout session persistence
- Synchronization when online again

## 4. Updated repository structure

The Flutter app is feature-first. `lib/app` is the shell, `lib/core` is shared infrastructure, and each product area lives in `lib/features` as its own vertical slice. `authentication` below shows the full layout; every other feature uses the same three layers.

fitness-platform/
- apps/
  - web/
    - Next.js application
  - mobile/
    - Flutter application
    - lib/
      - main.dart
      - app/
        - app.dart
        - router/
        - di/
        - theme/
      - core/
        - network/
        - errors/
        - logging/
        - common/
      - features/
        - authentication/
          - data/
            - datasources/
            - models/
            - repositories/
          - domain/
            - entities/
            - repositories/
            - usecases/
          - presentation/
            - pages/
            - widgets/
            - state/
        - profile/
          - data/
          - domain/
          - presentation/
        - dashboard/
          - data/
          - domain/
          - presentation/
        - programs/
          - data/
          - domain/
          - presentation/
        - exercises/
          - data/
          - domain/
          - presentation/
        - workout/
          - data/
          - domain/
          - presentation/
        - timer/
          - data/
          - domain/
          - presentation/
        - history/
          - data/
          - domain/
          - presentation/
        - premium/
          - data/
          - domain/
          - presentation/
        - payments/
          - data/
          - domain/
          - presentation/
        - heart_rate_monitor/
          - data/
          - domain/
          - presentation/
        - notifications/
          - data/
          - domain/
          - presentation/
    - test/
    - integration_test/
- packages/
  - shared-types/
  - api-contracts/
- backend/
  - supabase/
    - migrations/
    - functions/
- docs/
  - architecture/
  - api/
  - development/

## 5. Flutter-specific development requirements

1. Use sound null safety.
2. Build the app feature-first. Each feature is a vertical slice with three layers:
   - **data** — datasources, models, and repository implementations
   - **domain** — entities, repository contracts, and use cases
   - **presentation** — pages, widgets, and Riverpod state
3. Keep the app shell in `lib/app` (`app.dart`, GoRouter, dependency injection, theme) and cross-feature infrastructure in `lib/core` (network, errors, logging, common helpers). Features do not reach into each other’s internals.
4. Keep business logic in domain use cases and data repositories, outside UI widgets.
5. Use Riverpod consistently for state management. Feature state lives in `presentation/state`; wiring lives in `app/di`.
6. Use GoRouter for navigation. Routes live in `app/router`.
7. Keep API and local-database communication in data datasources, behind domain repository contracts. The UI never calls Dio, Supabase, or Drift directly.
8. Use Drift for persistent local workout data.
9. Handle offline synchronization and conflict resolution.
10. Test on real iOS and Android devices.
11. Implement platform-specific functionality through maintained Flutter packages or native Swift/Kotlin code where necessary.
12. Never assume background timers or heart-rate integrations work identically across iOS and Android.

## 6. Flutter acceptance criteria

- Successful iOS build.
- Successful Android build.
- Shared feature functionality across platforms.
- Authentication and backend synchronization.
- Reliable workout session persistence.
- Timer behavior tested with screen locked and app backgrounded.
- Video playback tested on real devices.
- Purchases verified server-side.
- Offline workout functionality tested.
- Polar and Garmin integrations independently validated.

**Architecture principle:** Flutter is the single mobile application codebase for iOS and Android. Next.js remains the web application. Both use the same Supabase backend and shared business rules.

## 7. Build phases

Build these phases in order, one at a time. When a phase is done, check it off here before starting the next one. Later phases may use what an earlier phase already shipped. Details still marked as open stay out of scope until they are written into this plan.

Visual design is deferred. Build every phase with working behavior and the default Material widgets. Colors, spacing, typography, and layout are a separate pass after these phases, not part of the phase itself.

- [ ] **1. Heart rate from a chest strap.** One feature, `heart_rate_monitor`, using the standard Bluetooth Heart Rate Service so Polar, Garmin, and other chest straps work through the same path. Show the live heart rate and a functional line chart. The screen stays on the default Material widgets until the design pass. See `docs/app/3_bluetooth_hearh_rate_belt.md`.
- [ ] **2. Watch app.** A standalone app on watchOS (with iOS) and Wear OS (with Android) for the active timer-led workout: the current exercise, the timer, and heart rate. Heart rate comes from the watch sensor, or from a connected chest strap when one is connected. The watch UI is built for the wrist. Plans, history, onboarding, and settings stay on the phone. Speed Fit with the course map stays on the phone. A workout recorded on the watch is the same workout the app stores.
- [ ] **3. Advanced timer.** Set an active interval and a rest interval, repeated across several rounds. The usual range is 2–6 rounds.
- [ ] **4. Sign-in.** Email and password, then verification through a link sent to that email. Also Google, Apple, Facebook, and TikTok.
- [ ] **5. Guided workout.** Play the exercise video the user follows. When the exercise ends, advance automatically to the next exercise and its video. Show heart rate under the video only when phase 1 works, and only for a workout that is a competition simulation.
- [ ] **6. Dashboard.** Last completed workout, the next upcoming workout, and basic statistics. The exact statistics are still open and will be added to this plan later.
- [ ] **7. Training history.**
- [ ] **8. Onboarding.** The contents are still open and will be added to this plan later.
- [ ] **9. Paywall.** Subscription or a lifetime purchase. Also accept special codes that unlock premium. The app has two tiers only: free and premium.
- [ ] **10. Menu.** Change the training plan, open the upgrade to the pro version, log out, and show the app version.