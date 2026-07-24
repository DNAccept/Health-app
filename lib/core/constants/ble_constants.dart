// Custom 128-bit GATT Profile UUIDs for Non-Invasive Glucose Monitoring Device (ESP32-C3)
class BleConstants {
  // Service UUID
  static const String glucoseServiceUuid = "00001808-0000-1000-8000-00805f9b34fb"; // Standard/Custom Glucose Service

  // Characteristic UUIDs
  static const String glucoseEstimateCharUuid = "00002a18-0000-1000-8000-00805f9b34fb"; // Live Glucose Estimate + Confidence
  static const String rawSignalCharUuid       = "00002a19-0000-1000-8000-00805f9b34fb"; // Raw PPG + Motion
  static const String deviceStatusCharUuid    = "00002a1a-0000-1000-8000-00805f9b34fb"; // Battery level, contact quality
  static const String configCharUuid          = "00002a1b-0000-1000-8000-00805f9b34fb"; // Push alert thresholds to device

  // Glucose Target Ranges (mg/dL)
  static const double targetMinMgDl = 70.0;
  static const double targetMaxMgDl = 180.0;
  static const double urgentLowMgDl = 54.0;
  static const double urgentHighMgDl = 250.0;

  // Defaults
  static const String defaultDeviceName = "GlucoWrist ESP32";
}
