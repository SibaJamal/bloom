# 🌱 Bloom

Bloom is a Flutter plant care app that helps you keep every plant alive. Give each plant a watering schedule, log watering with one tap, and get local reminders that keep nudging you until a thirsty plant is watered. Everything is stored on your device, so it works fully offline with no account needed.

## 📲 Download

**[Download the latest Android APK](https://github.com/SibaJamal/bloom/releases/latest)**

Open the APK on your Android phone and allow "Install unknown apps" if asked.

## 📸 Screenshots

<p float="left">
  <img src="assets/images/bloom/1.png" width="200"/>
  <img src="assets/images/bloom/2.png" width="200"/>
  <img src="assets/images/bloom/3.png" width="200"/>
  <img src="assets/images/bloom/4.png" width="200"/>
  <img src="assets/images/bloom/5.png" width="200"/>
  <img src="assets/images/bloom/6.png" width="200"/>
</p>

## ✨ Features

- 🌿 **My Garden:** add, edit and delete plants with a name, species, notes and a photo or avatar
- 💧 **Watering schedules:** set how often each plant needs water and log watering with one tap
- 📅 **Today view:** a weekly calendar strip and a list of the plants that need care today
- 🔔 **Smart reminders:**
  - Each plant gets a reminder at 9:00 AM on its due date.
  - If it's still not watered, daily "still thirsty" reminders follow.
- 🔄 **Reliable scheduling:**
  - Watering a plant cancels its old reminders and schedules a fresh series.
  - Reminders are checked again on every launch and are restored after a phone restart.
- 🌍 **Timezone-aware:** reminders land on the correct local hour, even across daylight-saving changes
- 💾 **Offline-first:** all data is stored locally with Isar

## 🛠 Tech Stack

| Package | Purpose |
|---------|---------|
| [flutter_bloc](https://pub.dev/packages/flutter_bloc) / [bloc](https://pub.dev/packages/bloc) | State management |
| [isar](https://pub.dev/packages/isar) | Local NoSQL database |
| [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) | Scheduled local reminders |
| [timezone](https://pub.dev/packages/timezone) / [flutter_timezone](https://pub.dev/packages/flutter_timezone) | Timezone-aware scheduling |
| [image_picker](https://pub.dev/packages/image_picker) | Plant photos |
| [path_provider](https://pub.dev/packages/path_provider) | Local file storage |
| [app_settings](https://pub.dev/packages/app_settings) | Opening notification settings |
| [google_fonts](https://pub.dev/packages/google_fonts) | Typography |
| [intl](https://pub.dev/packages/intl) | Date formatting |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) / [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) | App icon and splash screen |

## 🎯 Architecture

Bloom follows **Clean Architecture**, with **Bloc** for state management:

```
lib/
├── domain/          # Entities and repository interfaces (Plant, IPlantRepository)
├── application/     # PlantBloc: events, states and the reminder scheduling logic
├── infrastructure/  # Isar repository, Isar provider, local notification service
└── presentation/    # Pages (Today, My Garden, Plant Profile, Add/Edit) and widgets
```

```
Presentation  →  Application (Bloc)  →  Domain  ←  Infrastructure
```

The domain layer has no Flutter or database dependencies. That keeps the business logic easy to test and makes the storage layer replaceable.

## 🧪 Tests

The reminder logic is covered by unit tests in `test/plant_bloc_reminders_test.dart`. They check that:

- each plant gets its own non-overlapping block of notification IDs
- adding a plant schedules its full reminder series at the reminder hour
- watering cancels the old series and schedules a new one
- deleting a plant cancels all of its reminders
- reminders are re-checked on first load, including overdue plants

Run them with:

```bash
flutter test
```

## 🚀 Getting Started

```bash
git clone https://github.com/SibaJamal/bloom.git
cd bloom
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Requires Flutter with Dart SDK `^3.9.2`.

To build a release APK:

```bash
flutter build apk --release
```

Release signing is read from `android/key.properties`, which is not committed. Without it, the build falls back to debug signing.

## 👩‍💻 Developer

**Siba Jamal**, Flutter Developer based in Dubai

- GitHub: [github.com/SibaJamal](https://github.com/SibaJamal)
- LinkedIn: [linkedin.com/in/siba-jamal](https://linkedin.com/in/siba-jamal)
- Portfolio: [sibajamal.netlify.app](https://sibajamal.netlify.app)

## 📄 License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
