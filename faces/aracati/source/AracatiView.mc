import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class AracatiView extends WatchUi.WatchFace {
    private const WHITE = 0xfffaf0;
    private var _aqua as Number = 0x00eddf;
    private var _width as Number;
    private var _height as Number;
    private var _mono as Boolean;
    private var _amoled as Boolean;
    private var _sleeping as Boolean = false;
    private var _dateKey as Number = -1;
    private var _date as String = "";
    private var _lastMinute as Number = -1;
    private var _distance as String = "--";
    private var _segments as Number = 0;
    private var _unit as String;
    private var _separator as String;
    private var _airport as BitmapType;
    private var _heart as BitmapType;
    private var _shoe as BitmapType;
    private var _mask as BitmapType;
    private var _clock as FontType;
    private var _label as FontType;
    private var _metric as FontType;
    private var _small as FontType;
    private var _sleepClock as FontType;
    private var _sleepDate as FontType;

    function initialize() {
        WatchFace.initialize();
        var settings = System.getDeviceSettings();
        _width = settings.screenWidth;
        _height = settings.screenHeight;
        _mono = _width == 163 || _width == 166 || _width == 176;
        _amoled = _width >= 320;
        if (_mono) {
            _aqua = Graphics.COLOR_WHITE;
        }
        _airport = WatchUi.loadResource(Rez.Drawables.Airport) as BitmapType;
        _heart = WatchUi.loadResource(Rez.Drawables.Heart) as BitmapType;
        _shoe = WatchUi.loadResource(Rez.Drawables.Shoe) as BitmapType;
        _mask = WatchUi.loadResource(Rez.Drawables.RestMask) as BitmapType;
        _clock = WatchUi.loadResource(Rez.Fonts.Clock) as FontType;
        _label = WatchUi.loadResource(Rez.Fonts.Date) as FontType;
        _metric = WatchUi.loadResource(Rez.Fonts.Metric) as FontType;
        _small = WatchUi.loadResource(Rez.Fonts.Unit) as FontType;
        _sleepClock = WatchUi.loadResource(Rez.Fonts.SleepClock) as FontType;
        _sleepDate = WatchUi.loadResource(Rez.Fonts.SleepDate) as FontType;
        _unit = WatchUi.loadResource(Rez.Strings.Unit) as String;
        _separator = WatchUi.loadResource(Rez.Strings.Decimal) as String;
    }

    // Independent axes for rectangular and cropped displays.
    private function x(n as Number) as Number { return (n * _width + 208) / 416; }
    private function y(n as Number) as Number { return (n * _height + 208) / 416; }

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
            _date = new CalendarLabel(today.day_of_week as Number, today.day, month).label();
            _dateKey = key;
            _lastMinute = -1;
        }
        var is24 = System.getDeviceSettings().is24Hour;
        var hour = hourLabel(today.hour, is24);
        var minute = today.min.format("%02d");
        var period = is24 ? "" : (today.hour < 12 ? "AM" : "PM");
        var tick = now.value() / 60;
        dc.setColor(WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        if (_sleeping) {
            drawSleep(dc, hour + ":" + minute, period, tick);
            return;
        }
        if (_lastMinute != tick) {
            var meters = weeklyMeters(now, today);
            _distance = distanceLabel(meters, _separator);
            _segments = progress(meters, weeklyGoal());
            _lastMinute = tick;
        }
        drawActive(dc, hour, minute, period);
    }

    private function drawActive(dc as Dc, hour as String, minute as String, period as String) as Void {
        dc.drawBitmap(0, 0, _airport);
        dc.setColor(WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x(117), y(_mono ? 184 : 170), _clock, hour, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x(208), y(284), _label, _date, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(_aqua, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x(299), y(_mono ? 184 : 170), _clock, minute, Graphics.TEXT_JUSTIFY_CENTER);
        dc.fillRectangle(x(75), y(299), x(42), y(2));
        if (period.length() > 0) {
            dc.drawText(x(322), y(289), _metric, period, Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            dc.fillRectangle(x(299), y(299), x(42), y(2));
        }
        dc.setColor(_mono ? WHITE : 0xff8000, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x(208), y(198), x(10));
        dc.fillCircle(x(208), y(247), x(10));

        dc.drawBitmap(x(71), y(320), _heart);
        dc.drawBitmap(x(158), y(317), _shoe);
        dc.setColor(WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x(123), y(319), _metric, pulseLabel(currentPulse()), Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x(225), y(319), _metric, _distance, Graphics.TEXT_JUSTIFY_CENTER);
        var charge = System.getSystemStats().battery.toNumber();
        dc.drawText(x(325), y(319), _metric, charge.toString() + "%", Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(charge <= 15 && !_mono ? 0xff6258 : _aqua, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(x(265), y(322), x(25), y(16));
        dc.fillRectangle(x(290), y(327), x(3), y(6));
        dc.fillRectangle(x(268), y(325), x(19) * charge / 100, y(10));
        dc.setColor(_aqua, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x(208), y(348), _small, _unit, Graphics.TEXT_JUSTIFY_CENTER);
        drawProgress(dc);
    }

    private function drawProgress(dc as Dc) as Void {
        var arc = _width == _height && !_mono;
        dc.setPenWidth(x(8));
        for (var i = 0; i < 18; i++) {
            if (_mono && i >= _segments) {
                dc.fillRectangle(x(121 + 10 * i), y(381), 1, 1);
                continue;
            }
            dc.setColor(i < _segments ? _aqua : 0x005555, Graphics.COLOR_TRANSPARENT);
            if (arc) {
                dc.drawArc(x(208), y(208), x(194), Graphics.ARC_COUNTER_CLOCKWISE,
                           234 + 4 * i, 237 + 4 * i);
            } else {
                dc.fillRectangle(x(118 + 10 * i), y(378), x(8), y(8));
            }
        }
        dc.setPenWidth(1);
    }

    private function drawSleep(dc as Dc, time as String, period as String, tick as Number) as Void {
        var dx = _amoled ? tick % 2 : 0;
        var dy = _amoled ? (tick / 2) % 2 : 0;
        var center = _width / 2 + (_amoled ? dx * 8 - 4 : 0);
        var shift = _amoled ? dy * 8 - 4 : (_mono ? y(48) : 0);
        dc.setColor(_amoled ? 0x949c9c : WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(center, y(125) + shift, _sleepClock, time, Graphics.TEXT_JUSTIFY_CENTER);
        if (period.length() > 0) {
            dc.drawText(center + x(149), y(194) + shift, _metric, period, Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.setColor(_amoled ? 0x579b89 : _aqua, Graphics.COLOR_TRANSPARENT);
        dc.drawText(center, y(234) + shift, _sleepDate, _date, Graphics.TEXT_JUSTIFY_CENTER);
        if (_amoled) {
            // Force each physical pixel off once every four minutes, even when digits change.
            dc.drawBitmap(_width / 2 - x(180) + dx, _height / 2 - y(92) + dy, _mask);
        }
    }
}
