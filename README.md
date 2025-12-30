# ARICE - Automated Rice Dispensing System

An IoT-based automated rice dispensing system with Flutter mobile app and ESP32 microcontroller.

## 📋 Important Details

**👉 See [APP_DETAILS.md](APP_DETAILS.md) for complete information about:**
- Tech stack and dependencies
- Device connection (ESP32 via Firebase)
- Pin connections and wiring
- Setup instructions
- Firebase configuration
- Communication flow

## 🚀 Quick Overview

### Tech Stack
- **Frontend:** Flutter (Dart 3.9.2)
- **Backend:** Firebase Realtime Database
- **Hardware:** ESP32 microcontroller
- **Communication:** WiFi → Firebase → Flutter App

### How It Works
1. ESP32 connects to WiFi and Firebase
2. ESP32 sends sensor data (weight, temperature, humidity) to Firebase
3. Flutter app reads sensor data from Firebase in real-time
4. Flutter app sends dispense commands to Firebase
5. ESP32 reads commands from Firebase and controls servos/actuators

### Key Features
- Real-time sensor monitoring
- Remote rice dispensing control
- Transaction history and analytics
- Multiple rice type selection
- Payment integration ready

## 📚 Documentation

- **[APP_DETAILS.md](APP_DETAILS.md)** - Complete app details, tech stack, and device connection
- **[FIREBASE_SETUP.md](FIREBASE_SETUP.md)** - Firebase setup guide
- **[ESP32_FIREBASE_SETUP.md](ESP32_FIREBASE_SETUP.md)** - ESP32 Firebase connection
- **[ACTUAL_PIN_CONNECTIONS.md](ACTUAL_PIN_CONNECTIONS.md)** - Pin wiring details
- **[CIRCUIT_CONNECTIONS.md](CIRCUIT_CONNECTIONS.md)** - Complete circuit diagram

## 🛠️ Getting Started

### Prerequisites
- Flutter SDK installed
- Arduino IDE with ESP32 board support
- Firebase project (arise-7f678)
- ESP32 development board

### Quick Start
```bash
# Install dependencies
flutter pub get

# Run the app
flutter run
```

For detailed setup instructions, see [APP_DETAILS.md](APP_DETAILS.md).

## 📱 Project Structure

```
arice/
├── lib/                    # Flutter app source code
│   ├── main.dart          # App entry point
│   ├── firebase_service.dart  # Firebase communication
│   ├── home_screen.dart   # Main UI
│   └── ...
├── android/               # Android configuration
├── ios/                   # iOS configuration
├── ARICE_TEST_MAIN.ino   # ESP32 main code
└── docs/                  # Documentation files
```

## 🔗 Firebase Project
- **Project ID:** arise-7f678
- **Database:** Realtime Database (Asia-Southeast1)
- **URL:** `https://arise-7f678-default-rtdb.asia-southeast1.firebasedatabase.app`

## 📞 Support

For setup help and troubleshooting, refer to:
- [APP_DETAILS.md](APP_DETAILS.md) - Complete setup guide
- [FIREBASE_SETUP.md](FIREBASE_SETUP.md) - Firebase configuration
- [ESP32_FIREBASE_SETUP.md](ESP32_FIREBASE_SETUP.md) - ESP32 setup
