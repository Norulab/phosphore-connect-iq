import Toybox.Graphics;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

class PhosphoreFace extends PhosphoreData {
    function initialize() {
        PhosphoreData.initialize();
        readSettings();
    }

    function trace(dc, cx, cy, rx, ry, clock, dim) {
        var phase=clock.min*Math.PI/30.0+clock.hour*Math.PI/36.0;
        var ratio=3+clock.hour%3, oldX=cx+rx*Math.sin(phase), oldY=cy;
        var pointX=oldX, pointY=oldY, mark=clock.min*64/60;
        var signal=DisplayPanel.MONO ? Graphics.COLOR_WHITE : activeColor;
        if (!dim && !DisplayPanel.MONO) {
            color(dc,trailColor);
            dc.drawLine(cx-rx,cy,cx+rx,cy);
            dc.drawLine(cx,cy-ry,cx,cy+ry);
        }
        dc.setPenWidth(1);
        color(dc,signal);
        for (var k=1; k<=64; k++) {
            var t=k*Math.PI/32.0;
            var x=cx+rx*Math.sin(2*t+phase), y=cy-ry*Math.sin(ratio*t);
            dc.drawLine(oldX,oldY,x,y);
            if (k==mark) { pointX=x; pointY=y; }
            oldX=x; oldY=y;
        }
        dc.fillCircle(pointX,pointY,2);
    }

    function onUpdate(dc) {
        var w=dc.getWidth(), h=dc.getHeight(), cx=w/2;
        var mode=DialCompat.mode(asleep), clock=System.getClockTime();
        dc.setColor(PAPER,DisplayPanel.MONO || mode!=0 ? Graphics.COLOR_BLACK : INK); dc.clear();
        if (mode==2) { return; }
        var use24=System.getDeviceSettings().is24Hour, hour=clock.hour;
        if (!use24) { hour=hour%12; if (hour==0) { hour=12; } }
        if (DisplayPanel.MONO) {
            trace(dc,w*38/100,h*24/100,w*22/100,h*13/100,clock,mode==1);
        } else {
            if (mode==0) { DialCompat.text(dc,cx,h*12/100,w*57/100,h*13/100,"PHOSPHORE",activeColor); }
            trace(dc,cx,h*33/100,w*30/100,h*12/100,clock,mode==1);
        }
        var scale=w/(mode==1 ? 76.0 : 65.0);
        // Keep all four digits inside short landscape screens as well.
        var maxScale=h/64.0;
        if (scale>maxScale) { scale=maxScale; }
        clockDigits(dc,hour,clock.min,cx,h*61/100,scale,mode==0,use24);
        if (mode==1) { DialCompat.finishAmbient(dc,clock.min); return; }
        var battery=(System.getSystemStats().battery+0.5).toNumber().toString()+"%";
        var white=DisplayPanel.MONO ? Graphics.COLOR_WHITE : MUTED;
        if (showDate) {
            var local=Gregorian.info(Time.now(),Time.FORMAT_SHORT);
            DialCompat.text(dc,w*38/100,h*85/100,w*26/100,h*14/100,battery,white);
            DialCompat.text(dc,w*66/100,h*85/100,w*20/100,h*14/100,local.day.format("%02d"),white);
        } else {
            DialCompat.text(dc,cx,h*85/100,w*54/100,h*14/100,battery,white);
        }
    }
}
