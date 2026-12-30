# Personal Expense Tracker

Flutter & Firebase Personal Expense Tracker built for the **Saffron Edge Internship Practical Assessment (Set A)**.

## Tech Stack

- **Frontend:** Flutter `3.50.0` (stable) / Dart `3.14.0` / Material 3
- **State Management:** `provider` (`ChangeNotifier` + `ChangeNotifierProxyProvider`)
- **Backend:** Firebase Authentication (Email & Password) & **Cloud Firestore**
- **Android Package Name:** `com.harshvardhan.personal_expense_tracker`
- **Formatting:** `intl` (INR `₹` currency formatting & friendly relative dates)

## Features Implemented

- **Authentication (Firebase Auth — Email & Password)**
  - Sign Up with full name, email, password, and confirm password (also creates a `users/{uid}` profile document in Cloud Firestore)
  - Login with email and password
  - Input validation and user-friendly Firebase Auth error messages
  - Persistent session across app restarts via `authStateChanges`
  - Logout with confirmation dialog
- **Tab 1 — Add Expense**
  - Required title, numeric amount (`> 0`), category chips (`Food`, `Travel`, `Bills`, `Shopping`, `Other`), date picker defaulting to today, optional notes
  - Loading state and duplicate-submission guard while saving
  - Form reset after successful save
  - Confirmation Snackbar with quick **View** action to jump to **My Expenses**
- **Tab 2 — My Expenses**
  - Real-time Cloud Firestore stream (`StreamSubscription` via `ExpenseProvider`) scoped strictly to the signed-in user
  - Entries sorted most recent first (`date` descending, `createdAt` descending tie-breaker)
  - **Total Spent** summary hero card with expense count
  - Clean loading, empty (with CTA), and error (with Retry) states
  - Delete expense action with confirmation dialog
- **Security**
  - Strict owner-only Cloud Firestore Security Rules in [`firestore.rules`](firestore.rules)

## Cloud Firestore Data Structure

Database used: **Cloud Firestore**

```text
users/{uid}
  ├── uid: String
  ├── displayName: String
  ├── email: String
  └── createdAt: Timestamp

users/{uid}/expenses/{expenseId}
  ├── title: String (required, 1..100 chars)
  ├── amount: Number (required, > 0)
  ├── category: String ("Food" | "Travel" | "Bills" | "Shopping" | "Other")
  ├── date: Timestamp (required)
  ├── notes: String (required key, empty string allowed, <= 500 chars)
  ├── userId: String (must equal uid, immutable)
  └── createdAt: Timestamp (serverTimestamp, immutable)
```

## Project Structure

```text
lib/
  main.dart
  firebase_options.dart        # Placeholder — replace via `flutterfire configure`
  theme/
    app_theme.dart
  utils/
    currency_formatter.dart
    validators.dart
  models/
    expense_model.dart
  services/
    firebase_service.dart
    auth_service.dart
    expense_service.dart
  providers/
    auth_provider.dart
    expense_provider.dart
  widgets/
    custom_text_field.dart
    expense_card.dart
    loading_widget.dart
    summary_card.dart
  screens/
    firebase_setup_screen.dart # Shown if Firebase is not configured yet
    splash_screen.dart
    login_screen.dart
    signup_screen.dart
    home_screen.dart
    add_expense_screen.dart
    expenses_screen.dart
```

## Firebase Setup Instructions (Required Before Running)

No fake API keys, mock authentication, or fake storage are included. Before running against live Firebase:

1. **Create a Firebase Project** in the [Firebase Console](https://console.firebase.google.com/).
2. **Enable Authentication:** Go to **Build → Authentication → Sign-in method** and enable **Email/Password**.
3. **Create Cloud Firestore:** Go to **Build → Firestore Database** and create a database.
4. **Configure FlutterFire:** Install and run the FlutterFire CLI from the project root:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<YOUR_FIREBASE_PROJECT_ID>
   ```

   This will:
   - Replace `lib/firebase_options.dart` with your real project configuration.
   - Generate `android/app/google-services.json` for `com.harshvardhan.personal_expense_tracker`.
   - Wire up the Google Services Gradle plugin automatically.
5. **Deploy Firestore Security Rules:**

   ```bash
   npx -y firebase-tools@latest deploy --only firestore:rules --project=<YOUR_FIREBASE_PROJECT_ID>
   ```

   (Or paste the contents of `firestore.rules` into **Firestore Database → Rules** in the Firebase Console and click **Publish**.)

> **Note:** Until `flutterfire configure` is run, launching the app intentionally displays the **Firebase Setup Required** screen instead of using mock data.

## Running the App

```bash
flutter pub get
flutter run
```

## Quality Checks

```bash
dart format .
flutter analyze
flutter test
```

> **Verification Status:** Static analysis, formatting, and unit/widget tests have been executed locally. Live Firebase Auth and Cloud Firestore flows **have not been tested yet** because Firebase project credentials are not configured in this workspace.
