# Phosphore for Garmin Connect IQ

Phosphore draws a Lissajous curve whose phase changes with the local time. Below it, a seven-segment clock sits above the battery level and optional date. Users can choose sage, amber or blue in the settings.

This repository contains Norulab’s Monkey C watch face and settings from Phosphore 1.1.0 for the Venu X1 and Venu 4 (45 mm). The [main source](source/Phosphore.mc) contains the clock, curve, preferences and low-power view. This standalone build uses its own app ID, a simple launcher icon and a short [ambient display helper](source/AmbientInk.mc) that draws a rotating black pixel pattern. Text uses the fonts supplied by the device.

## Install on your watch

Install the free production edition from Connect IQ, or get the signed USB programs from Norulab. The USB guide covers 149 device profiles and 265 Garmin part numbers for version 1.2.0. [Connect IQ store](https://apps.garmin.com/apps/c723a861-e163-45ce-8c21-cf5db0dd4d82) · [USB download and guide](https://norulab.com/garmin-watch-faces/phosphore/#usb)

For USB installation, open `MODELES.txt` inside the ZIP and extract the single `PHOSPHOR.prg` listed for your watch. For the D2 Delta PX or vívoactive 3, match the part number in the watch’s `GARMIN/GarminDevice.xml` to the index. Copy that PRG into `GARMIN/Apps` on the watch, or select the extracted PRG in wfbInstaller. The build instructions below apply to the standalone 1.1.0 source for Venu X1 and Venu 4 (45 mm).

## Build and run

Install Garmin’s Connect IQ SDK and the device profiles for Venu X1 or Venu 4 (45 mm) with the SDK Manager. The project was built with SDK 9.3.0. Use your own developer key. With the SDK tools on your PATH, run the following from the repository root.

```sh
monkeyc -f monkey.jungle -d venux1 -y /path/to/your/developer_key.der -o phosphore-venux1.prg
connectiq
monkeydo phosphore-venux1.prg venux1
```

For the round model, change the target to `venu445mm`. In the simulator, change the time and toggle low-power mode to see the curve, digits and battery display respond. [Garmin SDK setup](https://developer.garmin.com/connect-iq/sdk/)

The code and resources in this repository are available under the [MIT License](LICENSE). [Official Connect IQ listing](https://apps.garmin.com/apps/c723a861-e163-45ce-8c21-cf5db0dd4d82) · [Norulab’s Phosphore page](https://norulab.com/garmin-watch-faces/phosphore/)
