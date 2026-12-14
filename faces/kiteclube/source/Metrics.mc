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
