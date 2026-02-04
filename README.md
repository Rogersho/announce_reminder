# 🚀 ClassMate Reminders
### *Stay Ahead, Never Miss a Deadline.*

ClassMate Reminders is a powerful, lightweight Flutter application designed to bridge the communication gap between class representatives and students. It provides a centralized hub for managing academic milestones such as CATs, Quizzes, Assignments, and Tests, ensuring every student stays informed and prepared.

---

## ✨ Key Features

- **🎯 Role-Based Access Control**:
  - **Class Representatives (Admins)**: Full CRUD capabilities to manage reminders, moderate comments, and oversee student accounts.
  - **Students**: Seamless read-only access to stay updated without the need for complex registrations.
- **📅 Dynamic Calendar Integration**: Visualize upcoming deadlines with an interactive `TableCalendar` featuring color-coded event markers.
- **🔔 Real-time Notifications**: Never miss a beat with scheduled local alerts and push notifications (simulated via REST polling).
- **📂 Smart Organization**: Filter and search through reminders categorized by type (CAT, Assignment, etc.) for quick access.
- **💬 Community Interaction**: Engage with classmates through a structured commenting system and emoji reactions on reminders.
- **🌓 Modern UI/UX**: Built with Material 3 principles, featuring full Dark Mode support and responsive design using Google Fonts' *Outfit*.
- **⚡ Zero-Config Backend**: Powered by Firebase Realtime Database via REST API, eliminating the need for complex native configuration files (`google-services.json`, etc.).

---

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **State Management**: [Riverpod 3.0+](https://riverpod.dev/)
- **Backend/Database**: [Firebase Realtime Database](https://firebase.google.com/) (REST Integration)
- **Local Storage**: [SharedPreferences](https://pub.dev/packages/shared_preferences)
- **UI Architecture**: Component-based with Material 3

---

## 🚀 Getting Started

Follow these steps to get the project running on your local machine.

### Prerequisites
- Flutter SDK (latest stable version)
- Dart SDK
- An Android/iOS Emulator or Physical Device

### Installation

1. **Clone the Repository**
   ```bash
   git clone https://github.com/Rogersho/announce_reminder.git
   cd announce_reminder
   ```

2. **Fetch Dependencies**
   ```bash
   flutter pub get
   ```

3. **Database Configuration**
   The application is pre-configured to point to the production database. If you wish to use your own Firebase instance:
   - Update the `_baseUrl` in `lib/services/database_service.dart`.
   - Ensure your Realtime Database rules are set accordingly (Allowing Read/Write for testing).

4. **Launch the App**
   ```bash
   flutter run
   ```

---

## 🔑 Permissions & Access

- **Administrator Access**: Use the default admin password `admin123` (configurable in the security settings).
- **Student Access**: Simply select "Continue as Student" for instant access to the dashboard.

---

## 🤝 Contributing

Contributions are what make the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📜 License

Distributed under the MIT License. See `LICENSE` for more information.

---

## 📬 Contact

**Roger Sho** - [GitHub Profile](https://github.com/Rogersho)

Project Link: [https://github.com/Rogersho/announce_reminder](https://github.com/Rogersho/announce_reminder)

---
*Developed with ❤️ for the student community.*
