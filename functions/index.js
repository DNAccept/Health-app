const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

/**
 * Scheduled Cloud Function (Runs Daily at Midnight)
 * Computes multi-day analytics (Time-in-Range %, CV% variability, eA1c)
 */
exports.computeDailyInsights = functions.pubsub
  .schedule("0 0 * * *")
  .onRun(async (context) => {
    const usersSnapshot = await db.collection("users").get();

    for (const userDoc of usersSnapshot.docs) {
      const uid = userDoc.id;
      const readingsSnap = await db
        .collection(`users/${uid}/readings`)
        .orderBy("timestamp", "desc")
        .limit(288) // Last 24 hours (assuming 5-min intervals)
        .get();

      if (readingsSnap.empty) continue;

      const values = [];
      readingsSnap.forEach((doc) => {
        const data = doc.data();
        if (data.glucoseEstimate) values.push(data.glucoseEstimate);
      });

      if (values.length === 0) continue;

      let inRange = 0;
      let low = 0;
      let high = 0;
      let sum = 0;

      values.forEach((v) => {
        sum += v;
        if (v < 70) low++;
        else if (v > 180) high++;
        else inRange++;
      });

      const total = values.length;
      const avg = sum / total;

      // Variance & CV%
      const variance = values.reduce((acc, v) => acc + Math.pow(v - avg, 2), 0) / total;
      const stdDev = Math.sqrt(variance);
      const cv = avg > 0 ? (stdDev / avg) * 100 : 0;
      const ea1c = (avg + 46.7) / 28.7;

      await db.doc(`users/${uid}/insights/daily`).set({
        periodType: "daily",
        timeInRange: (inRange / total) * 100,
        timeLow: (low / total) * 100,
        timeHigh: (high / total) * 100,
        avgGlucose: avg,
        variabilityScore: cv,
        estimatedHbA1c: ea1c,
        totalReadings: total,
        generatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    return null;
  });

/**
 * Cloud Function triggered on new Calibration Entry submission
 * Refits calibration offset regression and pushes updated coefficients
 */
exports.recalibrateModel = functions.firestore
  .document("users/{uid}/calibrations/{calibrationId}")
  .onCreate(async (snap, context) => {
    const uid = context.params.uid;
    const calibrationsSnap = await db
      .collection(`users/${uid}/calibrations`)
      .orderBy("timestamp", "desc")
      .limit(50)
      .get();

    if (calibrationsSnap.size < 3) {
      console.log(`User ${uid}: Insufficient calibration points (${calibrationsSnap.size}/3) for recalibration.`);
      return null;
    }

    let totalOffset = 0;
    let count = 0;

    calibrationsSnap.forEach((doc) => {
      const data = doc.data();
      if (data.referenceValue && data.pairedDeviceReading) {
        totalOffset += data.referenceValue - data.pairedDeviceReading;
        count++;
      }
    });

    const meanOffset = count > 0 ? totalOffset / count : 0;

    // Push updated model calibration coefficients back to user profile
    await db.doc(`users/${uid}/profile/config`).set(
      {
        calibrationOffset: meanOffset,
        lastRecalibratedAt: admin.firestore.FieldValue.serverTimestamp(),
        calibrationPointsCount: count,
      },
      { merge: true }
    );

    console.log(`User ${uid} recalibrated successfully with mean offset ${meanOffset.toFixed(2)} mg/dL.`);
    return null;
  });
