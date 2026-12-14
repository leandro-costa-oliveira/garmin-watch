import Toybox.Lang;
import Toybox.Math;

function hourLabel(hour as Number, is24 as Boolean) as String {
    return (is24 ? hour : (hour + 11) % 12 + 1).format("%02d");
}

function windLabel(metersPerSecond as Float?) as String {
    if (metersPerSecond == null || metersPerSecond < 0) {
        return "-- kn";
    }
    return Math.round(metersPerSecond * 3600 / 1852).toNumber().toString() + " kn";
}

function pulseLabel(bpm as Number?) as String {
    return bpm == null || bpm <= 0 ? "--" : bpm.toString();
}

// Wrist HR may be absent from Activity.Info outside an activity.
function currentPulse() as Number? {
    var bpm = Toybox.Activity.getActivityInfo().currentHeartRate;
    if (bpm != null && bpm > 0) {
        return bpm;
    }
    var latest = Toybox.ActivityMonitor.getHeartRateHistory(new Toybox.Time.Duration(120), true).next();
    if (latest == null || latest.heartRate == Toybox.ActivityMonitor.INVALID_HR_SAMPLE) {
        return null;
    }
    return latest.heartRate;
}
