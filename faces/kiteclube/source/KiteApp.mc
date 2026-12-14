import Toybox.Application;
import Toybox.WatchUi;

class KiteApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var face = new KiteView();
        return [face, new KiteDelegate(face)];
    }
}
