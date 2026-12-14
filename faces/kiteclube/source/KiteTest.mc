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
    Test.assertEqual("-- kn", windLabel(null));
    Test.assertEqual("-- kn", windLabel(-1.0));
    Test.assertEqual("0 kn", windLabel(0.0));
    Test.assertEqual("18 kn", windLabel(9.26));
    Test.assertEqual("19 kn", windLabel(10.0));
    return true;
}

(:test)
function testScreenResources(logger as Logger) as Boolean {
    var screen = Toybox.System.getDeviceSettings();
    var width = screen.screenWidth;
    var background = WatchUi.loadResource(Rez.Drawables.Background) as BitmapResource;
    var mask = WatchUi.loadResource(Rez.Drawables.RestMask) as BitmapResource;
    Test.assertEqual(width, screen.screenHeight);
    Test.assertEqual(width, background.getWidth());
    Test.assertEqual(width, background.getHeight());
    Test.assertEqual(2 * ((180 * width + 208) / 416), mask.getWidth());
    Test.assertEqual(2 * ((92 * width + 208) / 416), mask.getHeight());
    return true;
}

(:test)
function testProfileGesture(logger as Logger) as Boolean {
    var face = new KiteView();
    var width = Toybox.System.getDeviceSettings().screenWidth;
    var center = width / 2;
    var logo = width * 85 / 100;
    var handle = width * 93 / 100;
    Test.assert(!face.press(center, center));
    Test.assert(!face.press(0, logo));
    Test.assert(face.press(center, logo));
    Test.assert(face.press(center, center));
    Test.assert(!face.press(center, center));
    Test.assert(face.press(center, handle));
    face.onEnterSleep();
    Test.assert(!face.press(center, logo));
    face.onExitSleep();
    Test.assert(!face.press(center, center));
    var code = WatchUi.loadResource(Rez.Drawables.Instagram) as BitmapResource;
    Test.assertEqual(code.getHeight(), code.getWidth());
    Test.assert(code.getWidth() <= width * 65 / 100);
    return true;
}
