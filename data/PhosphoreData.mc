import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class PhosphoreData extends WatchUi.WatchFace {
    const INK = 0x0C1616;
    const GRID = 0x213532;
    const MUTED = 0xA6B8AE;
    const PAPER = 0xE2EEDD;
    const PALETTES = [[0xB4F789,0x34604A],[0xFFBD64,0x74532E],[0x77E0E2,0x2F6568]];
    const MASKS = [63,6,91,79,102,109,125,7,127,111];
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
    const RIGHT = Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER;
    var activeColor, trailColor, showDate, smallFont;
    var asleep = false;
    function initialize() { WatchFace.initialize(); }
    function readSettings() {
        var index = DialCompat.setting("palette");
        if (!(index instanceof Lang.Number) || index < 0 || index >= PALETTES.size()) { index = 0; }
        activeColor = PALETTES[index][0];
        trailColor = PALETTES[index][1];
        showDate = DialCompat.setting("showDate") != false;
    }
    function onEnterSleep() { asleep = true; }
    function onExitSleep() { asleep = false; }
    function color(dc, value) { dc.setColor(value, Graphics.COLOR_TRANSPARENT); }
    function bar(dc,x,y,s,len,vertical) {
        var b = 0.81 * s, tip = 1.34 * s, end = len * s;
        if (vertical) {
            dc.fillPolygon([[x,y],[x+b,y+tip],[x+b,y+end-tip],[x,y+end],[x-b,y+end-tip],[x-b,y+tip]]);
        } else {
            dc.fillPolygon([[x,y],[x+tip,y-b],[x+end-tip,y-b],[x+end,y],[x+end-tip,y+b],[x+tip,y+b]]);
        }
    }
    function digit(dc,x,y,s,num,awake) {
        var mask = MASKS[num];
        for (var i=0; i<7; i++) {
            var lit = (mask & (1 << i)) != 0;
            if (!lit && !awake) { continue; }
            color(dc, lit ? (awake ? PAPER : 0xC6D9C9) : 0x172722);
            if (i==0 || i==3 || i==6) {
                bar(dc,x+0.9*s,y+(i==0 ? 0 : (i==3 ? 18 : 9))*s,s,8.2,false);
            } else {
                var right = i==1 || i==2, lower = i==2 || i==4;
                bar(dc,x+(right ? 9.7 : 0.3)*s,y+(lower ? 9.7 : 0.7)*s,s,7.6,true);
            }
        }
    }
    function clockDigits(dc,hour,minute,cx,cy,s,awake,use24) {
        var singleHour = !use24 && hour<10;
        if (singleHour) { cx -= 6*s; }
        var x = cx-25.0*s, y = cy-9*s;
        if (!singleHour) { digit(dc,x,y,s,hour/10,awake); }
        digit(dc,x+12*s,y,s,hour%10,awake);
        color(dc,activeColor);
        dc.fillCircle(cx,cy-3.5*s,s); dc.fillCircle(cx,cy+3.5*s,s);
        digit(dc,x+28*s,y,s,minute/10,awake);
        digit(dc,x+40*s,y,s,minute%10,awake);
    }
}
