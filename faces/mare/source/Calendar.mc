import Toybox.Lang;
import Toybox.WatchUi;

// Time.FORMAT_SHORT uses Sunday = 1 and January = 1.
function dateLabel(weekday as Number, day as Number, month as Number) as String {
    var days = [Rez.Strings.Sun, Rez.Strings.Mon, Rez.Strings.Tue, Rez.Strings.Wed,
                Rez.Strings.Thu, Rez.Strings.Fri, Rez.Strings.Sat];
    var months = [Rez.Strings.Jan, Rez.Strings.Feb, Rez.Strings.Mar, Rez.Strings.Apr,
                  Rez.Strings.May, Rez.Strings.Jun, Rez.Strings.Jul, Rez.Strings.Aug,
                  Rez.Strings.Sep, Rez.Strings.Oct, Rez.Strings.Nov, Rez.Strings.Dec];
    var dayName = WatchUi.loadResource(days[weekday - 1]) as String;
    var monthName = WatchUi.loadResource(months[month - 1]) as String;
    return dayName + " " + day.format("%02d") + " " + monthName;
}
