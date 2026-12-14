import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

class MareView extends WatchUi.WatchFace {
    private const WHITE = 0xf6fbff;
    private const AQUA = 0x42efd6;
    private var _sleeping as Boolean = false;
    private var _dateKey as Number = -1;
    private var _date as CalendarLabel?;
    private var _windMinute as Number = -1;
    private var _wind as String = "-- kn";

    private var _background as BitmapType;
    private var _restMask as BitmapType;
    private var _clock as FontType;
    private var _day as FontType;
    private var _label as FontType;
    private var _metric as FontType;
    private var _windFont as FontType;
    private var _sleepClock as FontType;
    private var _sleepDate as FontType;

    function initialize() {
        WatchFace.initialize();
        _background = WatchUi.loadResource(Rez.Drawables.Background) as BitmapType;
        _restMask = WatchUi.loadResource(Rez.Drawables.RestMask) as BitmapType;
        _clock = WatchUi.loadResource(Rez.Fonts.Clock) as FontType;
        _day = WatchUi.loadResource(Rez.Fonts.Day) as FontType;
        _label = WatchUi.loadResource(Rez.Fonts.Label) as FontType;
        _metric = WatchUi.loadResource(Rez.Fonts.Metric) as FontType;
        _windFont = WatchUi.loadResource(Rez.Fonts.Wind) as FontType;
        _sleepClock = WatchUi.loadResource(Rez.Fonts.SleepClock) as FontType;
        _sleepDate = WatchUi.loadResource(Rez.Fonts.SleepDate) as FontType;
    }

    function onEnterSleep() as Void {
        _sleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _sleeping = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var now = Time.now();
        var today = Gregorian.info(now, Time.FORMAT_SHORT);
        var month = today.month as Number;
        var key = month * 100 + today.day;
        if (key != _dateKey) {
            _date = new CalendarLabel(today.day_of_week as Number, today.day, month);
            _dateKey = key;
        }

        var settings = System.getDeviceSettings();
        var hour = hourLabel(today.hour, settings.is24Hour);
        var minute = today.min.format("%02d");
        var period = settings.is24Hour ? "" : (today.hour < 12 ? "AM" : "PM");

        if (_sleeping) {
            drawSleep(dc, hour + ":" + minute, (_date as CalendarLabel).label(), period, now.value() / 60);
            return;
        }

        if (_windMinute != now.value() / 60) {
            var weather = Weather.getCurrentConditions();
            _wind = windLabel(weather == null ? null : weather.windSpeed);
            _windMinute = now.value() / 60;
        }
        drawActive(dc, hour, minute, period, _date as CalendarLabel);
    }

    private function drawActive(dc as Dc, hour as String, minute as String,
                                period as String, date as CalendarLabel) as Void {
        dc.drawBitmap(0, 0, _background);
        dc.setColor(WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(206, 92, _clock, hour, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(79, 175, _day, date.day, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(227, 37, _windFont, _wind, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(146, 348, _metric, pulseLabel(currentPulse()),
                    Graphics.TEXT_JUSTIFY_CENTER);

        var charge = System.getSystemStats().battery.toNumber();
        dc.drawText(242, 348, _metric, charge.toString() + "%", Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(charge <= 15 ? 0xff705b : AQUA, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(175, 354, charge * 22 / 100, 11);

        dc.setColor(AQUA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(206, 216, _clock, minute, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(79, 103, _label, date.weekday, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(79, 267, _label, date.month, Graphics.TEXT_JUSTIFY_CENTER);
        if (period.length() > 0) {
            dc.drawText(110, 47, _metric, period, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    // AMOLED: no image, sensors, timers or per-second partial updates.
    private function drawSleep(dc as Dc, time as String, date as String,
                               period as String, minute as Number) as Void {
        var dx = minute % 2;
        var dy = (minute / 2) % 2;
        var x = 204 + dx * 8;
        var y = dy * 8 - 4;
        dc.setColor(0x949c9c, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(x, 125 + y, _sleepClock, time, Graphics.TEXT_JUSTIFY_CENTER);
        if (period.length() > 0) {
            dc.drawText(x + 149, 194 + y, _metric, period, Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.setColor(0x579b89, Graphics.COLOR_BLACK);
        dc.drawText(x, 234 + y, _sleepDate, date, Graphics.TEXT_JUSTIFY_CENTER);
        // Cycle through all four parities in screen coordinates, even as digits change.
        dc.drawBitmap(28 + dx, 116 + dy, _restMask);
    }
}
