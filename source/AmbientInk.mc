import Toybox.Graphics;

// Move a one-pixel black diagonal every minute to rotate the lit OLED pixels.
class AmbientInk {
    function finish(dc, minute) {
        var height = dc.getHeight();
        var phase = minute % 3;
        var left = -3 * ((height + 2) / 3) - phase;
        dc.setAntiAlias(false);
        dc.setPenWidth(1);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        for (var x = left; x < dc.getWidth(); x += 3) {
            dc.drawLine(x, 0, x + height, height);
        }
    }
}
