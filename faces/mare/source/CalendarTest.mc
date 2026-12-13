import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

(:test)
function testCalendarBoundaries(logger as Logger) as Boolean {
    var first = (WatchUi.loadResource(Rez.Strings.Sun) as String) + " 01 " +
                (WatchUi.loadResource(Rez.Strings.Jan) as String);
    var last = (WatchUi.loadResource(Rez.Strings.Sat) as String) + " 31 " +
               (WatchUi.loadResource(Rez.Strings.Dec) as String);
    Test.assertEqual(first, dateLabel(1, 1, 1));
    Test.assertEqual(last, dateLabel(7, 31, 12));
    return true;
}
