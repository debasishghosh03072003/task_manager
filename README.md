# TaskManager App 🚀

A modern, production-ready Task Manager App built with **Flutter**, **Firebase**, and **REST API Integration**. This app follows clean architecture principles, modern UI/UX design (dark mode aesthetic), and efficient state management using Provider.

## ✨ Features

1. **Authentication System (Firebase Auth)**
   - Sign up, Login, Logout functionality.
   - Secure email & password validation.
   - Session persistence (Splash screen handles routing).
   - Custom loading indicators & error handling (Snackbars).

2. **Task Management (Cloud Firestore)**
   - **Create**: Add tasks with title, description, and due date.
   - **Read**: View tasks in a dynamic list with real-time updates.
   - **Update**: Edit existing tasks and mark them as Pending/Completed.
   - **Delete**: Swipe-to-delete or menu delete with confirmation dialog.
   - Filter tasks by status (All, Pending, Completed).
   - Search tasks by title or description.
   - Overdue tasks are highlighted automatically.

3. **REST API Integration (Quotable API)**
   - Fetches random motivational quotes daily.
   - Beautiful glassmorphism UI card for quotes.
   - Graceful fallback and shimmer loading state.

4. **Modern UI/UX Design**
   - Cohesive Dark Theme (Deep Navy & Purple).
   - Glassmorphism & Gradients.
   - Micro-animations (Ripple effects, scale transitions, empty states).
   - Responsive UI that works across devices.
   - Custom empty states with animated icons.

## 📁 Folder Structure

The project follows a clean feature/layer-based architecture:
```
lib/
├── models/         # Data classes (TaskModel, QuoteModel)
├── providers/      # State management (Auth, Task, Quote)
├── screens/        # UI Screens (Splash, Auth, Home, Add/Edit)
├── services/       # External APIs (Firestore, Firebase Auth, HTTP)
├── utils/          # Constants, Theme, Colors, and Helper methods
├── widgets/        # Reusable UI components (Buttons, Inputs, Cards)
└── main.dart       # App entry point & Routing setup
```

## 🛠 Setup Instructions

### Prerequisites
- Flutter SDK (`^3.11.5`)
- Dart SDK
- An IDE (VS Code / Android Studio)

### 1. Clone & Install Dependencies
```bash
flutter clean
flutter pub get
```

### 2. Firebase Configuration
This app requires Firebase to function properly.
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Create a new project.
3. Enable **Authentication** (Email/Password).
4. Enable **Cloud Firestore**. Set the rules to allow authenticated users:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /tasks/{taskId} {
         allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
         allow create: if request.auth != null;
       }
     }
   }
   ```
5. Register your Android/iOS app in Firebase.
6. Download the `google-services.json` (Android) and `GoogleService-Info.plist` (iOS).
7. Place them in the respective directories:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`

### 3. Run the App
```bash
flutter run
```

## 📦 Key Dependencies
- `firebase_core`, `firebase_auth`, `cloud_firestore` (Backend & Auth)
- `provider` (State Management)
- `http` (REST API calls)
- `intl` (Date formatting)
- `google_fonts` (Typography)
- `flutter_spinkit` (Loading animations)

## 🎨 Design System
- **Primary Color:** `#6C63FF` (Indigo)
- **Background:** `#0F0F1A` (Deep Navy)
- **Success:** `#00D4AA` (Teal)
- **Error:** `#FF6B6B` (Coral Red)
- **Typography:** Inter (Google Fonts)
