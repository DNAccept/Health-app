# App & Cloud Infrastructure Plan
### Non-Invasive Glucose Monitoring & Prediction — David Anno & Nkansah Tabi

This plan picks up where the progress update leaves off (Flutter app, BLE sync, Firebase cloud) and lays out how to actually build it: what the app does, what lives in the cloud, how data moves between device → phone → cloud, and in what order to build it so you always have something demoable.

---

## 1. Where this fits in the system

```
[Wrist device]  --BLE-->  [Flutter app]  --HTTPS-->  [Firebase cloud]
   ESP32-C3                on-device            Firestore + Cloud Functions
   TFLite Micro             TFLite               + long-term inference
                            local cache
```

- **Device**: does the real-time inference (calibrated glucose estimate) and pushes raw + inferred readings over BLE.
- **App**: the only thing that talks to the device. Shows live readings, history, alerts, and is the pipe to the cloud.
- **Cloud**: doesn't do real-time inference — it does everything that needs *history*: trend detection, long-term model recalibration, multi-day pattern analysis (e.g. HbA1c-style estimates, meal-response patterns), backup, and multi-device/clinician access later.

Key design decision to lock in early: **the app must work with no cloud connection.** BLE + local storage is the core; Firebase is an enhancement layer. This matters a lot for a body-worn health device that might be used away from Wi-Fi/data.

---

## 2. Mobile App (Flutter)

### 2.1 Core screens
| Screen | Purpose |
|---|---|
| **Home / Live** | Current glucose estimate, trend arrow (rising/falling/stable), signal quality indicator (from PPG/motion confidence), battery, BLE connection status |
| **History** | Time-series chart (hour/day/week/month), zoomable, with calibration-glucometer entries overlaid as reference points |
| **Insights** (cloud-powered) | Long-term patterns pulled from cloud: time-in-range, overnight trends, variability score — populated once cloud inference exists |
| **Calibration** | Log a reference glucometer reading paired with a device reading — this is your training/validation data collection screen and matters as much as any other screen |
| **Alerts / Settings** | High/low thresholds, haptic alert config, BLE device management, data export |
| **Device pairing** | BLE scan/connect/bond, firmware version display |

### 2.2 BLE integration
- Use `flutter_blue_plus` (actively maintained, handles Android 12+ permission model correctly).
- Define a **custom GATT profile** now, even if minimal:
  - Glucose Estimate characteristic (notify) — value + timestamp + confidence
  - Raw Signal characteristic (notify, optional/debug build only)
  - Device Status characteristic (battery, sensor contact quality)
  - Config characteristic (write) — alert thresholds pushed to device
- Adopt the **Bluetooth SIG Continua/Glucose Profile conventions** loosely (you don't have to be strictly compliant, but structuring your GATT like existing glucose/CGM profiles now means less rework if you ever pursue interoperability).

### 2.3 Local data layer
- **SQLite via `drift`** (or `sqflite` if you want something lighter) for on-device history — this is the source of truth on the phone, independent of cloud reachability.
- Sync queue pattern: every reading is written locally first, then queued for upload; a background isolate/worker flushes the queue when connectivity is available.

### 2.4 State management
- `riverpod` is a reasonable default for a small team — good testability, avoids the boilerplate of BLoC for a project this size.

---

## 3. Cloud Infrastructure (Firebase)

### 3.1 Services to use
| Firebase service | Role |
|---|---|
| **Firebase Auth** | Anonymous auth to start (fastest path to a per-user data namespace); upgrade to email/Google sign-in only if you need multi-device or clinician sharing |
| **Cloud Firestore** | Time-series-ish storage for readings, calibration entries, user profile/config |
| **Cloud Functions** | Server-side long-term inference, aggregation jobs, alert digesting |
| **Firebase Storage** | Only if you start storing raw PPG waveform dumps for model retraining — not needed for MVP |
| **Firebase Cloud Messaging (FCM)** | Push notifications (e.g. "your 7-day trend report is ready") |

### 3.2 Firestore data model (starting point)
```
users/{uid}
  profile: { deviceId, alertThresholds, createdAt }

users/{uid}/readings/{readingId}
  timestamp, glucoseEstimate, confidence, hr, skinTemp, motionFlag

users/{uid}/calibrations/{calibrationId}
  timestamp, referenceGlucometerValue, pairedDeviceReading

users/{uid}/insights/{periodId}     <- written by Cloud Functions, read by app
  periodType: "daily"|"weekly"
  timeInRange, avgGlucose, variabilityScore, generatedAt
```
Keep raw high-frequency signal data **off Firestore** (cost + it's the wrong tool) — if you need it later for retraining, batch-upload to Storage as compressed files instead.

### 3.3 What "long-term inference" in the cloud actually means
This is the part your slide gestures at but doesn't specify yet — worth being concrete:
1. **Trend/variability analytics** (deterministic, not ML): rolling averages, time-in-range %, day/night comparison — a scheduled Cloud Function, cheap and useful immediately.
2. **Personalized recalibration**: as more paired calibration points accumulate, periodically refit the regression (MPR/SVR) per-user in the cloud and push updated model coefficients back to the device/app — this is where the cloud genuinely earns its place over just running TFLite Micro on-device.
3. **Pattern flagging** (later-stage, optional): e.g. flagging recurring post-meal spikes — this is the most "AI" part but also the most speculative; don't block MVP on it.

### 3.4 Security & privacy (non-optional for health data)
- Firestore security rules: every document scoped to `request.auth.uid == resource.data.uid`, no exceptions.
- Encrypt in transit (Firebase does this by default) — call this out explicitly in your thesis writeup since it's a real evaluation criterion for a body-worn medical device.
- Plan for **data export & deletion** (a settings-screen button) — good practice and an easy thing to point to in your final report re: data ethics.

---

## 4. Build order (so you always have a working demo)

| Phase | Deliverable | Depends on |
|---|---|---|
| **1. BLE skeleton** | App connects to dev-kit, displays live raw PPG/temp/motion values | Hardware dev-kit assembled |
| **2. Local history** | On-device glucose estimate stored + charted locally, no cloud yet | TFLite Micro model running on device |
| **3. Calibration screen** | Paired reference-glucometer logging — start collecting your training set here, in parallel with everything else | Phase 1 |
| **4. Cloud sync (basic)** | Anonymous auth, readings uploaded to Firestore, viewable across app restarts/reinstall | Phase 2 |
| **5. Cloud insights** | Scheduled Cloud Function computes daily/weekly aggregates, app reads `insights/` collection | Phase 4 + enough accumulated data |
| **6. Recalibration loop** | Cloud refits regression on accumulated calibration pairs, pushes updated coefficients to device | Phase 5 + calibration dataset |

Phases 1–3 can start **immediately**, in parallel with hardware procurement finishing — the app doesn't need the final PCB, just the dev-kit sensors on a breadboard talking over BLE.

---

## 5. Suggested next actions
- Stand up the Firebase project and lock in Firestore security rules before writing any app code that touches it (easy to forget once the app "works").
- Define the GATT profile as a shared doc/header both firmware and app code reference — avoids drift between the two teams.
- Start the calibration screen early even before the ML model is trained — you need the reference dataset regardless, and it's independent of everything else.
