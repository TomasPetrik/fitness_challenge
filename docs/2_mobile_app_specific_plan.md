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

fitness-platform/
- apps/
  - web/
    - Next.js application
  - mobile/
    - Flutter application
    - lib/
      - core/
      - config/
      - routing/
      - theme/
      - shared/
      - features/
        - authentication/
        - dashboard/
        - programs/
        - exercises/
        - workout/
        - timer/
        - history/
        - premium/
        - payments/
        - integrations/
          - polar/
          - garmin/
        - profile/
        - notifications/
      - main.dart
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
2. Follow feature-first architecture.
3. Keep business logic outside UI widgets.
4. Use Riverpod consistently for state management.
5. Use GoRouter for navigation.
6. Implement repository and service layers.
7. Keep API communication separate from UI.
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