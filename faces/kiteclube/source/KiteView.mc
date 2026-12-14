import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

class KiteView extends WatchUi.WatchFace {
    private const WHITE = 0xffffff;
    private const LIME = 0xd8ff00;
    private var _sleeping as Boolean = false;
    private var _qrStart as Number?;
    private var _dateKey as Number = -1;
    private var _date as CalendarLabel?;
    private var _windMinute as Number = -1;
    private var _wind as String = "-- kn";

    private var _diameter as Number;
    private var _background as BitmapType;
    private var _restMask as BitmapType;
    private var _clock as FontType;
    private var _metric as FontType;
    private var _sleepClock as FontType;
    private var _sleepDate as FontType;

    function initialize() {
        WatchFace.initialize();
        _diameter = System.getDeviceSettings().screenWidth;
        _background = WatchUi.loadResource(Rez.Drawables.Background) as BitmapType;
        _restMask = WatchUi.loadResource(Rez.Drawables.RestMask) as BitmapType;
        _clock = WatchUi.loadResource(Rez.Fonts.Clock) as FontType;
        _metric = WatchUi.loadResource(Rez.Fonts.Metric) as FontType;
        _sleepClock = WatchUi.loadResource(Rez.Fonts.SleepClock) as FontType;
        _sleepDate = WatchUi.loadResource(Rez.Fonts.SleepDate) as FontType;
    }

    // Use a 416 px grid. Round to the closest physical pixel.
    private function px(value as Number) as Number {
        return (value * _diameter + 208) / 416;
    }

    function onEnterSleep() as Void {
        _sleeping = true;
        _qrStart = null;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _sleeping = false;
        WatchUi.requestUpdate();
    }

    // Long press on the club logo or handle. A second hold anywhere closes it.
    function press(x as Number, y as Number) as Boolean {
        if (_sleeping) {
            return false;
        }
        if (_qrStart != null) {
            _qrStart = null;
        } else if (x >= px(122) && x <= px(294) && y >= px(331) && y <= px(405)) {
            _qrStart = System.getTimer();
        } else {
            return false;
        }
        WatchUi.requestUpdate();
        return true;
    }

    private function drawProfile(dc as Dc) as Void {
        // Keep the existing logo and handle. Never scale a QR on the watch.
        var qr = WatchUi.loadResource(Rez.Drawables.Instagram) as BitmapResource;
        dc.drawBitmap(0, 0, _background);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillRectangle(0, 0, _diameter, px(332));
        dc.drawBitmap((_diameter - qr.getWidth()) / 2, px(184) - qr.getHeight() / 2, qr);
    }

    function onUpdate(dc as Dc) as Void {
        var start = _qrStart;
        if (start != null) {
            if (System.getTimer() - start < 15000) {
                drawProfile(dc);
                return;
            }
            _qrStart = null;
        }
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
        dc.drawText(px(193), px(205), _clock, hour, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(px(223), px(205), _clock, minute, Graphics.TEXT_JUSTIFY_LEFT);
        if (period.length() > 0) {
            dc.drawText(px(362), px(256), _metric, period, Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.drawText(px(96), px(297), _metric, date.weekday + " " + date.day,
                    Graphics.TEXT_JUSTIFY_CENTER);
        var charge = System.getSystemStats().battery.toNumber();
        // Leave clearance after the battery terminal, including at 100%.
        dc.drawText(px(charge == 100 ? 342 : 337), px(297), _metric,
                    charge.toString() + "%", Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(charge <= 15 ? 0xff6032 : LIME, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px(281), px(310), charge * px(19) / 100, px(10));
        dc.setColor(LIME, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(191), px(297), _metric, _wind, Graphics.TEXT_JUSTIFY_LEFT);
    }

    // AMOLED: skip the artwork and metrics. Keep the shift in physical pixels.
    private function drawSleep(dc as Dc, time as String, date as String,
                               period as String, minute as Number) as Void {
        var dx = minute % 2;
        var dy = (minute / 2) % 2;
        var x = _diameter / 2 - 4 + dx * 8;
        var y = dy * 8 - 4;
        dc.setColor(0x949c9c, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(x, px(125) + y, _sleepClock, time, Graphics.TEXT_JUSTIFY_CENTER);
        if (period.length() > 0) {
            dc.drawText(x + px(149), px(194) + y, _metric, period, Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.setColor(0x65859b, Graphics.COLOR_BLACK);
        dc.drawText(x, px(234) + y, _sleepDate, date, Graphics.TEXT_JUSTIFY_CENTER);
        // Cycle through all four parities in screen coordinates, even as digits change.
        dc.drawBitmap(_diameter / 2 - px(180) + dx,
                      _diameter / 2 - px(92) + dy, _restMask);
    }
}
