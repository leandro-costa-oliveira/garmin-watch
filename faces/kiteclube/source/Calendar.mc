import Toybox.Lang;
import Toybox.WatchUi;

// Time.FORMAT_SHORT uses Sunday = 1 and January = 1.
class CalendarLabel {
    var weekday as String;
    var day as String;
    var month as String;

    function initialize(dayOfWeek as Number, dayOfMonth as Number, monthIndex as Number) {
        var days = [Rez.Strings.Sun, Rez.Strings.Mon, Rez.Strings.Tue, Rez.Strings.Wed,
                    Rez.Strings.Thu, Rez.Strings.Fri, Rez.Strings.Sat];
        var months = [Rez.Strings.Jan, Rez.Strings.Feb, Rez.Strings.Mar, Rez.Strings.Apr,
                      Rez.Strings.May, Rez.Strings.Jun, Rez.Strings.Jul, Rez.Strings.Aug,
                      Rez.Strings.Sep, Rez.Strings.Oct, Rez.Strings.Nov, Rez.Strings.Dec];
        weekday = WatchUi.loadResource(days[dayOfWeek - 1]) as String;
        day = dayOfMonth.format("%02d");
        month = WatchUi.loadResource(months[monthIndex - 1]) as String;
    }

    function label() as String {
        return weekday + " " + day + " " + month;
    }
}
