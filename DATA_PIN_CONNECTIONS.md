# Data Pin Connections (ESP32 Slave Board)

## Components from Your Pictures

### 1. **16x2 LCD with I2C Adapter**

**Wires visible in picture:**
- Blue wire → **SDA pin**
- Green wire → **SCL pin**

**ESP32 Connections:**
- **Blue wire (SDA)** → **ESP32 GPIO 21**
- **Green wire (SCL)** → **ESP32 GPIO 22**

---

### 2. **MG90S Micro Servo (Pink Label)**

**Wires visible in picture:**
- Orange/Yellow wire → **Signal pin**

**ESP32 Connections:**
- **Orange/Yellow wire (Signal)** → **ESP32 GPIO 1** (for Dispense Servo)
  - OR **GPIO 4** (for Sealer Servo)
  - OR **GPIO 5** (for Door A Servo)
  - OR **GPIO 2** (for Door B Servo)

**Note:** Depende kung aling servo function ang gagamitin mo.

---

### 3. **SG90 Micro Servo (Blue)**

**Wires visible in picture:**
- Orange wire → **Signal pin**

**ESP32 Connections:**
- **Orange wire (Signal)** → **ESP32 GPIO 1** (for Dispense Servo)
  - OR **GPIO 4** (for Sealer Servo)
  - OR **GPIO 5** (for Door A Servo)
  - OR **GPIO 2** (for Door B Servo)

**Note:** Depende kung aling servo function ang gagamitin mo.

---

### 4. **DHT Temperature/Humidity Sensor**

**Wires visible in picture:**
- Pink/Magenta wire → **DAT pin**

**ESP32 Connections:**
- **Pink/Magenta wire (DAT)** → **ESP32 GPIO 14**

---

### 5. **HX711 Load Cell Amplifier**

**Wires visible in picture:**
- Brown wire → **DT pin** (Data)
- Pink wire → **SCK pin** (Clock)

**ESP32 Connections:**
- **Brown wire (DT)** → **ESP32 GPIO 19**
- **Pink wire (SCK)** → **ESP32 GPIO 18**

---

## Summary Table (Data Pins Only)

| Component | Wire Color | Pin Name | ESP32 GPIO |
|-----------|------------|----------|------------|
| **LCD I2C** | Blue | SDA | **GPIO 21** |
| **LCD I2C** | Green | SCL | **GPIO 22** |
| **DHT Sensor** | Pink/Magenta | DAT | **GPIO 14** |
| **HX711** | Brown | DT | **GPIO 19** |
| **HX711** | Pink | SCK | **GPIO 18** |
| **Servo (MG90S/SG90)** | Orange/Yellow | Signal | **GPIO 1, 2, 4, or 5** |

---

## Servo Pin Assignment Guide

Kung may 4 servos ka (Dispense, Sealer, Door A, Door B):

1. **Dispense Servo** (MG90S or SG90):
   - Orange/Yellow wire → **ESP32 GPIO 1**

2. **Sealer Servo** (MG90S or SG90):
   - Orange/Yellow wire → **ESP32 GPIO 4**

3. **Door A Servo** (MG90S or SG90):
   - Orange/Yellow wire → **ESP32 GPIO 5**

4. **Door B Servo** (MG90S or SG90):
   - Orange/Yellow wire → **ESP32 GPIO 2**

---

## Quick Reference

```
ESP32 GPIO 1  → Servo Dispense (Orange wire)
ESP32 GPIO 2  → Servo Door B (Orange wire)
ESP32 GPIO 4  → Servo Sealer (Orange wire)
ESP32 GPIO 5  → Servo Door A (Orange wire)
ESP32 GPIO 14 → DHT Sensor DAT (Pink wire)
ESP32 GPIO 18 → HX711 SCK (Pink wire)
ESP32 GPIO 19 → HX711 DT (Brown wire)
ESP32 GPIO 21 → LCD I2C SDA (Blue wire)
ESP32 GPIO 22 → LCD I2C SCL (Green wire)
```

---

## Important Notes

1. **Servo Signal Wires:** Parehong orange/yellow ang signal wire ng servos. Iba-ibahin mo lang ang GPIO pin depende sa function.

2. **HX711:** 
   - Brown wire = DT (Data) → GPIO 19
   - Pink wire = SCK (Clock) → GPIO 18

3. **LCD I2C:**
   - Blue wire = SDA → GPIO 21
   - Green wire = SCL → GPIO 22

4. **DHT Sensor:**
   - Pink/Magenta wire = DAT → GPIO 14

---

**⚠️ Reminder:** Hindi kasama dito ang VCC at GND connections. I-connect mo lang ang data pins na nakalista dito.

---

# Data Pin Connections (ESP32 Master Board)

## Additional Components from Your Pictures

### 6. **HC-SR04 Ultrasonic Sensor**

**Wires visible in picture:**
- Red wire → **Trig pin**
- Green wire → **Echo pin**

**ESP32 Connections (Master Board):**
- **Red wire (Trig)** → **ESP32 GPIO 4**
- **Green wire (Echo)** → **ESP32 GPIO 5**

---

### 7. **SIM900A GSM Module**

**Wires visible in picture:**
- Pink wire → **RXD pin** (Receive Data)
- Orange wire → **TXD pin** (Transmit Data)

**ESP32 Connections (Master Board):**
- **Pink wire (RXD)** → **ESP32 GPIO 9** (GSM_TX - ESP32 sends to GSM)
- **Orange wire (TXD)** → **ESP32 GPIO 10** (GSM_RX - ESP32 receives from GSM)

**Note:** 
- GSM RXD connects to ESP32 TX (GPIO 9)
- GSM TXD connects to ESP32 RX (GPIO 10)
- This is because TX connects to RX and vice versa

---

### 8. **Bluetooth Module (BT-2)**

**Wires visible in picture:**
- Purple wire → **RTX/TXD pin** (Serial Data)

**ESP32 Connections (Master Board):**
- **Purple wire (RTX/TXD)** → **ESP32 GPIO 2** (BT_RX) or **GPIO 15** (BT_TX)

**Note:** 
- Depende sa configuration, pero based sa code:
  - BT_RX → **ESP32 GPIO 2**
  - BT_TX → **ESP32 GPIO 15**
- Check mo kung TXD o RXD ang purple wire sa module

---

## Summary Table - Master Board (Data Pins Only)

| Component | Wire Color | Pin Name | ESP32 GPIO |
|-----------|------------|----------|------------|
| **HC-SR04** | Red | Trig | **GPIO 4** |
| **HC-SR04** | Green | Echo | **GPIO 5** |
| **SIM900A GSM** | Pink | RXD | **GPIO 9** (ESP32 TX) |
| **SIM900A GSM** | Orange | TXD | **GPIO 10** (ESP32 RX) |
| **Bluetooth BT-2** | Purple | RTX/TXD | **GPIO 2** (RX) or **GPIO 15** (TX) |

---

## Quick Reference - Master Board

```
ESP32 GPIO 2  → Bluetooth RX (Purple wire) - if used
ESP32 GPIO 4  → HC-SR04 Trig (Red wire)
ESP32 GPIO 5  → HC-SR04 Echo (Green wire)
ESP32 GPIO 9  → GSM TX (Pink wire from GSM RXD)
ESP32 GPIO 10 → GSM RX (Orange wire from GSM TXD)
ESP32 GPIO 15 → Bluetooth TX (Purple wire) - if used
ESP32 GPIO 13 → Relay IN1 (Control signal)
ESP32 GPIO 16 → Printer RX (HardwareSerial 1)
ESP32 GPIO 17 → Printer TX (HardwareSerial 1)
```

---

## Important Notes - Master Board

1. **GSM Module:**
   - Pink wire (GSM RXD) → ESP32 GPIO 9 (TX)
   - Orange wire (GSM TXD) → ESP32 GPIO 10 (RX)
   - Remember: TX connects to RX and vice versa

2. **HC-SR04 Ultrasonic:**
   - Red wire (Trig) → GPIO 4
   - Green wire (Echo) → GPIO 5

3. **Bluetooth Module:**
   - Purple wire → GPIO 2 (RX) or GPIO 15 (TX)
   - Check mo kung TXD o RXD ang pin na may purple wire

4. **Relay Module:**
   - Control signal → GPIO 13

5. **Thermal Printer:**
   - Uses HardwareSerial 1 (GPIO 16/17)

---

**⚠️ Reminder:** Hindi kasama dito ang VCC at GND connections. I-connect mo lang ang data pins na nakalista dito.

