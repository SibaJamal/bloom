# 🌱 Bloom

Bloom is a Flutter plant care app that helps users organize their plants, track watering schedules, and receive smart local notifications. Built using Clean Architecture, Bloc, Hive, and Flutter Local Notifications for a fast, offline-first experience.

## ✨ Features

- 🌿 Add, edit, and delete plants
- 💧 Schedule watering reminders
- 🔔 Smart local notifications
- 📅 Track the last watering date
- 📱 Clean and responsive UI
- 💾 Offline-first data storage
- ⚡ Fast state management with Bloc

## 📸 Screenshots

<p float="left">
  <img src="assets/images/bloom/1.png" width="200"/>
  <img src="assets/images/bloom/2.png" width="200"/>
  <img src="assets/images/bloom/3.png" width="200"/>
  <img src="assets/images/bloom/4.png" width="200"/>
  <img src="assets/images/bloom/5.png" width="200"/>
  <img src="assets/images/bloom/6.png" width="200"/>
</p>

---

## 🛠 Tech Stack

- **Flutter**
- **Dart**
- **Bloc (flutter_bloc)**
- **Clean Architecture**
- **Hive**
- **Get It**
- **Freezed**
- **json_serializable**
- **flutter_local_notifications**
- **timezone**
- **Shared Preferences**
- **Flutter ScreenUtil**

---

## 📂 Project Structure

```
lib/
├── application/
├── domain/
├── infrastructure/
├── presentation/
└── core/
```

The project follows **Clean Architecture**, separating business logic, data access, and UI into independent layers.

---

## 📦 Main Packages

| Package | Purpose |
|---------|---------|
| flutter_bloc | State management |
| hive | Local database |
| hive_flutter | Hive integration |
| get_it | Dependency injection |
| freezed | Immutable models |
| json_serializable | JSON serialization |
| flutter_local_notifications | Local notifications |
| timezone | Notification scheduling |
| shared_preferences | App settings |
| flutter_screenutil | Responsive UI |

---

## 🎯 Architecture

The app follows **Clean Architecture** with **Bloc** for state management.

```
Presentation
      ↓
Application (Bloc)
      ↓
Domain
      ↓
Infrastructure
```

This architecture keeps the codebase modular, maintainable, and easy to test.

---

## 👩‍💻 Developer

**Siba Jamal**

- GitHub: https://github.com/SibaJamal
- LinkedIn: linkedin.com/in/siba-jamal

---

## 📄 License

This project is licensed under the MIT License.
