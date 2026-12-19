# Phosphore for Garmin Connect IQ

Phosphore draws a Lissajous curve whose phase changes with the local time. Below it, a seven-segment clock sits above the battery level and optional date. Users can choose sage, amber or blue in the settings.

<a href="https://norulab.com/garmin-watch-faces/phosphore/"><img src="https://norulab.com/garmin-watch-faces/assets/phosphore.webp" width="700" alt="Phosphore 1.3.0 in the Garmin simulator"></a>

The preview shows the production edition, version 1.3.0. This repository contains the standalone MIT edition, version 1.2.0.

Version 1.2.0 includes two renderers. The [vector renderer](source/Phosphore.mc) draws a detailed curve on 40 AMOLED profiles. The [compact renderer](compat/PhosphoreFace.mc) uses native fonts on 109 profiles, including monochrome Instinct and rectangular vívoactive HR models. Both use the same [seven-segment digits and preferences](data/PhosphoreData.mc). On an Instinct the curve sits to the left of the secondary display. Memory-in-pixel watches keep their full clock in low power, while emissive screens switch to a sparse dial.

This standalone edition has its own app ID, launcher icon and ambient drawing helper. The manifest lists the same 149 SDK profiles as the production edition. The four Phosphore-specific Monkey C files in `source/Phosphore.mc`, `compat/` and `data/` match the production sources for 1.2.0. [Manifest and profile IDs](manifest.xml) · [Device configuration](monkey.jungle)

## Install on your watch

Install the free production edition from Connect IQ, or get the signed USB programs from Norulab. The USB guide covers 149 device profiles and 265 Garmin part numbers for version 1.3.0. [Connect IQ store](https://apps.garmin.com/apps/c723a861-e163-45ce-8c21-cf5db0dd4d82) · [USB download and guide](https://norulab.com/garmin-watch-faces/phosphore/#usb)

For USB installation, open `MODELES.txt` inside the ZIP and extract the single `PHOSPHOR.prg` listed for your watch. For the D2 Delta PX or vívoactive 3, match the part number in the watch’s `GARMIN/GarminDevice.xml` to the index. Copy that PRG into `GARMIN/Apps` on the watch, or select the extracted PRG in wfbInstaller. The installer expects a single PRG file. Keep the ZIP on your computer. We tested the installer’s file handling with 1.2.0 and compared all 151 programs in the 1.3.0 ZIP with the signed production package. Physical transfer remains untested.

## Build and run

Install Connect IQ SDK 9.3.0 and your target device profile with Garmin’s SDK Manager. Use your own 4096-bit RSA developer key in PKCS#8 DER format. With the SDK tools on your PATH, run the following from the repository root.

```sh
monkeyc -f monkey.jungle -d venux1 -y /path/to/your/developer_key.der -o phosphore-venux1.prg
connectiq
monkeydo phosphore-venux1.prg venux1
```

Replace `venux1` in both commands to build for another profile, for example `venu445mm`, `instinct2s` or `vivoactive_hr`. In the simulator, try the palette setting, toggle the date and switch between active and low-power modes. To export the full project, install all profiles listed in the manifest and run `monkeyc -f monkey.jungle -e -r -w -y /path/to/your/developer_key.der -o phosphore.iq`. [Garmin SDK setup](https://developer.garmin.com/connect-iq/sdk/)

The 1.2.0 standalone export built successfully for all 265 Garmin part numbers and yielded a program and settings for each of the 149 profiles. The SDK reports a deprecation warning for the legacy settings API used on early devices. This release was verified by compilation and package inspection.

The code and resources in this repository are available under the [MIT License](LICENSE). [Official Connect IQ listing](https://apps.garmin.com/apps/c723a861-e163-45ce-8c21-cf5db0dd4d82) · [Norulab’s Phosphore page](https://norulab.com/garmin-watch-faces/phosphore/)

<a href="https://norulab.com/"><img src="https://norulab.com/assets/portfolio/norulab-studio.png" alt="Norulab" width="56" height="56"></a>

[Browse the Norulab Garmin collection](https://norulab.com/garmin-watch-faces/)
