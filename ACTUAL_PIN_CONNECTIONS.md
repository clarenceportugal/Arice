# Actual Pin Connections (Based on Your Image)

## Pins Currently Connected in Your Image (ESP32 Slave Board)

### ✅ Currently Connected Pins:

1. **GPIO 4** → Blue wire (Servo Signal - Sealer)
2. **GPIO 5** → Green wire (Servo Signal - Door A)
3. **GPIO 16** → Orange wire (HC-SR04 Trig)
4. **GPIO 17** → Pink wire (HC-SR04 Echo)
5. **GPIO 18** → Brown wire (HX711 SCK)
6. **GPIO 21** → Black wire (HX711 DT) ⚠️ **CONFLICT with LCD SDA**
7. **GPIO 21** → Black wire (LCD I2C SDA) ⚠️ **CONFLICT with HX711 DT**
8. **GPIO 22** → Light Blue wire (LCD I2C SCL)
9. **GPIO 32** → Pink wire (DHT Sensor Data)

### Other Wires Visible:
- Orange wire on **VN** pin
- Purple wire on **GPIO 26**
- Brown wire on **GPIO 27**

---

## ⚠️ Issues Found:

### 1. **GPIO 21 Conflict**
- **HX711 DT** (Black wire) is on GPIO 21
- **LCD I2C SDA** (Black wire) is also on GPIO 21
- **Problem:** Cannot use both on the same pin!

### 2. **DHT Sensor Pin Mismatch**
- **Current:** GPIO 32 (Pink wire)
- **Code expects:** GPIO 14
- **Action needed:** Move DHT wire from GPIO 32 to GPIO 14

---

## Available/Unused GPIO Pins (Based on Image):

### Available Digital Pins:
- **GPIO 0** - Available (but be careful, used for boot mode)
- **GPIO 1** - ❌ NOT AVAILABLE (UART TX, used during boot)
- **GPIO 2** - Available (for Servo Door B)
- **GPIO 3** - Available (but used for Serial Monitor)
- **GPIO 7** - Available (for LDR - not connected yet)
- **GPIO 8** - Available
- **GPIO 9** - Available
- **GPIO 10** - Available
- **GPIO 12** - Available (for Servo Dispense - changed from GPIO 1)
- **GPIO 13** - Available
- **GPIO 14** - Available (should be used for DHT)
- **GPIO 15** - Available
- **GPIO 19** - Available (should be used for HX711 DT)
- **GPIO 23** - Available
- **GPIO 25** - Available
- **GPIO 26** - Has purple wire (unknown function)
- **GPIO 27** - Has brown wire (unknown function)
- **GPIO 32** - Currently has DHT (should move to GPIO 14)
- **GPIO 33** - Available

### Analog Input Pins (Input Only):
- **GPIO 34** - Available (Input only)
- **GPIO 35** - Available (Input only)
- **GPIO 36** - Available (Input only)
- **GPIO 39** - Available (Input only)

---

## Recommended Fixes:

### Fix 1: HX711 DT Pin
**Current:** GPIO 21 (conflicts with LCD SDA)  
**Should be:** GPIO 19  
**Action:** Move HX711 DT (black wire) from GPIO 21 to GPIO 19

### Fix 2: DHT Sensor Pin
**Current:** GPIO 32  
**Should be:** GPIO 14  
**Action:** Move DHT Sensor (pink wire) from GPIO 32 to GPIO 14

### Fix 3: Missing Connections
- **Servo Dispense** (GPIO 12) - Not visible in image, needs connection
  - ⚠️ **Note:** Changed from GPIO 1 (UART TX, not recommended for general use)
- **Servo Door B** (GPIO 2) - Not visible in image, needs connection
- **LDR** (GPIO 7) - Not visible in image, needs connection if used

---

## Corrected Pin Assignment (Based on Code):

| Component | Wire Color | Current Pin | Should Be | Status |
|-----------|------------|-------------|-----------|--------|
| **LCD SDA** | Black | GPIO 21 | GPIO 21 | ✅ Correct |
| **LCD SCL** | Light Blue | GPIO 22 | GPIO 22 | ✅ Correct |
| **HX711 SCK** | Brown | GPIO 18 | GPIO 18 | ✅ Correct |
| **HX711 DT** | Black | GPIO 21 | **GPIO 19** | ❌ Needs Fix |
| **DHT Data** | Pink | GPIO 32 | **GPIO 14** | ❌ Needs Fix |
| **Servo Sealer** | Blue | GPIO 4 | GPIO 4 | ✅ Correct |
| **Servo Dispense** | - | Not connected | **GPIO 12** | ⚠️ Missing |
| **HC-SR04 Trig** | Orange | GPIO 16 | GPIO 16 | ✅ Correct (if on Slave) |
| **HC-SR04 Echo** | Pink | GPIO 17 | GPIO 17 | ✅ Correct (if on Slave) |
| **LDR** | - | Not connected | GPIO 7 | ⚠️ Missing (if used) |

---

## Summary:

### ✅ Correctly Connected:
- LCD I2C (GPIO 21 SDA, GPIO 22 SCL)
- HX711 SCK (GPIO 18)
- Servo Sealer (GPIO 4)
- HC-SR04 (GPIO 16/17) - if staying on Slave board

### ❌ Needs Fixing:
1. **HX711 DT:** Move from GPIO 21 → GPIO 19
2. **DHT Sensor:** Move from GPIO 32 → GPIO 14

### ⚠️ Missing Connections:
1. **Servo Dispense:** Connect to **GPIO 12** (changed from GPIO 1 - UART TX not recommended)
2. **LDR:** Connect to GPIO 7 (if used)

### ❓ Unknown Connections:
- Purple wire on GPIO 26
- Brown wire on GPIO 27
- Orange wire on VN pin

---

**Action Items:**
1. Move HX711 DT wire from GPIO 21 to GPIO 19
2. Move DHT Sensor wire from GPIO 32 to GPIO 14
3. Connect Servo Dispense to **GPIO 12**
4. Connect LDR to GPIO 7 if needed

**Note:** 
- GPIO 1 is UART TX and is used during boot, so it's not recommended for general use. Changed SERVO_DISPENSE to GPIO 12 instead.
- Only 2 servos are used: Dispense (GPIO 12) and Sealer (GPIO 4). Door servos have been removed.

