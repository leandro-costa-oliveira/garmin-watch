import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

(:test)
function testCalendarBoundaries(logger as Logger) as Boolean {
    var first = (WatchUi.loadResource(Rez.Strings.Sun) as String) + " 01 " +
                (WatchUi.loadResource(Rez.Strings.Jan) as String);
    var last = (WatchUi.loadResource(Rez.Strings.Sat) as String) + " 31 " +
               (WatchUi.loadResource(Rez.Strings.Dec) as String);
    Test.assertEqual(first, new CalendarLabel(1, 1, 1).label());
    Test.assertEqual(last, new CalendarLabel(7, 31, 12).label());
    return true;
}

(:test)
function testHours(logger as Logger) as Boolean {
    Test.assertEqual("00", hourLabel(0, true));
    Test.assertEqual("12", hourLabel(0, false));
    Test.assertEqual("12", hourLabel(12, false));
    Test.assertEqual("01", hourLabel(13, false));
    Test.assertEqual("23", hourLabel(23, true));
    return true;
}

(:test)
function testMetrics(logger as Logger) as Boolean {
    Test.assertEqual("--", pulseLabel(null));
    Test.assertEqual("--", pulseLabel(0));
    Test.assertEqual("128", pulseLabel(128));
    return true;
}

(:test)
function testScreenResources(logger as Logger) as Boolean {
    var screen = Toybox.System.getDeviceSettings();
    var width = screen.screenWidth;
    var airport = WatchUi.loadResource(Rez.Drawables.Airport) as BitmapResource;
    Test.assertEqual(width, airport.getWidth());
    Test.assertEqual((166 * screen.screenHeight + 208) / 416, airport.getHeight());
    if (width >= 320) {
        var mask = WatchUi.loadResource(Rez.Drawables.RestMask) as BitmapResource;
        Test.assertEqual(2 * ((180 * width + 208) / 416), mask.getWidth());
        Test.assertEqual(2 * ((92 * screen.screenHeight + 208) / 416), mask.getHeight());
    }
    return true;
}

(:test)
function testWeeklyDistance(logger as Logger) as Boolean {
    Test.assertEqual("--", distanceLabel(null, ","));
    Test.assertEqual("0,0", distanceLabel(0, ","));
    Test.assertEqual("32,5", distanceLabel(32450, ","));
    Test.assertEqual("32.4", distanceLabel(32449, "."));
    Test.assertEqual("100", distanceLabel(99950, "."));
    Test.assertEqual(0, progress(null, 50));
    Test.assertEqual(0, progress(1000, 0));
    Test.assertEqual(9, progress(25000, 50));
    Test.assertEqual(17, progress(49999, 50));
    Test.assertEqual(18, progress(50000, 50));
    Test.assertEqual(18, progress(60000, 50));
    return true;
}

(:test)
function testWeekAcrossNewYear(logger as Logger) as Boolean {
    // 2025-12-29 through 2026-01-04, then the next Monday.
    var first = 1766966400;
    var noon = first + 43200 - Toybox.System.getClockTime().timeZoneOffset;
    for (var i = 0; i <= 7; i++) {
        var day = Toybox.Time.Gregorian.info(new Toybox.Time.Moment(noon + i * 86400),
                                               Toybox.Time.FORMAT_SHORT);
        Test.assertEqual(first / 86400 + (i == 7 ? 7 : 0), monday(day));
    }
    return true;
}
