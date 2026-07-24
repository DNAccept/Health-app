# Non-Invasive Glucose Monitoring System — Progress Report

**Project:** Non-Invasive Glucose Monitoring & Prediction (Flutter App + Firebase Cloud)  
**Authors:** David Anno & Nkansah Tabi  
**Date:** July 22, 2026  
**Status:** In Progress — Core Architecture & 6 UI Screens Implemented

---

## Executive Summary

We have built the local-first mobile application architecture and cloud infrastructure foundation following the specifications in `app-cloud-infrastructure-plan.md` and approved `implementation_plan.md`. 

The system operates completely **offline-first** using on-device SQLite storage, a custom Bluetooth Low Energy (BLE) engine for the ESP32-C3 wristband, a built-in **BLE Mock Simulator** for parallel hardware testing, and Firebase Cloud integration for long-term analytics and model recalibration.

---

## Implemented Architecture & Components

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           FLUTTER MOBILE APP                            │
├───────────────────┬──────────────────────┬──────────────────────────────┤
│    UI FEATURE     │   STATE MANAGEMENT   │         DATA LAYER           │
│  - Live Monitor   │   - bleProvider      │ - DatabaseHelper (SQLite)    │
│  - History Chart  │   - glucoseProvider  │ - BleService (FlutterBlue)   │
│  - Calibration    │   - calibrationProv  │ - MockBleService (Sim)       │
│  - Insights       │   - insightsProvider │ - BlePacketParser            │
│  - Device Pairing │                      │                              │
│  - Settings       │                      │                              │
└───────────────────┴──────────────────────┴──────────────────────────────┘
                                    │
                         (Sync Queue when online)
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         FIREBASE CLOUD SYSTEM                           │
├──────────────────────────────────┬──────────────────────────────────────┤
│            FIRESTORE             │           CLOUD FUNCTIONS            │
│ - Strict security rules by UID   │ - computeDailyInsights (Cron job)    │
│ - /users/{uid}/readings          │ - recalibrateModel (Trigger)         │
│ - /users/{uid}/calibrations      │                                      │
└──────────────────────────────────┴──────────────────────────────────────┘
```

---

## Detailed Component Breakdown

### 1. Mobile App Skeleton & Android Environment
- **Project Structure:** Flutter project (`glucose_monitor`) configured for Android testing.
- **Permissions:** Configured `AndroidManifest.xml` with Android 12+ BLE permissions (`BLUETOOTH_SCAN` with `neverForLocation`, `BLUETOOTH_CONNECT`, `ACCESS_FINE_LOCATION`, `INTERNET`).
- **Dependencies (`pubspec.yaml`):** Added `flutter_riverpod`, `flutter_blue_plus`, `sqflite`, `path_provider`, `fl_chart`, `google_fonts`, `intl`, `uuid`.

### 2. Design System & Theme (`lib/core/theme/app_theme.dart`)
- **Theme:** Modern dark mode with slate background (`#0F172A`), card surface (`#1E293B`), and cyan/purple primary accents.
- **Glucose Target Indicators:**
  - Emerald Green (`#10B981`) for In-Range (70 – 180 mg/dL)
  - Amber (`#F59E0B`) for Low Glucose (<70 mg/dL)
  - Crimson Red (`#EF4444`) for High Glucose (>180 mg/dL)
- **Typography:** `Outfit` font family for high-legibility numerical glucose readings.

### 3. Local Data Storage & Sync Queue (`lib/data/local/database_helper.dart`)
- **Database:** SQLite database (`glucose_monitor.db`).
- **Tables:**
  - `readings`: Stores timestamp, glucoseEstimate, confidence %, heart rate, skin temp, motion flag, trend index, and sync flag. Indexed by timestamp descending.
  - `calibrations`: Stores reference finger-stick values paired with wrist device readings and error deltas.

### 4. BLE Engine & Mock Simulator (`lib/services/ble/`)
- **Custom GATT Profile (`lib/core/constants/ble_constants.dart`):** Defined custom 128-bit UUIDs for Glucose Service, Glucose Estimate, Raw Signal, Device Status, and Config.
- **Packet Parser (`ble_packet_parser.dart`):** Decodes 12-byte binary payload from ESP32-C3 into structured readings.
- **Hardware BLE (`ble_service.dart`):** Manages scanning, connection lifecycle, and notifications via `flutter_blue_plus`.
- **Mock Simulator (`mock_ble_service.dart`):** Generates realistic time-series glucose curves (incorporating simulated meal spikes, heart rate, skin temp, and PPG noise) for instant testing without hardware.

### 5. UI Screen Suite (`lib/features/`)

| Screen | Location | Features Implemented |
|---|---|---|
| **Live Monitor** | `lib/features/home/views/home_screen.dart` | Hero glucose display, animated trend arrow (↑/↓/→), status color ring, PPG confidence %, skin temp, heart rate, low/high alert banner. |
| **History** | `lib/features/history/views/history_screen.dart` | Interactive `fl_chart` graph with 1H, 24H, 7D, 30D selectors, target band shading, overlaid calibration points, average/min/max stats cards. |
| **Calibration** | `lib/features/calibration/views/calibration_screen.dart` | Reference finger-stick glucometer input form paired with wrist reading, error delta badge (+/- mg/dL), calibration set history. |
| **Insights** | `lib/features/insights/views/insights_screen.dart` | Time-In-Range (TIR) segmented bar, eA1c estimate, glucose variability (CV%), cloud inference status card. |
| **Device Pairing**| `lib/features/device/views/device_pairing_screen.dart` | Physical BLE scanner vs Mock Simulator toggle, RSSI signal meter, connected device profile details. |
| **Settings & Ethics**| `lib/features/settings/views/settings_screen.dart` | Low/High threshold sliders (50-260 mg/dL), haptic alerts toggle, unit switcher (mg/dL / mmol/L), CSV export, privacy & data deletion. |

### 6. Cloud Infrastructure & Firebase (`firestore.rules` & `functions/`)
- **Firestore Rules (`firestore.rules`):** Enforces strict document scoping to `request.auth.uid == userId`.
- **Cloud Functions (`functions/index.js`):**
  - `computeDailyInsights`: Scheduled nightly cron computing TIR %, average glucose, CV% variability, and eA1c.
  - `recalibrateModel`: Firestore trigger computing mean error offset across calibration pairs and writing updated model coefficients to `/users/{uid}/profile/config`.

---

## Codebase Map

- [pubspec.yaml](file:///c:/Users/david/OneDrive/Desktop/Project/Health_app/pubspec.yaml)
- [AndroidManifest.xml](file:///c:/Users/david/OneDrive/Desktop/Project/Health_app/android/app/src/main/AndroidManifest.xml)
- `lib/`
  - `main.dart`
  - `core/`
    - `constants/ble_constants.dart`
    - `theme/app_theme.dart`
    - `utils/glucose_formatter.dart`
  - `data/`
    - `models/glucose_reading.dart`
    - `models/calibration_entry.dart`
    - `models/insight_summary.dart`
    - `local/database_helper.dart`
  - `services/`
    - `ble/ble_constants.dart`
    - `ble/ble_packet_parser.dart`
    - `ble/ble_service.dart`
    - `ble/mock_ble_service.dart`
  - `providers/`
    - `ble_provider.dart`
    - `glucose_provider.dart`
    - `calibration_provider.dart`
    - `insights_provider.dart`
  - `features/`
    - `home/views/home_screen.dart`
    - `history/views/history_screen.dart`
    - `calibration/views/calibration_screen.dart`
    - `insights/views/insights_screen.dart`
    - `device/views/device_pairing_screen.dart`
    - `settings/views/settings_screen.dart`
    - `root/root_navigation_screen.dart`
- [firestore.rules](file:///c:/Users/david/OneDrive/Desktop/Project/Health_app/firestore.rules)
- `functions/`
  - `package.json`
  - `index.js`

---

## Next Steps

1. **Physical ESP32-C3 Integration:** Connect the physical ESP32-C3 wrist device over BLE and verify characteristic notifications against `BlePacketParser`.
2. **Firebase Project Connection:** Run `flutterfire configure` to generate `firebase_options.dart` and connect the live Firebase project for Firestore and Cloud Functions deployment.
