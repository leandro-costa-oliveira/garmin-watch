import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Minimal clock for checking the SDK and language packs before applying the artwork.
class MareView extends WatchUi.WatchFace {
    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var now = System.getClockTime();
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var time = now.hour.format("%02d") + ":" + now.min.format("%02d");
        var date = dateLabel(today.day_of_week as Number, today.day, today.month as Number);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(208, 110, Graphics.FONT_NUMBER_MILD, time, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(0x42efd6, Graphics.COLOR_TRANSPARENT);
        dc.drawText(208, 235, Graphics.FONT_SMALL, date, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
