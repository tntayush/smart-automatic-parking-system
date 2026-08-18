# Smart Automatic Parking System

An ESP32-based smart parking prototype that detects parking-slot occupancy using an ultrasonic sensor and provides real-time parking information through a Flutter dashboard.

## Overview

Finding available parking spaces can be inefficient in crowded areas. This project demonstrates a simple IoT-based approach where an ultrasonic sensor monitors a parking slot and an ESP32 processes the sensor data.

The ESP32 creates its own Wi-Fi network and exposes the parking status through a lightweight HTTP API. A Flutter application connects to the ESP32 and displays the current parking-slot status to the user.

The current prototype monitors one parking slot, but the architecture can be extended to multiple slots and multiple floors.

---

## Features

* Real-time parking-slot occupancy detection
* Ultrasonic distance sensing
* ESP32-based embedded system
* ESP32 Wi-Fi Access Point
* HTTP REST-style API
* Flutter-based dashboard
* Automatic dashboard status updates
* Sensor error detection
* Parking-slot distance information
* Expandable architecture for multiple parking slots

---

## System Architecture

```text
              ┌─────────────────────┐
              │  Ultrasonic Sensor   │
              │      HC-SR04         │
              └──────────┬──────────┘
                         │
                         │ Distance
                         ▼
              ┌─────────────────────┐
              │        ESP32        │
              │                     │
              │ Sensor Processing   │
              │ Parking Detection   │
              │ HTTP Server         │
              └──────────┬──────────┘
                         │
                         │ Wi-Fi
                         ▼
              ┌─────────────────────┐
              │    Flutter App      │
              │                     │
              │ HTTP GET /status    │
              │ Parking Dashboard   │
              └─────────────────────┘
```

---

## How It Works

### 1. Vehicle Detection

The HC-SR04 ultrasonic sensor measures the distance between the sensor and the nearest object.

The ESP32 sends a short ultrasonic pulse and measures the time taken for the echo to return.

The approximate distance is calculated using:

```text
Distance = Time × Speed of Sound / 2
```

### 2. Parking Status

The current prototype uses a configurable threshold to determine whether the slot is occupied.

```text
Distance < 10 cm  →  OCCUPIED
Distance ≥ 10 cm  →  EMPTY
```

If the sensor does not receive an echo within the timeout period, the system reports:

```text
SENSOR_ERROR
```

### 3. ESP32 Web Server

The ESP32 creates a Wi-Fi Access Point:

```text
SSID: ESP32_Parking
```

The Flutter application can connect to this network and request:

```text
GET http://192.168.4.1/status
```

The ESP32 responds with JSON data such as:

```json
{
  "floor": 1,
  "slot": 2,
  "distance_cm": 7.4,
  "status": "occupied"
}
```

### 4. Flutter Dashboard

The Flutter application periodically requests the parking status from the ESP32.

The dashboard displays:

* Username
* Floor number
* Slot number
* Current status
* Measured distance
* Connection errors

The dashboard refreshes automatically every few seconds.

---

## Hardware Components

| Component                 | Purpose                                      |
| ------------------------- | -------------------------------------------- |
| ESP32                     | Main microcontroller and Wi-Fi communication |
| HC-SR04 Ultrasonic Sensor | Detects vehicle presence                     |
| Jumper Wires              | Circuit connections                          |
| Breadboard                | Prototype circuit assembly                   |
| Power Source              | Powers the ESP32 and sensor                  |

> **Important:** When using an HC-SR04 with an ESP32, the ECHO signal should be appropriately level-shifted because ESP32 GPIO pins use 3.3 V logic. A voltage divider or suitable level shifter should be used where required.

---

## Software Stack

### ESP32

* C++
* Arduino framework
* ESP32 Wi-Fi
* WebServer library
* HTTP/JSON communication

### Flutter

* Dart
* Flutter
* HTTP package
* Material UI

---

## Project Structure

```text
smart-automatic-parking-system/
│
├── README.md
│
├── esp32/
│   └── parking_server/
│       └── parking_server.ino
│
├── flutter_app/
│   └── lib/
│       └── main.dart
│
├── images/
│   ├── circuit.jpg
│   ├── prototype.jpg
│   └── dashboard.jpg
│
└── docs/
    └── architecture.png
```

---

## ESP32 API

### Endpoint

```text
GET /status
```

### Example Request

```text
http://192.168.4.1/status
```

### Example Response

```json
{
  "floor": 1,
  "slot": 2,
  "distance_cm": 7.4,
  "status": "occupied"
}
```

### Possible Status Values

| Status         | Meaning                               |
| -------------- | ------------------------------------- |
| `empty`        | Parking slot is available             |
| `occupied`     | Vehicle detected                      |
| `sensor_error` | Sensor did not return a valid reading |

---

## Setup

### 1. ESP32 Setup

Install the Arduino IDE and add ESP32 board support.

Open:

```text
esp32/parking_server/parking_server.ino
```

Connect the ultrasonic sensor according to your circuit.

The current pin configuration is:

```text
TRIG → GPIO 5
ECHO → GPIO 18
```

Upload the program to the ESP32.

Open the Serial Monitor at:

```text
115200 baud
```

The ESP32 should display its Wi-Fi information and IP address.

---

### 2. Connect to the ESP32

The ESP32 creates the following Wi-Fi network:

```text
Network: ESP32_Parking
Password: 12345678
```

Connect the device running the Flutter application to this network.

The default ESP32 Access Point address is:

```text
192.168.4.1
```

---

### 3. Flutter Setup

Navigate to the Flutter application:

```text
cd flutter_app
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

The application should be connected to the same ESP32 Wi-Fi network.

---

## Dashboard

The application provides a simple parking dashboard showing the current state of the monitored slot.

Example:

```text
┌──────────────────────────────┐
│       Parking Dashboard      │
├──────────────────────────────┤
│                              │
│       Hello, Ayush           │
│                              │
│             🚗               │
│                              │
│          Floor 1             │
│          Slot 2              │
│                              │
│         OCCUPIED             │
│                              │
│       Distance: 7.4 cm       │
│                              │
└──────────────────────────────┘
```

Add an actual screenshot of the application here:

```markdown
![Parking Dashboard](images/dashboard.jpg)
```

---

## Prototype

Add photographs of the physical prototype here.

### Hardware

```markdown
![Parking Prototype](images/prototype.jpg)
```

### Circuit

```markdown
![Circuit](images/circuit.jpg)
```

---

## Current Limitations

This is currently a prototype and has several limitations:

* Only one parking slot is monitored.
* The parking threshold is fixed in the firmware.
* The ESP32 operates as a local Wi-Fi Access Point.
* The system does not currently use cloud connectivity.
* The login system is a demonstration interface rather than real authentication.
* The application does not maintain historical parking data.
* No payment or reservation functionality is implemented.
* The system does not currently identify individual vehicles.
* Ultrasonic sensing can be affected by sensor placement and environmental conditions.

---

## Future Improvements

The project can be expanded into a larger smart parking platform.

### Multiple Parking Slots

Use multiple ultrasonic sensors to monitor several parking spaces.

```text
Slot 1 → Sensor 1
Slot 2 → Sensor 2
Slot 3 → Sensor 3
Slot 4 → Sensor 4
```

The ESP32 could provide the status of all slots through a single API.

### Multiple Floors

Multiple ESP32 nodes could be deployed across different floors and connected to a central backend.

### Cloud Connectivity

Instead of only communicating locally, the system could send data to a cloud backend.

Possible architecture:

```text
Sensors
   ↓
ESP32
   ↓
Wi-Fi
   ↓
Cloud Backend
   ↓
Database
   ↓
Flutter Application
```

### Parking Reservation

Users could reserve available parking spaces through the application.

### Vehicle Identification

Future versions could integrate:

* RFID
* QR codes
* License plate recognition
* Camera-based vehicle detection

### Analytics

Historical data could be collected to determine:

* Peak parking hours
* Average parking duration
* Frequently occupied slots
* Parking demand
* Floor utilization

### AI Integration

Machine learning could eventually be used to predict parking demand and estimate future slot availability.

---

## Future System Architecture

```text
                    ┌─────────────────┐
                    │  Parking Sensors│
                    └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │      ESP32       │
                    └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │ Cloud / Backend  │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
              ▼              ▼              ▼
         Mobile App      Database       Analytics
              │
              ▼
       Parking Dashboard
```

---

## Learning Outcomes

This project provided practical experience with:

* ESP32 programming
* Embedded systems
* Ultrasonic sensors
* GPIO communication
* Wi-Fi networking
* HTTP APIs
* JSON data exchange
* Flutter application development
* IoT system architecture
* Hardware-software integration
* Real-time sensor monitoring

---

## Challenges

### Reliable Distance Measurement

Ultrasonic readings can fluctuate because of object shape, positioning, and environmental conditions.

### Hardware Compatibility

ESP32 operates using 3.3 V logic, requiring care when connecting sensors with 5 V output signals.

### Network Communication

The Flutter application must be connected to the ESP32's local network to communicate with the server.

### Real-Time Updates

The application needs repeated requests to keep the parking status current.

---

## Project Status

**Current status:** Prototype

The current implementation successfully demonstrates:

* Vehicle detection using an ultrasonic sensor
* ESP32-based parking status processing
* Local Wi-Fi communication
* HTTP API communication
* Flutter parking dashboard
* Automatic status updates

---

## Team

**Ayush Singh**

B.Tech CSE (AI & Robotics)
VIT Chennai

---

## License

This project is intended for educational and experimental purposes.

You may modify and extend the project for learning and development.
