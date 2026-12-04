import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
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

class PhosphoreFace extends WatchUi.WatchFace {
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
    var ambientInk = new AmbientInk();
    var waveX as Lang.Array<Lang.Number> = [];
    var waveY as Lang.Array<Lang.Number> = [];
    var cachedMinute = -1;
    var cachedWidth = -1;
    var cachedHeight = -1;

    function initialize() {
        WatchFace.initialize();
        smallFont = Graphics.getVectorFont({:face=>["RobotoCondensedBold","RobotoRegular"],:size=>21});
        if (smallFont == null) { smallFont = Graphics.FONT_XTINY; }
        readSettings();
    }
    function readSettings() {
        var index = Application.Properties.getValue("palette");
        if (!(index instanceof Lang.Number) || index < 0 || index >= PALETTES.size()) { index = 0; }
        activeColor = PALETTES[index][0];
        trailColor = PALETTES[index][1];
        showDate = Application.Properties.getValue("showDate") != false;
    }
    function onEnterSleep() { asleep = true; }
    function onExitSleep() { asleep = false; }
    function color(dc, value) { dc.setColor(value, Graphics.COLOR_TRANSPARENT); }

    // Seven bevelled bars. Coordinates are normalized to a 10 by 18 digit.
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
    function clockDigits(dc,hour,minute,cx,cy,s,awake) {
        var x = cx-25.0*s, y = cy-9*s;
        digit(dc,x,y,s,hour/10,awake);
        digit(dc,x+12*s,y,s,hour%10,awake);
        color(dc,activeColor);
        dc.fillCircle(cx,cy-3.5*s,s); dc.fillCircle(cx,cy+3.5*s,s);
        digit(dc,x+28*s,y,s,minute/10,awake);
        digit(dc,x+40*s,y,s,minute%10,awake);
    }

    function drawScope(dc,w,h,clock,round) {
        var cx=w/2, cy=h*(round ? 0.360 : 0.362);
        var rx=w*(round ? 0.296 : 0.370), ry=h*(round ? 0.123 : 0.162);
        var key=clock.hour*60+clock.min;
        if (key!=cachedMinute || w!=cachedWidth || h!=cachedHeight) {
            waveX=[]; waveY=[];
            var phase=clock.min*Math.PI/30.0+clock.hour*Math.PI/36.0;
            var ratio=3+(clock.hour%3);
            for (var k=0;k<=108;k++) {
                var t=k*Math.PI/54.0;
                waveX.add(Math.round(cx+rx*Math.sin(2*t+phase)).toNumber());
                waveY.add(Math.round(cy-ry*Math.sin(ratio*t)).toNumber());
            }
            cachedMinute=key; cachedWidth=w; cachedHeight=h;
        }
        color(dc,GRID); dc.setPenWidth(1);
        for (var col=-3;col<=3;col++) {
            var gx=cx+rx*col/3; dc.drawLine(gx,cy-ry,gx,cy+ry);
        }
        for (var row=-2;row<=2;row++) {
            var gy=cy+ry*row/2; dc.drawLine(cx-rx,gy,cx+rx,gy);
        }
        for (var pass=0;pass<2;pass++) {
            color(dc,pass==0 ? trailColor : activeColor);
            dc.setPenWidth(pass==0 ? 5 : 2);
            for (var i=1;i<waveX.size();i++) {
                dc.drawLine(waveX[i-1],waveY[i-1],waveX[i],waveY[i]);
            }
        }
        var mark=(clock.min*108)/60;
        color(dc,activeColor); dc.fillCircle(waveX[mark],waveY[mark],5);
        color(dc,PAPER); dc.fillCircle(waveX[mark],waveY[mark],2);
    }
    function footer(dc,w,h,round) {
        var y=h*(round ? 0.824 : 0.855), left=w*(round ? 0.235 : 0.12), right=w-left;
        var level=Math.round(System.getSystemStats().battery).toNumber();
        color(dc,MUTED); dc.setPenWidth(2);
        dc.drawRectangle(left,y-5,20,11); dc.drawLine(left+22,y-2,left+22,y+3);
        color(dc,activeColor);dc.fillRectangle(left+3,y-2,14*level/100,5);
        color(dc,MUTED);dc.drawText(left+31,y,smallFont,level.toString()+"%",LEFT);
        if(showDate) {
            var date=Gregorian.info(Time.now(),Time.FORMAT_SHORT);
            var icon=right-49;
            dc.drawRectangle(icon,y-7,17,15);dc.drawLine(icon,y-2,icon+16,y-2);
            dc.drawLine(icon+4,y-10,icon+4,y-5);dc.drawLine(icon+12,y-10,icon+12,y-5);
            dc.drawText(right,y,smallFont,date.day.format("%02d"),RIGHT);
        }
    }
    // The reticle uses four short registration marks. The ungridded trace
    // keeps the phase, frequency ratio and travelling point of the active scope.
    function ambientScope(dc,w,h,now,round) {
        var cx=w/2, cy=h*(round ? 0.365 : 0.362);
        var rx=w*(round ? 0.215 : 0.325), ry=h*(round ? 0.091 : 0.117);
        color(dc,0x768B7E); dc.setPenWidth(2);
        dc.drawLine(cx,cy-ry-12,cx,cy-ry-6); dc.drawLine(cx,cy+ry+6,cx,cy+ry+12);
        dc.drawLine(cx-rx-12,cy,cx-rx-6,cy); dc.drawLine(cx+rx+6,cy,cx+rx+12,cy);
        var phase=now.min*Math.PI/30.0+now.hour*Math.PI/36.0, ratio=3+now.hour%3;
        var prevX=cx+rx*Math.sin(phase), prevY=cy, mark=now.min*72/60;
        var markX=prevX, markY=cy;
        color(dc,activeColor);
        for (var k=1; k<=72; k++) {
            var t=k*Math.PI/36.0;
            var x=cx+rx*Math.sin(2*t+phase), y=cy-ry*Math.sin(ratio*t);
            dc.drawLine(prevX,prevY,x,y);
            if (k==mark) { markX=x; markY=y; }
            prevX=x; prevY=y;
        }
        color(dc,0xD6E4D9); dc.fillCircle(markX,markY,4);
    }
    function onUpdate(dc) {
        var w=dc.getWidth(),h=dc.getHeight(),round=w==h;
        var now=System.getClockTime(), hour=now.hour;
        if (!System.getDeviceSettings().is24Hour) { hour=hour%12; if(hour==0){hour=12;} }
        var dim=asleep;
        if (System has :getDisplayMode) {
            var mode=System.getDisplayMode();
            if (mode==System.DISPLAY_MODE_OFF) { dc.setColor(0,0); dc.clear(); return; }
            dim=mode==System.DISPLAY_MODE_LOW_POWER;
        }
        dc.setColor(PAPER,dim ? Graphics.COLOR_BLACK : INK);dc.clear();dc.setAntiAlias(true);
        if (dim) {
            ambientScope(dc,w,h,now,round);
            clockDigits(dc,hour,now.min,w/2,h*(round ? 0.655 : 0.686),w/(round ? 91.0 : 83.0),false);
            ambientInk.finish(dc,now.min);
            return;
        }
        var markY=h*(round ? 0.17 : 0.111);
        color(dc,activeColor); dc.drawText(w/2,markY,smallFont,"P H O S P H O R E",CENTER);
        drawScope(dc,w,h,now,round);
        clockDigits(dc,hour,now.min,w/2,h*(round ? 0.647 : 0.686),w/(round ? 71.0 : 66.0),true);
        footer(dc,w,h,round);
    }
}
