# Bitaquati (بطاقاتي)

Bitaquati is an Arabic Flashcard and Spaced Repetition System (SRS) app built with Flutter and Firebase. It allows users to create customizable study categories, organize flashcards, and use active recall algorithms to help retain knowledge over time.

## 🚀 Features

*   **Spaced Repetition System (SRS):** Smartly schedules card reviews based on how well you remember them using an Ease Factor algorithm.
*   **Custom Review Periods:** Organize your learning into Daily, Weekly, Monthly, or Custom intervals.
*   **Performance Analytics:** Real-time accuracy metrics and visual badges let you know how well you are performing on each category.
*   **Authentication:** Supports both Anonymous login (start instantly) and Email/Password login (secure and sync your data).
*   **Arabic UI (RTL):** Fully designed for Right-to-Left languages with complete Arabic localization.
*   **Web Support:** Deployable as a Progressive Web App (PWA) with Firebase Hosting.

## 🛠 Tech Stack

*   **Framework:** Flutter (Dart)
*   **State Management:** Riverpod
*   **Backend & Database:** Firebase Auth & Cloud Firestore
*   **Hosting:** Firebase Hosting

## 💻 Getting Started

### Prerequisites
*   Flutter SDK (v3.11.4+)
*   Firebase CLI

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/yourusername/bitaquati.git
    cd bitaquati
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Firebase Setup:**
    Make sure you have a Firebase project created.
    - Enable **Firestore** in test or production mode.
    - Enable **Anonymous Authentication** and **Email/Password Authentication** in the Firebase console.
    - Connect the app to your Firebase project by replacing the configurations in `lib/firebase_options.dart` if needed.

4.  **Run the app locally:**
    ```bash
    flutter run -d chrome
    ```

## 🌐 Deployment (Firebase Hosting)

To deploy the app as a web application:

1.  Build the Flutter web app:
    ```bash
    flutter build web
    ```
2.  Deploy to Firebase Hosting:
    ```bash
    firebase deploy --only hosting
    ```

Your app will be live at `https://<YOUR_FIREBASE_PROJECT_ID>.web.app`.

---
*Developed with ❤️ using Flutter.*
