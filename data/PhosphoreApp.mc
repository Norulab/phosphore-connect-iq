import Toybox.Application;
import Toybox.WatchUi;

class PhosphoreApp extends Application.AppBase {
    var face;
    function initialize() { AppBase.initialize(); }
    function getInitialView() {
        face = new PhosphoreFace();
        return [face];
    }
    function onSettingsChanged() {
        if (face != null) { face.readSettings(); }
        WatchUi.requestUpdate();
    }
}
