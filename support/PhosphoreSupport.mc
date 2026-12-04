import Toybox.Application;
import Toybox.Graphics;
import Toybox.System;

// Services used by the Phosphore renderers across Connect IQ API generations.
module DialCompat {
    function setting(key) {
        if (Application has :Properties) {
            return Application.Properties.getValue(key);
        }
        return Application.getApp().getProperty(key);
    }

    // 0 draws the full clock, 1 draws the ambient clock, 2 blanks the panel.
    function mode(asleep) {
        if (System has :getDisplayMode) {
            var display = System.getDisplayMode();
            if (display == System.DISPLAY_MODE_OFF) { return 2; }
            asleep = display == System.DISPLAY_MODE_LOW_POWER;
        }
        return asleep && DisplayPanel.LUMINOUS ? 1 : 0;
    }

    function finishAmbient(dc, minute) {
        var height = dc.getHeight();
        var width = dc.getWidth();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        for (var column = minute % 3 - 2; column < width; column += 3) {
            dc.fillRectangle(column, 0, 2, height);
        }
    }

    const SIZES = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL,
                   Graphics.FONT_TINY, Graphics.FONT_XTINY];

    // Centre a short label even on devices without vertical text justification.
    function text(dc, x, y, width, height, label, ink) {
        var font = Graphics.FONT_XTINY;
        for (var size = 0; size < SIZES.size(); size++) {
            var candidate = SIZES[size];
            if (dc.getFontHeight(candidate) <= height &&
                dc.getTextWidthInPixels(label, candidate) <= width) {
                font = candidate;
                break;
            }
        }
        if (dc.getTextWidthInPixels(label, font) > width) {
            var length = label.length();
            while (length > 0 && dc.getTextWidthInPixels(label.substring(0, length) + "...", font) > width) {
                length--;
            }
            label = label.substring(0, length) + "...";
        }
        dc.setColor(ink, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y - dc.getFontHeight(font) / 2, font, label, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
