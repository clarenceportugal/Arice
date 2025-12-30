# Complete Pin Connections Guide

## ESP32 Slave Board Connections

### ✅ Currently Connected (Based on Image):

| Component | Wire Color | ESP32 Pin | Code Definition | Status |
|-----------|------------|-----------|-----------------|--------|
| **LCD I2C SDA** | Black | GPIO 21 | Default I2C | ✅ Correct |
| **LCD I2C SCL** | Light Blue | GPIO 22 | Default I2C | ✅ Correct |
| **HX711 SCK** | Brown | GPIO 18 | `LC_SCK 18` | ✅ Correct |
| **HX711 DT** | Black | GPIO 21 | `LC_DT 19` | ❌ **CONFLICT!** Move to GPIO 19 |
| **DHT Sensor Data** | Pink | GPIO 32 | `DHT_PIN 14` | ❌ **WRONG PIN!** Move to GPIO 14 |
| **Servo Sealer** | Blue | GPIO 4 | `SERVO_SEALER 4` | ✅ Correct |
| **Servo Door A** | Green | GPIO 5 | (Removed) | ⚠️ Not used anymore |
| **HC-SR04 Trig** | Orange | GPIO 16 | `TRIG_PIN 16` | ✅ Correct |
| **HC-SR04 Echo** | Pink | GPIO 17 | `ECHO_PIN 17` | ✅ Correct |
| **LDR** | - | Not connected | `LDR_PIN 7` | ⚠️ Needs connection |

### ⚠️ Missing Connections:

| Component | Wire Color | ESP32 Pin | Code Definition | Action |
|-----------|------------|-----------|-----------------|--------|
| **Servo Dispense** | - | GPIO 12 | `SERVO_DISPENSE 12` | ⚠️ Connect wire |

### Other Wires (Unknown Function):
- **GPIO 2:** Grey wire
- **GPIO 3:** Blue wire
- **GPIO 13:** White wire
- **GPIO 25:** Orange wire
- **GPIO 26:** Purple wire
- **GPIO 27:** Brown wire
- **GPIO 33:** Brown wire

---

## ESP32 Master Board Connections

### GSM Module (SIM900A) Connections:

| SIM900A Pin | Wire Color | ESP32 Pin | Code Definition | Notes |
|-------------|-----------|-----------|-----------------|-------|
| **RXD** | Pink | GPIO 9 | `GSM_TX 9` | ESP32 TX → GSM RX (crossed) |
| **TXD** | Orange | GPIO 10 | `GSM_RX 10` | ESP32 RX → GSM TX (crossed) |
| **RST** | Yellow | - | Not defined | Optional |
| **DTR** | Green | - | Not defined | Optional |
| **RI** | Blue | - | Not defined | Optional |
| **DCD** | Purple | - | Not defined | Optional |
| **CTS** | Grey | - | Not defined | Optional |
| **RTS** | White | - | Not defined | Optional |
| **VCC** | Red | 5V | Power | Power supply |
| **GND** | Black | GND | Ground | Ground |

**Note:** GSM uses HardwareSerial 2 on ESP32:
- `GSM_RX = 10` means ESP32 RX2 (receives from GSM)
- `GSM_TX = 9` means ESP32 TX2 (transmits to GSM)
- **Connection is CROSSED:** ESP32 TX → GSM RXD, ESP32 RX → GSM TXD

### Bluetooth Module (BT-2) Connections:

| BT-2 Pin | Wire Color | ESP32 Pin | Code Definition | Notes |
|----------|-----------|-----------|-----------------|-------|
| **RTX TXD** | Purple | GPIO 15 | `BT_TX 15` | ESP32 TX → BT RX (if using SoftwareSerial) |
| **RX** | - | GPIO 2 | `BT_RX 2` | ESP32 RX → BT TX (if using SoftwareSerial) |
| **VH** | Red | 5V | Power | Power supply (6-9V) |
| **GND** | Black | GND | Ground | Ground |

**Note:** 
- Bluetooth module has "RTX TXD" label which likely means RXD/TXD combined
- Purple wire connects to this pin
- Code defines `BT_RX = 2` and `BT_TX = 15` for SoftwareSerial
- **Connection is CROSSED:** ESP32 TX → BT RX, ESP32 RX → BT TX

### Thermal Printer Connections:

| Printer Pin | Wire Color | ESP32 Pin | Code Definition | Notes |
|------------|-----------|-----------|-----------------|-------|
| **TX** | - | GPIO 17 | `PRINTER_TX 17` | ESP32 TX1 → Printer RX |
| **RX** | - | GPIO 16 | `PRINTER_RX 16` | ESP32 RX1 → Printer TX |
| **VCC** | Red | 5V | Power | Power supply |
| **GND** | Black | GND | Ground | Ground |

**Note:** Printer uses HardwareSerial 1 on ESP32:
- `PRINTER_TX = 17` means ESP32 TX1
- `PRINTER_RX = 16` means ESP32 RX1
- **Connection is CROSSED:** ESP32 TX → Printer RX, ESP32 RX → Printer TX

### HC-SR04 Ultrasonic Sensor (Master Board):

| HC-SR04 Pin | Wire Color | ESP32 Pin | Code Definition | Notes |
|-------------|-----------|-----------|-----------------|-------|
| **Trig** | Red | GPIO 4 | `TRIG_PIN 4` | Trigger pin |
| **Echo** | Green | GPIO 5 | `ECHO_PIN 5` | Echo pin |
| **VCC** | Red | 5V | Power | Power supply |
| **GND** | Black | GND | Ground | Ground |

**Note:** If HC-SR04 is on Master board, use GPIO 4 and 5. If on Slave board, use GPIO 16 and 17.

### Relay Module:

| Relay Pin | ESP32 Pin | Code Definition | Notes |
|-----------|-----------|-----------------|-------|
| **IN** | GPIO 13 | `RELAY_PIN 13` | Control pin |
| **VCC** | 5V | Power | Power supply |
| **GND** | GND | Ground | Ground |

---

## Summary of Required Fixes

### Slave Board:
1. ❌ **HX711 DT:** Move black wire from GPIO 21 → GPIO 19
2. ❌ **DHT Sensor:** Move pink wire from GPIO 32 → GPIO 14
3. ⚠️ **Servo Dispense:** Connect wire to GPIO 12
4. ⚠️ **LDR:** Connect wire to GPIO 7 (if used)

### Master Board:
✅ All connections appear correct based on code definitions.

---

## Serial Communication Pins Summary

### ESP32 Hardware Serial Pins:

| Serial Port | TX Pin | RX Pin | Usage |
|-------------|--------|--------|-------|
| **Serial (USB)** | GPIO 1 | GPIO 3 | USB Serial Monitor |
| **HardwareSerial 1** | GPIO 17 | GPIO 16 | Thermal Printer |
| **HardwareSerial 2** | GPIO 9 | GPIO 10 | GSM Module |

### Software Serial (if used):
- **Bluetooth:** TX = GPIO 15, RX = GPIO 2

---

## Important Notes:

1. **I2C Pins (Slave Board):**
   - SDA = GPIO 21 (default)
   - SCL = GPIO 22 (default)
   - **Cannot share GPIO 21 with HX711 DT!**

2. **Serial Communication:**
   - Always CROSSED: ESP32 TX → Module RX, ESP32 RX → Module TX
   - HardwareSerial pins are fixed (cannot change easily)
   - SoftwareSerial can use any GPIO pins

3. **Power Pins:**
   - 3.3V: For 3.3V components
   - 5V: For 5V components (GSM, Printer, Bluetooth)
   - GND: Common ground for all components

4. **GPIO 1 (UART TX):**
   - ⚠️ **NOT RECOMMENDED** for general use
   - Used for USB Serial communication
   - Can cause boot issues if pulled low

5. **Input-Only Pins:**
   - GPIO 34, 35, 36, 39 are input-only (no output capability)
   - Good for sensors like LDR (but GPIO 7 is fine too)

---

## Quick Reference: Wire Colors to ESP32 Pins

### Slave Board:
- **Black wire on GPIO 21:** LCD SDA (keep) OR HX711 DT (move to GPIO 19)
- **Light Blue wire on GPIO 22:** LCD SCL ✅
- **Brown wire on GPIO 18:** HX711 SCK ✅
- **Blue wire on GPIO 4:** Servo Sealer ✅
- **Green wire on GPIO 5:** (Old Servo Door A - not used)
- **Orange wire on GPIO 16:** HC-SR04 Trig ✅
- **Pink wire on GPIO 17:** HC-SR04 Echo ✅
- **Pink wire on GPIO 32:** DHT Sensor (move to GPIO 14) ❌

### Master Board:
- **Pink wire on GPIO 9:** GSM RXD (ESP32 TX2) ✅
- **Orange wire on GPIO 10:** GSM TXD (ESP32 RX2) ✅
- **Purple wire on GPIO 15:** Bluetooth RTX TXD ✅
- **Red wire on GPIO 4:** HC-SR04 Trig ✅
- **Green wire on GPIO 5:** HC-SR04 Echo ✅






