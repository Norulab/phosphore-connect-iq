# Phosphore for Garmin Connect IQ

[![As seen on Open Source Alternatives](https://www.opensourcealternatives.to/badge-osa.svg)](https://www.opensourcealternatives.to)

Phosphore draws a Lissajous curve whose phase changes with the local time. Below it, a seven-segment clock sits above the battery level and optional date. Users can choose sage, amber or blue in the settings.

<a href="https://norulab.com/garmin-watch-faces/phosphore/"><img src="https://norulab.com/garmin-watch-faces/assets/phosphore.webp" width="700" alt="Phosphore on Venu X1 and Venu 4 in the Garmin simulator"></a>

The preview follows the current production edition. This repository contains the standalone MIT edition, version 1.2.0.

Version 1.2.0 includes two renderers. The [vector renderer](source/Phosphore.mc) draws a detailed curve on 40 AMOLED profiles. The [compact renderer](compat/PhosphoreFace.mc) uses native fonts on 109 profiles, including monochrome Instinct and rectangular vívoactive HR models. Both use the same [seven-segment digits and preferences](data/PhosphoreData.mc). On an Instinct the curve sits to the left of the secondary display. Memory-in-pixel watches keep their full clock in low power, while emissive screens switch to a sparse dial.

This standalone edition has its own app ID, launcher icon and ambient drawing helper. The manifest lists the same 149 SDK profiles as the production edition. The four Phosphore-specific Monkey C files in `source/Phosphore.mc`, `compat/` and `data/` match the production sources for 1.2.0. [Manifest and profile IDs](manifest.xml) · [Device configuration](monkey.jungle)

### Compare two displays

To see how one project targets different screens, look up `venu445mm.sourcePath` and `instinct2s.sourcePath` in [monkey.jungle](monkey.jungle). Follow the first to [onUpdate on Venu 4](source/Phosphore.mc#L96) and the second to [onUpdate on Instinct 2S](compat/PhosphoreFace.mc#L35). Both renderers read the same [digit data](data/PhosphoreData.mc). Compare how much space each one leaves for the curve.

## Install on your watch

**USB · Phosphore / Papier** · [Español](https://github.com/Norulab/.github/blob/main/profile/instalacion-usb-es.md) · [Français](https://github.com/Norulab/.github/blob/main/profile/instalacion-usb-fr.md) · [Català](https://github.com/Norulab/.github/blob/main/profile/instalacion-usb-ca.md)

**USB · Phosphore / Papier** · [Español](https://github.com/Norulab/.github/blob/main/profile/instalacion-usb-es.md) · [Français](https://github.com/Norulab/.github/blob/main/profile/instalacion-usb-fr.md) · [Català](https://github.com/Norulab/.github/blob/main/profile/instalacion-usb-ca.md)

**fēnix 6 series** · 20 part numbers, five Garmin profiles · [English](https://github.com/Norulab/.github/blob/main/profile/fenix6.md) · [Français](https://github.com/Norulab/.github/blob/main/profile/fenix6.fr.md) · [Español](https://github.com/Norulab/.github/blob/main/profile/fenix6.es.md)

Install the free production edition from Connect IQ, or get the signed USB programs from Norulab. The USB guide for version 1.5.0 covers 265 Garmin part numbers and 151 distinct programs. [Connect IQ store](https://apps.garmin.com/apps/c723a861-e163-45ce-8c21-cf5db0dd4d82)

For USB installation, check the part number in `GARMIN/GarminDevice.xml` on your watch. Choose the matching reference in the [USB download and model selector](https://norulab.com/garmin-watch-faces/phosphore/#usb) or look it up in `MODELES.txt` inside the ZIP. Some watches, including the D2 Delta PX and vívoactive 3, have more than one program. Extract only the `PHOSPHOR.prg` at the path shown for your reference.

For epix (Gen 2) or quatix 7 Sapphire, check the part number first. Both 006-B3943-00 and 006-B3944-00 use `epix2/PHOSPHOR.prg`. For an epix Pro, use the separate entry for your case size in `MODELES.txt`. [Browse free epix (Gen 2) faces](https://norulab.com/en/watch-faces/garmin-collection/?model=epix2&free=1#finder).

For a Forerunner 165 (006-B4432-00), use `fr165/PHOSPHOR.prg`. For a Forerunner 165 Music (006-B4433-00), use `fr165m/PHOSPHOR.prg`. Browse free watch faces for the [165](https://norulab.com/en/watch-faces/garmin-collection/?model=fr165&free=1#finder) or [165 Music](https://norulab.com/en/watch-faces/garmin-collection/?model=fr165m&free=1#finder).

For a Forerunner 55, the three references listed in the ZIP use `fr55/PHOSPHOR.prg`. For a Forerunner 265, use `fr265/PHOSPHOR.prg`. The smaller 265S has its own file, `fr265s/PHOSPHOR.prg`. Check the part number before copying. Browse [free faces for the 55](https://norulab.com/en/watch-faces/garmin-collection/?model=fr55&free=1#finder) or [all compatible faces for the 265](https://norulab.com/en/watch-faces/garmin-collection/?model=fr265#finder).

Copy that file to `GARMIN/Apps` or select the extracted file in wfbInstaller. Keep the ZIP on your computer. When opening the entire archive, the installer can overwrite temporary files that share the same name.

For version 1.5.0, we checked the model selector in four languages and compared all 151 programs with the signed production package. [English](https://norulab.com/garmin-watch-faces/phosphore/#usb) · [Français](https://norulab.com/garmin-watch-faces/fr/phosphore/#usb) · [Español](https://norulab.com/garmin-watch-faces/es/phosphore/#usb) · [Català](https://norulab.com/ca/esferes/colleccio-garmin/phosphore/#usb)

For version 1.3.1 we tested all 265 references with wfbInstaller on a temporary filesystem. Each copy matched the signed production package, covering 151 distinct programs. Physical USB and MTP transfers remain untested.

## Build and run

For more Monkey C examples, browse [Awesome Garmin](https://github.com/bombsimon/awesome-garmin), which also lists [Phosphore](https://github.com/bombsimon/awesome-garmin/pull/120).

Install Connect IQ SDK 9.3.0 and your target device profile with Garmin’s SDK Manager. Use your own 4096-bit RSA developer key in PKCS#8 DER format. With the SDK tools on your PATH, run the following from the repository root.

```sh
monkeyc -f monkey.jungle -d venux1 -y /path/to/your/developer_key.der -o phosphore-venux1.prg
connectiq
monkeydo phosphore-venux1.prg venux1
```

Replace `venux1` in both commands to build for another profile, for example `venu445mm`, `instinct2s` or `vivoactive_hr`. In the simulator, try the palette setting, toggle the date and switch between active and low-power modes. To export the full project, install all profiles listed in the manifest and run `monkeyc -f monkey.jungle -e -r -w -y /path/to/your/developer_key.der -o phosphore.iq`. [Garmin SDK setup](https://developer.garmin.com/connect-iq/sdk/)

The 1.2.0 standalone export built successfully for all 265 Garmin part numbers and yielded a program and settings for each of the 149 profiles. The SDK reports a deprecation warning for the legacy settings API used on early devices. This release was verified by compilation and package inspection.

The code and resources in this repository are available under the [MIT License](LICENSE). [Official Connect IQ listing](https://apps.garmin.com/apps/c723a861-e163-45ce-8c21-cf5db0dd4d82) · [Norulab’s Phosphore page](https://norulab.com/garmin-watch-faces/phosphore/)

## Compare digital displays on Garmin

Check your watch before buying. Cathode, Sillage and Fréquence share the same 107 Garmin device references. Phosphore supports those and 158 more. For example, on a Forerunner 55, choose Phosphore. The three paid designs support the Forerunner 265 and 265S.

For the three fēnix 6 profiles below, check `Model/PartNumber` in `GARMIN/GarminDevice.xml`. Phosphore supports all references in these profiles. The three paid faces support only the references shown.

| Garmin profile | Supported by all three paid faces | Phosphore USB file |
| --- | --- | --- |
| fēnix 6 | `006-B3289-00` | `fenix6/PHOSPHOR.prg` |
| fēnix 6 Pro | `006-B3290-00`, `006-B3515-00`, `006-B3767-00`, `006-B3771-00` | `fenix6pro/PHOSPHOR.prg` |
| fēnix 6X Pro | `006-B3291-00`, `006-B3516-00` | `fenix6xpro/PHOSPHOR.prg` |

For the five fēnix 6 profiles below, check `Model/PartNumber` in `GARMIN/GarminDevice.xml`. Phosphore supports all references in these profiles. The three paid faces support only the references shown.

| Garmin profile | Supported by all three paid faces | Phosphore USB file |
| --- | --- | --- |
| fēnix 6 | `006-B3289-00` | `fenix6/PHOSPHOR.prg` |
| fēnix 6S | None | `fenix6s/PHOSPHOR.prg` |
| fēnix 6S Pro | `006-B3288-00`, `006-B3513-00`, `006-B3765-00`, `006-B3769-00` | `fenix6spro/PHOSPHOR.prg` |
| fēnix 6 Pro | `006-B3290-00`, `006-B3515-00`, `006-B3767-00`, `006-B3771-00` | `fenix6pro/PHOSPHOR.prg` |
| fēnix 6X Pro | `006-B3291-00`, `006-B3516-00` | `fenix6xpro/PHOSPHOR.prg` |

Phosphore is free. These three paid Norulab designs are separate from the MIT project. All three support Venu 4 (41 and 45 mm) and Venu X1. [Find designs for your Garmin model](https://norulab.com/en/watch-faces/garmin-collection/#finder) or select a preview to check local prices in Connect IQ.

### [Cathode](https://norulab.com/garmin-watch-faces/cathode/)

Price in France and Spain · €2.49 · [Français](https://norulab.com/garmin-watch-faces/fr/cathode/) · [Español](https://norulab.com/garmin-watch-faces/es/cathode/) · [Català](https://norulab.com/ca/esferes/colleccio-garmin/cathode/)

The seconds scale and battery gauge can be hidden independently. In the simulator, each pair shows the active display on the left and always-on mode on the right.

For a simpler display, turn **Seconds scale** off in Cathode’s settings. It is on by default. **Battery level** is off by default and appears only when the screen is active, even if enabled. In each simulator pair, the active display is on the left and always-on mode on the right.

**FR** · Désactivez **Échelle des secondes** pour alléger le cadran. **Niveau de batterie** est désactivé par défaut et s’affiche uniquement en mode actif.

**ES** · Desactiva **Escala de segundos** para simplificar la esfera. **Nivel de batería** está desactivado por defecto y solo se muestra con la pantalla activa.

<a href="https://norulab.com/garmin-watch-faces/cathode/"><img src="https://norulab.com/garmin-watch-faces/assets/cathode.webp" width="660" alt="Cathode on Venu 4 (45 mm) and Venu X1. The mint digits lose their glow in always-on mode."></a>

### [Sillage](https://norulab.com/garmin-watch-faces/sillage/)

Price in France and Spain · €2.99 · [Français](https://norulab.com/garmin-watch-faces/fr/sillage/) · [Español](https://norulab.com/garmin-watch-faces/es/sillage/) · [Català](https://norulab.com/ca/esferes/colleccio-garmin/sillage/)

Sillage has three adjustable data fields. Under **Progress indicator**, choose **Daily step goal**, **Distance goal**, **Battery level** or **Hide**. Compare the solid digits above with the outlines below in always-on mode.

**FR** · Dans **Indicateur de progression**, choisissez **Objectif de pas**, **Objectif de distance**, **Niveau de batterie** ou **Masquer**.

**ES** · En **Indicador de progreso**, elige **Objetivo de pasos**, **Objetivo de distancia**, **Nivel de batería** u **Ocultar**.

<a href="https://norulab.com/garmin-watch-faces/sillage/"><img src="https://norulab.com/garmin-watch-faces/assets/sillage.webp" width="660" alt="Sillage simulator views on Venu 4 (41 and 45 mm) and Venu X1, with active displays above the always-on versions."></a>

### [Fréquence](https://norulab.com/garmin-watch-faces/frequence/)

Price in France and Spain · €2.99 · [Français](https://norulab.com/garmin-watch-faces/fr/frequence/) · [Español](https://norulab.com/garmin-watch-faces/es/frequence/) · [Català](https://norulab.com/ca/esferes/colleccio-garmin/frequence/)

The graph uses available readings from the watch’s barometer over the last 24 hours. If the current reading is missing, the hPa value at the top can come from the weather station. That value stays out of the graph. The simulator shows Venu X1 on the left and Venu 4 (45 mm) on the right.

**FR** · Le graphique retrace les mesures disponibles du baromètre de la montre sur 24 h. Si la mesure actuelle manque, la valeur en hPa en haut peut provenir de la station météo. Elle reste hors du graphique.

**ES** · El gráfico recoge las mediciones disponibles del barómetro del reloj durante las últimas 24 horas. Si falta la lectura actual, el valor en hPa de la parte superior puede proceder de la estación meteorológica. Ese dato queda fuera del gráfico.

<a href="https://norulab.com/garmin-watch-faces/frequence/"><img src="https://norulab.com/garmin-watch-faces/assets/frequence.webp" width="660" alt="Fréquence on Venu X1 and Venu 4, with active displays above the always-on versions."></a>

<a href="https://norulab.com/en/watch-faces/"><img src="https://norulab.com/assets/portfolio/norulab-studio.png" alt="Norulab" width="56" height="56"></a>

[Browse the Norulab Garmin collection](https://norulab.com/garmin-watch-faces/)

[Request a custom watch face from Norulab](https://norulab.com/en/watch-faces/#watch-face-licensing).
