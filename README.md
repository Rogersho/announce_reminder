# ClassMate Reminders

A Flutter mobile application designed for class representatives and students to manage and track academic reminders (CATs, Quizzes, Tests, and Assignments).

## Features

- **Authentication**:
  - Admin login for Class Chief/Representative (Add/Edit/Delete permissions).
  - Student mode (Read-only access, no login required).
- **Reminder Management**:
  - Organized by categories: CAT, Quiz, Test, Assignment.
  - Interactive details (Title, Description, Date, Time).
- **Calendar Integration**:
  - Interactive `TableCalendar` with markers for each reminder.
  - Color-coded categories.
- **Student Tools**:
  - Search reminders by title/description.
  - Filter by category.
  - Mark specific reminders as "Done" (locally on device).
  - Export reminders as a text list to share via WhatsApp/Email.
- **Notifications**:
  - Firebase Cloud Messaging for push updates.
  - Scheduled local notifications for upcoming events (configurable).
- **Offline Support**:
  - Cached reminders for offline viewing using Firebase Persistence.
- **UI/UX**:
  - Modern Material 3 design.
  - Dark mode support.
  - Clean and accessible typography.

## Tech Stack

- **Frontend**: Flutter
- **Database**: Firebase Realtime Database (via REST API)
- **State Management**: Riverpod (v3.x)
- **Local Storage**: SharedPreferences

## Zero-Config Setup

This project is configured to use the **Firebase REST API**, which means:
- **NO** `google-services.json` or `GoogleService-Info.plist` required.
- **NO** Firebase registration or CLI setup needed.
- **NO** native configuration files to edit.

### Getting Started

1.  **Clone the repository**:
    ```bash
    git clone <repository-url>
    cd announce_and_reminder
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Database Configuration**:
    The app is already linked to: `https://classmate-reminder-default-rtdb.firebaseio.com/`. 
    - Ensure your Firebase Realtime Database rules allow read/write access (or update the rules to your preference).
    - Example rules for testing:
      ```json
      {
        "rules": {
          ".read": "true",
          ".write": "true"
        }
      }
      ```

4.  **Run the app**:
    ```bash
    flutter run
    ```

## Usage

- **Admin Login**: Since the official Firebase Auth is removed for simplicity, use the password `admin123` to log in as an administrator.
- **Student Access**: No login needed. Tap "Continue as Student".

## Testing

- The app polls for updates every 5 seconds using the REST API.
- Scheduled local alerts can be tested by adding a reminder with a time close to the current time.

## License

This project is licensed under the MIT License.
