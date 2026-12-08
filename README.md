# Heritage Hub

**Heritage Hub** is a cultural discovery, social storytelling, and regional events mobile app built with **Flutter**, **Riverpod (Clean Architecture)**, **Firebase**, and **Botpress**.

## Architecture
- `lib/core/` — Theme (warm Indian heritage palette: Maroon, Saffron, Gold, Cream), 3-language localization (`kn`, `en`, `hi`), constants, routing (`GoRouter`), and reusable cultural pattern widgets.
- `lib/data/` — Models, Firebase + Demo Mode repositories, and rich seeded Karnataka & India cultural dataset.
- `lib/features/` — Feature-first Clean Architecture modules (`splash`, `onboarding`, `auth`, `home`, `reels`, `photos`, `events`, `leaderboard`, `shopping`, `friends`, `bot`, `profile`, `notifications`, `settings`).

## Setup
1. Install Flutter SDK (`>=3.4.0`).
2. Run `flutter pub get`.
3. (Optional for live Firebase) Add `android/app/google-services.json` and run `flutterfire configure` to generate `lib/firebase_options.dart`. Without it, the app automatically runs in **Demo Mode** with full local state and seeded data.
4. (Optional for live Botpress) Set `BOTPRESS_BOT_ID` / `BOTPRESS_API_KEY` via `--dart-define` or Settings.
5. Run `flutter run`.
