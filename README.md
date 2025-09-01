# Habit Tracker

A comprehensive Flutter habit tracking app with motivational quotes, built with Firebase backend and modern Flutter architecture.

## Features

### 🎯 Habit Management
- Create, edit, and delete habits
- Track daily and weekly habits
- Visual streak tracking
- Habit completion history
- Category-based organization (Health, Study, Fitness, Productivity, Mental Health, Others)

### 💬 Motivational Quotes
- Daily inspirational quotes from external API
- Save favorite quotes
- Copy quotes to clipboard
- Browse and manage favorite quotes

### 👤 User Management
- Firebase Authentication (email/password)
- User profile management
- Personal information tracking (gender, DOB, height)
- Secure user data storage

### 🎨 Modern UI/UX
- Material Design 3
- Dark/Light theme support
- Responsive design
- Intuitive navigation with GoRouter
- Beautiful animations and transitions

### 📱 Cross-Platform
- Android support
- iOS support
- Web support
- Windows support

## Tech Stack

- **Framework**: Flutter 3.0+
- **State Management**: Riverpod
- **Backend**: Firebase (Auth, Firestore, Storage)
- **Navigation**: GoRouter
- **UI**: Material Design 3, Google Fonts
- **HTTP**: Dio
- **Local Storage**: SharedPreferences

## Architecture

The app follows Clean Architecture principles with feature-based organization:

```
lib/
├── app/                 # App configuration (router, theme)
├── core/               # Shared utilities and validators
├── features/           # Feature modules
│   ├── auth/          # Authentication
│   ├── habits/        # Habit management
│   ├── quotes/        # Motivational quotes
│   ├── profile/       # User profile
│   └── settings/      # App settings
├── models/            # Data models
├── services/          # Business logic services
└── widgets/           # Reusable UI components
```

## Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Firebase project setup
- Android Studio / VS Code

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd habit_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project
   - Enable Authentication (Email/Password)
   - Enable Firestore Database
   - Download `google-services.json` for Android
   - Download `GoogleService-Info.plist` for iOS
   - Place them in the appropriate directories

4. **Run the app**
   ```bash
   flutter run
   ```

### Firebase Configuration

1. **Authentication**
   - Enable Email/Password authentication in Firebase Console
   - Configure authorized domains for web deployment

2. **Firestore Database**
   - Create database in production mode
   - Set up security rules for user data protection

3. **Security Rules Example**
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
         match /habits/{habitId} {
           allow read, write: if request.auth != null && request.auth.uid == userId;
         }
         match /favorites/{document=**} {
           allow read, write: if request.auth != null && request.auth.uid == userId;
         }
       }
     }
   }
   ```

## Usage

### Creating Habits
1. Tap the "+" button on the habits tab
2. Fill in habit details (title, category, frequency)
3. Add optional notes
4. Save to start tracking

### Tracking Progress
- Tap on habit cards to mark as complete
- View streak information and completion history
- Edit or delete habits using the menu options

### Motivational Quotes
- Browse daily quotes in the Quotes tab
- Tap the heart icon to save favorites
- Copy quotes to share with others
- View all favorites in the Favorites page

### Profile Management
- Update personal information in Profile page
- Change display name, gender, date of birth
- Track height and other personal metrics

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, email support@example.com or create an issue in the repository.
