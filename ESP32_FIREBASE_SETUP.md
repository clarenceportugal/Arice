# ESP32 Firebase Realtime Database Setup Guide

This guide will help you connect your ESP32 (ARICE_CODE.ino) to Firebase Realtime Database.

## Prerequisites
- ESP32 development board
- Arduino IDE with ESP32 board support
- Firebase project (arise-7f678)
- WiFi network credentials

## Step 1: Install Required Libraries

In Arduino IDE, go to **Sketch > Include Library > Manage Libraries** and install:

1. **Firebase ESP32 Client** by Mobizt
   - Search for "Firebase ESP32 Client"
   - Install version 4.x or later

2. **ArduinoJson** by Benoît Blanchon
   - Usually installed automatically with Firebase library
   - If not, install version 6.x or later

3. **ESP32Servo** (if not already installed)
   - Search for "ESP32Servo"

4. **HX711** (if not already installed)
   - Search for "HX711"

5. **DHT sensor library** (if not already installed)
   - Search for "DHT sensor library"

## Step 2: Get Firebase Credentials

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **arise-7f678**
3. Click the gear icon ⚙️ > **Project Settings**
4. Scroll down to **Your apps** section
5. If you don't have a web app, click **Add app** > **Web** (</>) icon
6. Register the app (nickname: "ESP32")
7. Copy the **API Key** from the config

### Get Database URL and Secret:

1. In Firebase Console, go to **Realtime Database**
2. Copy the **Database URL** (e.g., `https://arise-7f678-default-rtdb.firebaseio.com`)
3. For Database Secret:
   - Go to **Project Settings** > **Service Accounts** tab
   - Click **Generate new private key** (if using legacy method)
   - OR use the newer method:
     - Go to **Realtime Database** > **Rules** tab
     - For development, you can use test mode rules temporarily
     - For production, set up proper authentication

## Step 3: Configure the Code

Open `ARICE_CODE.ino` and update these values:

```cpp
// WiFi Credentials
#define WIFI_SSID "YOUR_WIFI_SSID"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"

// Firebase Configuration
#define API_KEY "YOUR_FIREBASE_API_KEY"  // From Firebase Console
#define DATABASE_URL "https://arise-7f678-default-rtdb.firebaseio.com"  // Your database URL
#define DATABASE_SECRET "YOUR_DATABASE_SECRET"  // From Service Accounts (if using legacy auth)
```

**Note:** If using the newer Firebase authentication method, you may need to use Firebase Authentication tokens instead of database secrets. Check the Firebase_ESP_Client library documentation for the latest authentication method.

## Step 4: Set Up Firebase Database Structure

The ESP32 will use the following paths in Firebase:

```
/arice/
  ├── command/
  │   └── target (float) - Target weight to dispense
  ├── sensors/
  │   ├── temperature (float)
  │   ├── humidity (float)
  │   ├── level (int) - Storage level percentage
  │   ├── light (int) - Light sensor percentage
  │   └── weight (float) - Current weight on scale
  ├── status/
  │   ├── state (string) - Current state: "idle", "dispensing", "sealing", "complete"
  │   ├── message (string) - Status message
  │   └── currentState (int) - State machine number
  └── events/
      └── [timestamp]/
          ├── type (string) - Event type: "START", "RELAY", "DONE"
          ├── val1, val2 (float)
          ├── val3 (int)
          ├── boolVal (bool)
          └── timestamp (long)
```

## Step 5: Set Up Database Rules

In Firebase Console > Realtime Database > Rules, use these rules for development:

```json
{
  "rules": {
    "arice": {
      ".read": true,
      ".write": true,
      "command": {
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
      "events": {
        ".read": true,
        ".write": true
      }
    }
  }
}
```

**⚠️ Security Warning:** These rules allow anyone to read/write. For production:
- Set up Firebase Authentication
- Use authenticated rules: `".read": "auth != null", ".write": "auth != null"`
- Or use more specific rules based on your security needs

## Step 6: Upload and Test

1. Connect your ESP32 to your computer
2. Select the correct board and port in Arduino IDE
3. Upload the code
4. Open Serial Monitor (115200 baud)
5. You should see:
   - WiFi connection status
   - Firebase initialization
   - Sensor data being sent every 2 seconds

## Step 7: Test Commands from Flutter App

In your Flutter app, you can send commands to the ESP32:

```dart
// Send dispense command
FirebaseDatabase.instance.ref('/arice/command/target').set(2.5); // Dispense 2.5 kg
```

## Step 8: Monitor in Firebase Console

1. Go to Firebase Console > Realtime Database
2. You should see data updating in real-time:
   - Sensor values under `/arice/sensors/`
   - Status under `/arice/status/`
   - Events under `/arice/events/`

## Troubleshooting

### ESP32 won't connect to WiFi
- Check SSID and password are correct
- Ensure WiFi is 2.4GHz (ESP32 doesn't support 5GHz)
- Check signal strength

### Firebase connection fails
- Verify API_KEY is correct
- Check DATABASE_URL format (should end with `.firebaseio.com`)
- Ensure database is created and rules allow access
- Check Serial Monitor for specific error messages

### Data not appearing in Firebase
- Check database rules allow write access
- Verify WiFi connection is stable
- Check Serial Monitor for Firebase error messages
- Ensure Firebase library is properly installed

### Servos not working
- Check pin connections
- Verify servo power supply (may need external power)
- Test servos individually

### Scale readings incorrect
- Calibrate the HX711 scale (adjust `CALIBRATION` constant)
- Ensure scale is properly tared before use
- Check wiring connections

## Integration with Flutter App

Your Flutter app can now:
1. **Read sensor data** in real-time:
   ```dart
   FirebaseDatabase.instance.ref('/arice/sensors').onValue.listen((event) {
     // Update UI with sensor data
   });
   ```

2. **Send dispense commands**:
   ```dart
   FirebaseDatabase.instance.ref('/arice/command/target').set(weight);
   ```

3. **Monitor system status**:
   ```dart
   FirebaseDatabase.instance.ref('/arice/status').onValue.listen((event) {
     // Update UI with status
   });
   ```

## Next Steps

- Add error handling and reconnection logic
- Implement authentication for production
- Add data validation
- Set up alerts/notifications based on sensor readings
- Add historical data logging

