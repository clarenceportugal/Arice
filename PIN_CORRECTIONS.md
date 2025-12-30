# Pin Corrections Based on Circuit Diagram

## ⚠️ CRITICAL ISSUES FOUND AND FIXED

### 1. **Top ESP32 (Slave Board) - GPIO 21 Conflict**

**PROBLEM:**
- GPIO 21 was used for BOTH:
  - HX711 Load Cell DT (data pin)
  - LCD I2C SDA (I2C data line)

**SOLUTION:**
- Changed HX711 DT from GPIO 21 → **GPIO 19**
- LCD I2C SDA remains on GPIO 21 (default ESP32 I2C)
- LCD I2C SCL remains on GPIO 22 (default ESP32 I2C)

**Updated Pin Assignments (Slave Board):**
```
Servo Dispense: GPIO 1
Servo Door B:   GPIO 2
Servo Sealer:   GPIO 4
Servo Door A:   GPIO 5
LDR:            GPIO 7
DHT:            GPIO 14
HX711 SCK:      GPIO 18
HX711 DT:       GPIO 19  ← CHANGED (was 21)
LCD I2C SDA:    GPIO 21  ← Default I2C
LCD I2C SCL:    GPIO 22  ← Default I2C
Ultrasonic Trig: GPIO 16 (if on Slave)
Ultrasonic Echo: GPIO 17 (if on Slave)
```

---

### 2. **Bottom ESP32 (Master Board) - Multiple Conflicts**

**PROBLEM:**
- GPIO 16/17 were used for:
  - Printer (TX/RX)
  - Ultrasonic sensor (Trig/Echo)
  - Bluetooth (TXD/RXD)

**SOLUTION:**
- Printer: Keep GPIO 16/17 (HardwareSerial 1)
- Ultrasonic: Changed to GPIO 4/5 (if on Master board)
- Bluetooth: Changed to GPIO 2/15 (if using SoftwareSerial)

**Updated Pin Assignments (Master Board):**
```
Relay:          GPIO 13
Printer TX:     GPIO 17  ← HardwareSerial 1
Printer RX:     GPIO 16  ← HardwareSerial 1
GSM RX:         GPIO 10  ← HardwareSerial 2
GSM TX:         GPIO 9   ← HardwareSerial 2
Ultrasonic Trig: GPIO 4  ← CHANGED (if on Master)
Ultrasonic Echo: GPIO 5  ← CHANGED (if on Master)
Bluetooth RX:   GPIO 2  ← CHANGED (if using SoftwareSerial)
Bluetooth TX:   GPIO 15 ← CHANGED (if using SoftwareSerial)
```

---

## 📋 Complete Pin Summary

### Top ESP32 (Slave Board - ARICE_CODE.ino)
| Component | GPIO | Function | Notes |
|-----------|------|----------|-------|
| Servo Dispense | 1 | PWM | Dispense control |
| Servo Door B | 2 | PWM | Door B control |
| Servo Sealer | 4 | PWM | Sealing control |
| Servo Door A | 5 | PWM | Door A control |
| LDR | 7 | Analog Input | Light sensor |
| DHT11/22 | 14 | Digital | Temp/Humidity |
| HX711 SCK | 18 | Digital | Load cell clock |
| **HX711 DT** | **19** | **Digital** | **Load cell data (FIXED)** |
| **LCD I2C SDA** | **21** | **I2C** | **I2C data (default)** |
| **LCD I2C SCL** | **22** | **I2C** | **I2C clock (default)** |
| Ultrasonic Trig | 16 | Digital Output | (if on Slave) |
| Ultrasonic Echo | 17 | Digital Input | (if on Slave) |

### Bottom ESP32 (Master Board - ARICE_GSM_CODE.ino)
| Component | GPIO | Function | Notes |
|-----------|------|----------|-------|
| Relay IN1 | 13 | Digital Output | Relay control |
| Printer TX | 17 | HardwareSerial 1 | Thermal printer |
| Printer RX | 16 | HardwareSerial 1 | Thermal printer |
| GSM RX | 10 | HardwareSerial 2 | GSM module |
| GSM TX | 9 | HardwareSerial 2 | GSM module |
| **Ultrasonic Trig** | **4** | **Digital Output** | **(FIXED - if on Master)** |
| **Ultrasonic Echo** | **5** | **Digital Input** | **(FIXED - if on Master)** |
| **Bluetooth RX** | **2** | **SoftwareSerial** | **(FIXED - if used)** |
| **Bluetooth TX** | **15** | **SoftwareSerial** | **(FIXED - if used)** |

---

## 🔧 Hardware Connection Updates Needed

### If you're using LCD on Slave Board:
1. **HX711 Load Cell:**
   - DT pin: Connect to **GPIO 19** (NOT GPIO 21)
   - SCK pin: Connect to GPIO 18 (unchanged)

2. **LCD I2C:**
   - SDA: Connect to **GPIO 21** (default I2C)
   - SCL: Connect to **GPIO 22** (default I2C)

### If Ultrasonic is on Master Board:
1. **HC-SR04 Ultrasonic:**
   - Trig: Connect to **GPIO 4** (NOT GPIO 16)
   - Echo: Connect to **GPIO 5** (NOT GPIO 17)

### If Bluetooth is used on Master Board:
1. **Bluetooth Module:**
   - RX: Connect to **GPIO 2** (NOT GPIO 16)
   - TX: Connect to **GPIO 15** (NOT GPIO 17)

---

## ✅ Verification Checklist

- [ ] HX711 DT connected to GPIO 19 (not 21)
- [ ] LCD I2C SDA connected to GPIO 21
- [ ] LCD I2C SCL connected to GPIO 22
- [ ] No other components using GPIO 19, 21, or 22
- [ ] Ultrasonic sensor pins match board location (Slave vs Master)
- [ ] Bluetooth pins updated if used
- [ ] All ground connections shared
- [ ] Power connections correct (5V for most, 12V for relay)

---

## 📝 Notes

1. **I2C Bus:** ESP32 default I2C pins are GPIO 21 (SDA) and GPIO 22 (SCL). These cannot be shared with other digital pins.

2. **HardwareSerial:** ESP32 has multiple hardware serial ports:
   - Serial 0: GPIO 1 (TX), GPIO 3 (RX) - Usually for Serial Monitor
   - Serial 1: GPIO 9 (TX), GPIO 10 (RX) - Used for GSM
   - Serial 2: GPIO 16 (TX), GPIO 17 (RX) - Used for Printer

3. **Ultrasonic Location:** Check your circuit diagram to confirm which ESP32 board the ultrasonic sensor is connected to.

4. **Bluetooth:** If not using Bluetooth, you can ignore those pin assignments.

---

## 🚨 Important Reminders

- **Always verify pin connections match the code**
- **Test one component at a time**
- **Use a multimeter to verify connections**
- **Check for loose connections**
- **Ensure proper power supply for each component**

