import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;

function hourLabel(hour as Number, is24 as Boolean) as String {
    return (is24 ? hour : (hour + 11) % 12 + 1).format("%02d");
}

function pulseLabel(bpm as Number?) as String {
    return bpm == null || bpm <= 0 || bpm >= 255 ? "--" : bpm.toString();
}

function currentPulse() as Number? {
    var bpm = Activity.getActivityInfo().currentHeartRate;
    if (bpm != null && bpm > 0 && bpm < 255) {
        return bpm;
    }
    if (ActivityMonitor has :getHeartRateHistory && ActivityMonitor has :HeartRateIterator &&
        ActivityMonitor has :HeartRateSample) {
        var latest = ActivityMonitor.getHeartRateHistory(new Time.Duration(120), true).next();
        if (latest != null) {
            return latest.heartRate;
        }
    }
    return null;
}

// Convert local calendar fields to a day number independent of DST offsets.
function localDay(info as Gregorian.Info) as Number {
    return Gregorian.moment({:year => info.year, :month => info.month as Number,
        :day => info.day, :hour => 0, :minute => 0, :second => 0}).value() / 86400;
}

function monday(info as Gregorian.Info) as Number {
    return localDay(info) - ((info.day_of_week as Number) + 5) % 7;
}

function weeklyMeters(now as Time.Moment, today as Gregorian.Info) as Number? {
    if (Activity has :SPORT_RUNNING && Toybox has :UserProfile && UserProfile has :getUserActivityHistory) {
        var first = monday(today);
        var total = 0;
        var history = UserProfile.getUserActivityHistory();
        for (var run = history.next(); run != null; run = history.next()) {
            var start = run.startTime;
            var meters = run.distance;
            if (run.type == Activity.SPORT_RUNNING && start != null && meters != null &&
                meters > 0 && start.value() <= now.value() &&
                localDay(Gregorian.info(start, Time.FORMAT_SHORT)) >= first) {
                total += meters;
            }
        }
        return total;
    }
    return null;
}

function distanceLabel(meters as Number?, separator as String) as String {
    if (meters == null) {
        return "--";
    }
    var tenths = (meters + 50) / 100;
    if (tenths >= 1000) {
        return ((meters + 500) / 1000).toString();
    }
    return (tenths / 10).toString() + separator + (tenths % 10).toString();
}

function progress(meters as Number?, goalKm as Number) as Number {
    if (meters == null || goalKm <= 0) {
        return 0;
    }
    return meters >= goalKm * 1000 ? 18 : meters * 18 / (goalKm * 1000);
}

function weeklyGoal() as Number {
    if (Application has :Properties) {
        var km = Application.Properties.getValue("WeeklyKm");
        if (km instanceof Number && km > 0 && km <= 999) {
            return km;
        }
    }
    return 50;
}
