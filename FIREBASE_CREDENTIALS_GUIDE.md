# How to Get Firebase API_KEY and DATABASE_SECRET

## Step-by-Step Guide

### 1. Get API_KEY (Web API Key)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **arise-7f678** (or your project name)
3. Click the **gear icon ⚙️** (top left) → **Project Settings**
4. Scroll down to **Your apps** section
5. If you don't have a **Web app** yet:
   - Click **Add app** → Select **Web** icon (</>)
   - Register the app (nickname: "ESP32" or any name)
   - Click **Register app**
6. You'll see a config object like this:
   ```javascript
   const firebaseConfig = {
     apiKey: "AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXX",
     authDomain: "arise-7f678.firebaseapp.com",
     databaseURL: "https://arise-7f678-default-rtdb.firebaseio.com",
     projectId: "arise-7f678",
     storageBucket: "arise-7f678.appspot.com",
     messagingSenderId: "123456789012",
     appId: "1:123456789012:web:abcdef123456"
   };
   ```
7. **Copy the `apiKey` value** - this is your `API_KEY`

**Example:**
```cpp
#define API_KEY "AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
```

---

### 2. Get DATABASE_SECRET (Legacy Method)

⚠️ **Note:** Firebase has deprecated database secrets in newer versions. The Firebase_ESP_Client library may use different authentication methods.

#### Option A: Using Database Secret (Legacy - if still available)

1. In Firebase Console, go to **Project Settings**
2. Click **Service Accounts** tab
3. Look for **Database secrets** section
4. If you see "Show" or "Reveal" button, click it to reveal the secret
5. Copy the secret value

**If you don't see Database secrets:**
- This feature may have been removed from your Firebase project
- Use Option B instead

#### Option B: Using Service Account (Recommended for newer Firebase)

1. In Firebase Console, go to **Project Settings** → **Service Accounts** tab
2. Click **Generate new private key**
3. A JSON file will download - **DO NOT share this file publicly!**
4. Open the JSON file and look for:
   ```json
   {
     "type": "service_account",
     "project_id": "arise-7f678",
     "private_key_id": "...",
     "private_key": "-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n",
     "client_email": "...",
     ...
   }
   ```
5. You'll need to use the **private_key** and **client_email** for authentication

**However**, the Firebase_ESP_Client library version you're using might support a simpler method:

#### Option C: Using Anonymous Authentication (Simplest)

For development/testing, you can use anonymous authentication or leave DATABASE_SECRET empty if your database rules allow it.

**Check your code:** The Firebase_ESP_Client library might work with just the API_KEY if your database rules allow unauthenticated access.

---

### 3. Update Your Code

Replace in `ARICE_CODE.ino`:

```cpp
// WiFi Credentials
#define WIFI_SSID "YOUR_WIFI_NAME"           // Your WiFi network name
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"    // Your WiFi password

// Firebase Configuration
#define API_KEY "AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"  // From Project Settings > Your apps > Web app config
#define DATABASE_URL "https://arise-7f678-default-rtdb.firebaseio.com"  // Your database URL
#define DATABASE_SECRET ""  // Leave empty if using test mode rules, or use service account method
```

---

### 4. Alternative: Check Firebase_ESP_Client Library Documentation

The library you're using (`Firebase_ESP_Client`) might have updated authentication methods. Check:

1. **Library Documentation:**
   - In Arduino IDE: **Sketch > Include Library > Manage Libraries**
   - Find "Firebase ESP32 Client"
   - Check the documentation or examples

2. **Common Authentication Methods:**
   - **Anonymous Auth:** Leave DATABASE_SECRET empty, use test mode rules
   - **Service Account:** Use private key from service account JSON
   - **OAuth2:** More complex, for production use

---

### 5. Quick Test Setup (Development Only)

For quick testing, you can:

1. **Set Database Rules to Test Mode:**
   ```json
   {
     "rules": {
       ".read": true,
       ".write": true
     }
   }
   ```

2. **Leave DATABASE_SECRET empty or use empty string:**
   ```cpp
   #define DATABASE_SECRET ""
   ```

3. **Use only API_KEY:**
   ```cpp
   #define API_KEY "your_api_key_here"
   ```

⚠️ **Warning:** This is only for development! Never use test mode rules in production.

---

### 6. Verify Your Setup

After updating the code:

1. Upload to ESP32
2. Open Serial Monitor (115200 baud)
3. You should see:
   ```
   Connecting to WiFi...
   Connected! IP: 192.168.x.x
   Firebase initialized!
   ```

If you see errors, check:
- API_KEY is correct (no extra spaces)
- DATABASE_URL is correct
- WiFi credentials are correct
- Database rules allow access

---

## Example Values (Replace with YOUR actual values)

```cpp
// WiFi Credentials
#define WIFI_SSID "MyWiFiNetwork"
#define WIFI_PASSWORD "MyPassword123"

// Firebase Configuration
#define API_KEY "AIzaSyDd0U6UDEKFI7N6tuNzmpSx3U39WexF93E"  // Your actual API key
#define DATABASE_URL "https://arise-7f678-default-rtdb.firebaseio.com"
#define DATABASE_SECRET ""  // Leave empty for test mode, or use service account method
```

---

## Need Help?

If you're still having issues:

1. **Check Serial Monitor** for specific error messages
2. **Verify Firebase project** is active and Realtime Database is enabled
3. **Check database rules** allow read/write access
4. **Verify WiFi connection** is working
5. **Check library version** - update Firebase_ESP_Client if needed

