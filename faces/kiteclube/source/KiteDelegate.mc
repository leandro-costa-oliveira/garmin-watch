import Toybox.Lang;
import Toybox.WatchUi;

class KiteDelegate extends WatchUi.WatchFaceDelegate {
    private var _face as KiteView;

    function initialize(face as KiteView) {
        WatchFaceDelegate.initialize();
        _face = face;
    }

    function onPress(event as ClickEvent) as Boolean {
        var point = event.getCoordinates();
        return _face.press(point[0], point[1]);
    }
}
