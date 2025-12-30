# Firebase Realtime Database Setup Guide

This guide will help you connect your Arice Flutter app to Firebase Realtime Database.

## Prerequisites
- A Google account
- Flutter SDK installed
- Android Studio or VS Code with Flutter extensions

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select an existing project
3. Follow the setup wizard:
   - Enter project name (e.g., "Arice")
   - Enable/disable Google Analytics (optional)
   - Click "Create project"

## Step 2: Add Android App to Firebase

1. In Firebase Console, click the Android icon (or "Add app" > Android)
2. Enter your Android package name: `com.example.arice`
   - You can find this in `android/app/build.gradle.kts` under `applicationId`
3. Enter app nickname (optional): "Arice Android"
4. Click "Register app"
5. Download the `google-services.json` file
6. Place the file in: `android/app/google-services.json`

## Step 3: Add iOS App to Firebase (if needed)

1. In Firebase Console, click the iOS icon (or "Add app" > iOS)
2. Enter your iOS bundle ID (found in `ios/Runner.xcodeproj`)
3. Enter app nickname (optional): "Arice iOS"
4. Click "Register app"
5. Download the `GoogleService-Info.plist` file
6. Place the file in: `ios/Runner/GoogleService-Info.plist`
7. Open `ios/Runner.xcworkspace` in Xcode
8. Drag `GoogleService-Info.plist` into the Runner folder in Xcode

## Step 4: Enable Realtime Database

1. In Firebase Console, go to "Realtime Database" in the left menu
2. Click "Create Database"
3. Choose a location (select closest to your users)
4. Choose security rules:
   - For development: Start in **test mode** (allows read/write for 30 days)
   - For production: Use **locked mode** and set up proper rules
5. Click "Enable"

## Step 5: Set Up Database Rules (Important!)

1. In Realtime Database, go to the "Rules" tab
2. For development/testing, you can use:
```json
{
  "rules": {
    "riceTypes": {
      ".read": true,
      ".write": true
    },
    "arice": {
      ".read": true,
      ".write": true,
      "selection": {
        ".read": true,
        ".write": true
      },
      "sensors": {
        ".read": true,
        ".write": true
      },
      "status": {
        ".read": true,
        ".write": true
      },
      "command": {
        ".read": true,
        ".write": true
      },
      "events": {
        ".read": true,
        ".write": true
      }
    }
  }
}
```

3. For production, use more secure rules:
```json
{
  "rules": {
    "riceTypes": {
      ".read": true,
      ".write": "auth != null"
    },
    "arice": {
      ".read": true,
      ".write": "auth != null",
      "selection": {
        ".read": true,
        ".write": true
      },
      "sensors": {
        ".read": true,
        ".write": true
      },
      "status": {
        ".read": true,
        ".write": true
      },
      "command": {
        ".read": true,
        ".write": true
      },
      "events": {
        ".read": true,
        ".write": true
      }
    }
  }
}
```

4. Click "Publish"

## Step 6: Install Dependencies

Run the following command in your project root:
```bash
flutter pub get
```

## Step 7: Configure Firebase Options (Optional but Recommended)

If you want to use `firebase_options.dart` for better configuration:

1. Install Firebase CLI:
```bash
npm install -g firebase-tools
```

2. Install FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

3. Configure Firebase:
```bash
flutterfire configure
```

This will automatically generate `lib/firebase_options.dart` and configure your app.

## Step 8: Test the Connection

1. Run your app:
```bash
flutter run
```

2. The app should automatically:
   - Initialize Firebase on startup
   - Connect to Realtime Database
   - Load rice types from Firebase (or create default ones if database is empty)

## Database Structure

The app uses the following structure in Firebase Realtime Database:

```
{
  "riceTypes": {
    "-Nxxxxxxxxxxxxx": {
      "name": "Jasmine",
      "price": 50.00
    },
    "-Nyyyyyyyyyyyyy": {
      "name": "Basmati",
      "price": 60.00
    },
    "-Nzzzzzzzzzzzzz": {
      "name": "Brown Rice",
      "price": 45.00
    }
  },
  "arice": {
    "selection": {
      "riceName": "Jasmine",
      "price": 50.00,
      "weight": 1.0,
      "totalCost": 50.00,
      "timestamp": 1234567890
    },
    "sensors": {
      "temperature": 27.0,
      "humidity": 55.0,
      "storageLevel": 75.0,
      "light": 300.0,
      "currentWeight": 0.0
    },
    "status": {
      "state": "idle",
      "message": "System ready"
    },
    "command": {
      "target": 0.0
    },
    "events": {
      ...
    }
  }
}
```

## Troubleshooting

### Android Issues:
- **Error: "google-services.json not found"**
  - Make sure `google-services.json` is in `android/app/` directory
  - Clean and rebuild: `flutter clean && flutter pub get && flutter run`

- **Error: "Default FirebaseApp is not initialized"**
  - Make sure `Firebase.initializeApp()` is called in `main.dart` before `runApp()`

### iOS Issues:
- **Error: "GoogleService-Info.plist not found"**
  - Make sure the file is added to Xcode project (not just copied to folder)
  - Clean build folder in Xcode: Product > Clean Build Folder

### General Issues:
- **Database connection fails**
  - Check your internet connection
  - Verify Firebase project is active
  - Check database rules allow read/write
  - Verify package name/bundle ID matches Firebase configuration

## Security Notes

⚠️ **Important**: The test mode rules allow anyone to read/write your database. For production:
1. Set up proper authentication
2. Use secure database rules
3. Consider using Firebase Authentication for admin access
4. Enable App Check for additional security

## Next Steps

- Set up Firebase Authentication for secure admin login
- Add error handling and offline support
- Implement data validation
- Set up analytics and crash reporting

