# ARICE Circuit Connections Documentation

## Overview
The ARICE system uses two ESP32 development boards (Master and Slave) connected via ESP-NOW, along with various sensors, actuators, and communication modules powered by solar panels and batteries.

---

## Power System Connections

### Solar Panel → Solar Charge Controller
- **Solar Panel (+)** → **Solar Charge Controller (Input +)**
- **Solar Panel (-)** → **Solar Charge Controller (Input -)**

### Solar Charge Controller → Battery 1
- **Solar Charge Controller (Battery +)** → **Battery 1 (+)**
- **Solar Charge Controller (Battery -)** → **Battery 1 (-)**

### Solar Charge Controller → Buck Converter 1 (Top)
- **Solar Charge Controller (Load +)** → **Buck Converter 1 (Input +)**

### Battery 1 → Buck Converter 2 (Bottom)
- **Battery 1 (+)** → **Buck Converter 2 (Input +)**
- **Battery 1 (-)** → **Buck Converter 2 (Input -)**

### Buck Converters → Breadboards
- **Buck Converter 1 (Output +)** → **Top Breadboard (VCC)**
- **Buck Converter 1 (Output -)** → **Top Breadboard (GND)**
- **Buck Converter 2 (Output +)** → **Bottom Breadboard (VCC)**
- **Buck Converter 2 (Output -)** → **Bottom Breadboard (GND)**

### Battery 2 → Relay Module
- **Battery 2 (+)** → **Relay Module (VCC)**
- **Battery 2 (-)** → **Relay Module (GND)**

---

## Top ESP32 (Slave Board) Connections

### Power
- **ESP32 (VIN)** → **Top Breadboard (VCC)** - 5V from Buck Converter 1
- **ESP32 (GND)** → **Top Breadboard (GND)**

### Servo Motors
- **Servo 1 (MG90S) - Dispense Servo**
  - **Brown (GND)** → **Top Breadboard (GND)**
  - **Red (VCC)** → **Top Breadboard (VCC)**
  - **Orange (Signal)** → **ESP32 GPIO 1** (`SERVO_DISPENSE`)

- **Servo 2 - Sealer Servo**
  - **Brown (GND)** → **Top Breadboard (GND)**
  - **Red (VCC)** → **Top Breadboard (VCC)**
  - **Orange (Signal)** → **ESP32 GPIO 4** (`SERVO_SEALER`)

- **Servo 3 - Door A**
  - **Brown (GND)** → **Top Breadboard (GND)**
  - **Red (VCC)** → **Top Breadboard (VCC)**
  - **Orange (Signal)** → **ESP32 GPIO 5** (`SERVO_DOOR_A`)

- **Servo 4 - Door B**
  - **Brown (GND)** → **Top Breadboard (GND)**
  - **Red (VCC)** → **Top Breadboard (VCC)**
  - **Orange (Signal)** → **ESP32 GPIO 2** (`SERVO_DOOR_B`)

### 16x2 LCD Display (with I2C Adapter)
- **I2C Adapter (VCC)** → **Top Breadboard (VCC)**
- **I2C Adapter (GND)** → **Top Breadboard (GND)**
- **I2C Adapter (SDA)** → **ESP32 GPIO 21** (I2C SDA)
- **I2C Adapter (SCL)** → **ESP32 GPIO 22** (I2C SCL)

### DHT11/DHT22 Temperature & Humidity Sensor
- **DHT (VCC/Red)** → **Top Breadboard (VCC)**
- **DHT (GND/Black)** → **Top Breadboard (GND)**
- **DHT (Data/Yellow)** → **ESP32 GPIO 14** (`DHT_PIN`)

### HX711 Load Cell Amplifier
- **HX711 (VCC)** → **Top Breadboard (VCC)**
- **HX711 (GND)** → **Top Breadboard (GND)**
- **HX711 (DT)** → **ESP32 GPIO 19** (`LC_DT`) ⚠️ **CHANGED from GPIO 21 to avoid conflict with I2C SDA**
- **HX711 (SCK)** → **ESP32 GPIO 18** (`LC_SCK`)

### LDR Light Sensor
- **LDR (One leg)** → **ESP32 GPIO 7** (`LDR_PIN`)
- **LDR (Other leg)** → **Top Breadboard (GND)** via 10kΩ resistor
- **LDR (Other leg)** → **Top Breadboard (VCC)** via pull-up

---

## Bottom ESP32 (Master Board) Connections

### Power
- **ESP32 (VIN)** → **Bottom Breadboard (VCC)** - 5V from Buck Converter 2
- **ESP32 (GND)** → **Bottom Breadboard (GND)**

### HC-SR04 Ultrasonic Sensor
- **HC-SR04 (VCC)** → **Bottom Breadboard (VCC)**
- **HC-SR04 (GND)** → **Bottom Breadboard (GND)**
- **HC-SR04 (Trig)** → **ESP32 GPIO 4** (`TRIG_PIN`) ⚠️ **CHANGED from GPIO 16 to avoid conflict with Printer**
- **HC-SR04 (Echo)** → **ESP32 GPIO 5** (`ECHO_PIN`) ⚠️ **CHANGED from GPIO 17 to avoid conflict with Printer**

### Bluetooth Module (BT-2)
- **Bluetooth (VCC)** → **Bottom Breadboard (VCC)** - 5V
- **Bluetooth (GND)** → **Bottom Breadboard (GND)**
- **Bluetooth (TXD)** → **ESP32 GPIO 2** (`BT_RX`) ⚠️ **CHANGED from GPIO 16 to avoid conflict**
- **Bluetooth (RXD)** → **ESP32 GPIO 15** (`BT_TX`) ⚠️ **CHANGED from GPIO 17 to avoid conflict**

### SIM900A GSM Module
- **GSM (VCC)** → **Bottom Breadboard (VCC)** - 5V
- **GSM (GND)** → **Bottom Breadboard (GND)**
- **GSM (TXD)** → **ESP32 GPIO 10** (`GSM_RX`)
- **GSM (RXD)** → **ESP32 GPIO 9** (`GSM_TX`)

### Relay Module (BESTEP)
- **Relay (VCC)** → **Battery 2 (+)** - 12V
- **Relay (GND)** → **Battery 2 (-)**
- **Relay (IN1)** → **ESP32 GPIO 13** (`RELAY_PIN`)
- **Relay (IN2)** → **ESP32 GPIO (Optional)** - If using second relay

### Thermal Printer
- **Printer (VCC)** → **Bottom Breadboard (VCC)**
- **Printer (GND)** → **Bottom Breadboard (GND)**
- **Printer (TXD)** → **ESP32 GPIO 17** (`PRINTER_TX`)
- **Printer (RXD)** → **ESP32 GPIO 16** (`PRINTER_RX`)

### Heater/Resistor (via Relay)
- **Heater Terminal 1** → **Relay Module (NO - Normally Open)**
- **Heater Terminal 2** → **Relay Module (COM - Common)**
- **Relay Module (COM)** → **Battery 2 (-)**

---

## ESP-NOW Communication

### Master ↔ Slave Communication
- **Master ESP32** and **Slave ESP32** communicate wirelessly via **ESP-NOW**
- No physical connections required
- Both ESP32s must be on the same WiFi channel (channel 0 by default)

---

## Pin Summary Table

### Top ESP32 (Slave Board - ARICE_CODE.ino)
| Component | Pin | GPIO | Function |
|-----------|-----|------|----------|
| Servo Dispense | Signal | GPIO 1 | Dispense control |
| Servo Door B | Signal | GPIO 2 | Door B control |
| Servo Sealer | Signal | GPIO 4 | Sealing control |
| Servo Door A | Signal | GPIO 5 | Door A control |
| LDR | Data | GPIO 7 | Light sensor |
| DHT11/22 | Data | GPIO 14 | Temp/Humidity |
| HX711 | SCK | GPIO 18 | Load cell clock |
| HX711 | DT | GPIO 19 | Load cell data ⚠️ **CHANGED from 21** |
| LCD I2C | SDA | GPIO 21 | I2C data (default ESP32 I2C) |
| LCD I2C | SCL | GPIO 22 | I2C clock (default ESP32 I2C) |
| Ultrasonic | Trig | GPIO 16 | Trigger (if on Slave) |
| Ultrasonic | Echo | GPIO 17 | Echo (if on Slave) |

### Bottom ESP32 (Master Board - ARICE_GSM_CODE.ino)
| Component | Pin | GPIO | Function |
|-----------|-----|------|----------|
| GSM | TX | GPIO 9 | GSM TX |
| GSM | RX | GPIO 10 | GSM RX |
| Relay | IN1 | GPIO 13 | Relay control |
| Printer | TX | GPIO 17 | Printer TX (HardwareSerial 1) |
| Printer | RX | GPIO 16 | Printer RX (HardwareSerial 1) |
| Ultrasonic | Trig | GPIO 4 | Trigger ⚠️ **CHANGED from 16** |
| Ultrasonic | Echo | GPIO 5 | Echo ⚠️ **CHANGED from 17** |
| Bluetooth | TXD | GPIO 15 | Bluetooth TX ⚠️ **CHANGED** |
| Bluetooth | RXD | GPIO 2 | Bluetooth RX ⚠️ **CHANGED** |

---

## Important Notes

1. **Power Requirements:**
   - ESP32 boards: 5V (via Buck Converters)
   - Servo motors: 5V (can use external power supply if needed)
   - Relay module: 12V (from Battery 2)
   - GSM module: 5V (but may need higher current)

2. **I2C Bus:**
   - LCD I2C adapter shares I2C bus (GPIO 21/22)
   - Ensure proper pull-up resistors on SDA/SCL (usually on I2C adapter)

3. **Serial Communication:**
   - GSM uses HardwareSerial(2) on GPIO 9/10
   - Printer uses HardwareSerial(1) on GPIO 16/17
   - Bluetooth uses SoftwareSerial or HardwareSerial

4. **ESP-NOW Setup:**
   - Both ESP32s must be initialized with ESP-NOW
   - Master board registers receive callback
   - Slave board sends data packets

5. **Ground Connections:**
   - All components must share common ground
   - Connect all GND pins to breadboard ground rails

6. **Voltage Levels:**
   - Most sensors operate at 3.3V or 5V
   - ESP32 GPIO pins are 3.3V tolerant
   - Use level shifters if connecting 5V components directly

---

## Troubleshooting

- **No communication between ESP32s:** Check ESP-NOW initialization and channel settings
- **Servo not moving:** Check power supply and signal connections
- **Sensors not reading:** Verify power and data pin connections
- **GSM not responding:** Check baud rate (9600) and power supply
- **Relay not switching:** Verify 12V power supply and control signal

---

## Circuit Diagram Reference

This documentation corresponds to the Cirkit Designer circuit diagram showing:
- Solar power generation and management
- Two ESP32 development boards
- Multiple sensors (DHT, Ultrasonic, LDR, Load Cell)
- Actuators (Servos, Relay, Heater)
- Communication modules (Bluetooth, GSM)
- Display (16x2 LCD with I2C)

