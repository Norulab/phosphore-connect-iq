import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class PhosphoreFace extends PhosphoreData {
    var ambientInk = new AmbientInk();
    var waveX as Lang.Array<Lang.Number> = [];
    var waveY as Lang.Array<Lang.Number> = [];
    var cachedMinute = -1;
    var cachedWidth = -1;
    var cachedHeight = -1;

    function initialize() {
        PhosphoreData.initialize();
        readSettings();
    }

    // Seven bevelled bars. Coordinates are normalized to a 10 by 18 digit.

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
        var level=Math.round(System.getSystemStats().battery).toNumber(), percent=level.toString()+"%";
        if (!showDate) { left=(w-31-dc.getTextWidthInPixels(percent,smallFont))/2; }
        color(dc,MUTED); dc.setPenWidth(2);
        dc.drawRectangle(left,y-5,20,11); dc.drawLine(left+22,y-2,left+22,y+3);
        color(dc,activeColor);dc.fillRectangle(left+3,y-2,14*level/100,5);
        color(dc,MUTED);dc.drawText(left+31,y,smallFont,percent,LEFT);
        if(showDate) {
            var date=Gregorian.info(Time.now(),Time.FORMAT_SHORT);
            var value=date.day.format("%02d");
            var icon=right-dc.getTextWidthInPixels(value,smallFont)-24;
            dc.drawRectangle(icon,y-7,17,15);dc.drawLine(icon,y-2,icon+16,y-2);
            dc.drawLine(icon+4,y-10,icon+4,y-5);dc.drawLine(icon+12,y-10,icon+12,y-5);
            dc.drawText(right,y,smallFont,value,RIGHT);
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
        var use24=System.getDeviceSettings().is24Hour;
        if (!use24) { hour=hour%12; if(hour==0){hour=12;} }
        var dim=asleep;
        if (System has :getDisplayMode) {
            var mode=System.getDisplayMode();
            if (mode==System.DISPLAY_MODE_OFF) { dc.setColor(0,0); dc.clear(); return; }
            dim=mode==System.DISPLAY_MODE_LOW_POWER;
        }
        dc.setColor(PAPER,dim ? Graphics.COLOR_BLACK : INK);dc.clear();dc.setAntiAlias(true);
        if (dim) {
            ambientScope(dc,w,h,now,round);
            clockDigits(dc,hour,now.min,w/2,h*(round ? 0.655 : 0.686),w/(round ? 91.0 : 83.0),false,use24);
            ambientInk.finish(dc,now.min);
            return;
        }
        if (smallFont == null) {
            smallFont = Graphics.getVectorFont({:face=>["RobotoCondensedBold","RobotoRegular"],:size=>w*24/454});
            if (smallFont == null) { smallFont=Graphics.FONT_XTINY; }
        }
        var markY=h*(round ? 0.17 : 0.111);
        color(dc,activeColor); dc.drawText(w/2,markY,smallFont,"P H O S P H O R E",CENTER);
        drawScope(dc,w,h,now,round);
        clockDigits(dc,hour,now.min,w/2,h*(round ? 0.647 : 0.686),w/(round ? 71.0 : 66.0),true,use24);
        footer(dc,w,h,round);
    }
}
