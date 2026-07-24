import 'package:intl/intl.dart';

enum GlucoseUnit { mgDl, mmolL }

enum TrendDirection { risingFast, rising, stable, falling, fallingFast }

class GlucoseFormatter {
  static double convertMgDlToMmolL(double mgDl) {
    return mgDl / 18.018;
  }

  static String formatValue(double mgDl, GlucoseUnit unit) {
    if (unit == GlucoseUnit.mmolL) {
      return convertMgDlToMmolL(mgDl).toStringAsFixed(1);
    }
    return mgDl.round().toString();
  }

  static String unitString(GlucoseUnit unit) {
    return unit == GlucoseUnit.mmolL ? "mmol/L" : "mg/dL";
  }

  static String getTrendArrow(TrendDirection trend) {
    switch (trend) {
      case TrendDirection.risingFast:
        return "⇈";
      case TrendDirection.rising:
        return "↗";
      case TrendDirection.stable:
        return "→";
      case TrendDirection.falling:
        return "↘";
      case TrendDirection.fallingFast:
        return "⇊";
    }
  }

  static String getTrendLabel(TrendDirection trend) {
    switch (trend) {
      case TrendDirection.risingFast:
        return "Rising Quickly";
      case TrendDirection.rising:
        return "Rising";
      case TrendDirection.stable:
        return "Stable";
      case TrendDirection.falling:
        return "Falling";
      case TrendDirection.fallingFast:
        return "Falling Quickly";
    }
  }

  static String getStatusText(double mgDl) {
    if (mgDl < 54) return "Urgent Low";
    if (mgDl < 70) return "Low Glucose";
    if (mgDl > 250) return "Urgent High";
    if (mgDl > 180) return "High Glucose";
    return "In Range";
  }

  static String formatTimestamp(DateTime dt) {
    return DateFormat('HH:mm').format(dt);
  }

  static String formatDateShort(DateTime dt) {
    return DateFormat('MMM d, HH:mm').format(dt);
  }
}
