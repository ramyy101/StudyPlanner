# Study Planner

Flutter with Firebase email and password authentication. Schedule tasks by date, mark work complete, delete tasks and view overall progress. Each user's data lives at students/{uid}/tasks.

## Setup

1. Use Flutter with Dart 3.12.2 or later. Enable email/password authentication and create Cloud Firestore in a dedicated Firebase project.
2. Register Android application com.example.studyplanner and place google-services.json in android/app. For iOS add GoogleService-Info.plist to the Runner target with the bundle ID from Xcode. Never commit either file.
3. Publish firestore.rules to that dedicated project. The rules scope task access to the authenticated owner and validate fields.
4. Run `flutter pub get`, `flutter test` and `flutter run`.

Tests cover the login form and progress calculation. For integration testing, create two test accounts, add a task in one, verify the other cannot see it, then sign back in and complete and delete the task.
