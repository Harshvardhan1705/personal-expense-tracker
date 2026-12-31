# Personal Expense Tracker

A Flutter-based Personal Expense Tracker integrated with Firebase Authentication and Cloud Firestore, developed for the **Saffron Edge Internship Practical Assessment (Set A)**.

## Tech Stack

- **Frontend:** Flutter 3.50.4 / Dart 3.14.4
- **UI:** Material 3
- **State Management:** Provider
- **Authentication:** Firebase Authentication (Email & Password)
- **Database:** Cloud Firestore
- **Platform:** Android
- **Currency Formatting:** Indian Rupee (INR)

## Features

### 1. User Authentication
- User registration with name, email and password.
- Login using email and password.
- Input validation and user-friendly error messages.
- Persistent authentication session.
- Secure logout functionality.
- User profile stored in Cloud Firestore.

### 2. Add Expense
- Add expenses with title and amount.
- Select categories: Food, Travel, Bills, Shopping and Other.
- Select expense date using a date picker.
- Add optional notes.
- Input validation to prevent invalid amounts.
- Loading indicators and success notifications.

### 3. My Expenses
- Display expenses belonging to the authenticated user.
- Real-time synchronization with Cloud Firestore.
- Expenses displayed with title, amount, category and date.
- Newest expenses displayed first.
- Total Spent summary.
- Empty, loading and error states.
- Delete expense functionality.

### 4. Security
- Firebase Authentication.
- Owner-specific Firestore access.
- Users can access only their own expense records.
- Firestore Security Rules with field validation.
- Default-deny access for other database paths.

## Firestore Database Structure

```text
users/{uid}
    uid
    displayName
    email
    createdAt

users/{uid}/expenses/{expenseId}
    title
    amount
    category
    date
    notes
    userId
    createdAt
    updatedAt
```

## Project Structure

```text
lib/
├── main.dart
├── firebase_options.dart
├── models/
├── providers/
├── screens/
├── services/
├── theme/
├── utils/
└── widgets/

android/
├── app/
│   └── google-services.json
└── settings.gradle.kts

firestore.rules
firebase.json
pubspec.yaml
```

## Firebase Configuration

This project uses Firebase project configuration for Android.

For setting up your own Firebase project:

1. Create a Firebase project.
2. Enable Email/Password authentication.
3. Create a Cloud Firestore database.
4. Register an Android application using package name:

   `com.harshvardhan.personal_expense_tracker`

5. Configure FlutterFire:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android
```

6. Deploy Firestore security rules:

```bash
firebase deploy --only firestore:rules
```

## Running the Application

Make sure Flutter and the Android SDK are installed.

Clone the repository:

```bash
git clone https://github.com/Harshvardhan1705/personal-expense-tracker.git
cd personal-expense-tracker
```

Install dependencies:

```bash
flutter pub get
```

Run the application on a connected Android device:

```bash
flutter run
```

Build a debug APK:

```bash
flutter build apk --debug
```

APK output:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Testing

The following application workflows have been manually verified on an Android device:

- User registration and login.
- Firebase Authentication.
- Adding and displaying expenses.
- Total expense calculation.
- Firestore synchronization.
- Authentication session persistence after restarting the app.
- Logout and subsequent login.
- Expense records retained after logging in again.

## Developer

**Harshvardhan Bhausaheb Gaikwad**

Computer Science Engineering Student

## Repository

[Personal Expense Tracker – GitHub](https://github.com/Harshvardhan1705/personal-expense-tracker)

## App Screenshots

### Authentication

| Login | Create Account |
|---|---|
| ![Login Screen](screenshots/login.png) | ![Registration Screen](screenshots/register.png) |

### Expense Management

| Add Expense | Add Expense with Details |
|---|---|
| ![Add Expense Form](screenshots/add-expense-form.png) | ![Filled Expense Form](screenshots/add-expense-filled.png) |

### My Expenses Dashboard

![My Expenses Dashboard](screenshots/my-expenses.png)