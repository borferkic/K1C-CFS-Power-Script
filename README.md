<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/power-script-logo-dark.svg" />
    <img src="docs/images/power-script-logo-light.svg" alt="CFS Power Script" width="460" />
  </picture>
  <h1>CFS Power Script for the Creality K1C</h1>

  <a href="https://github.com/borferkic/K1C-CFS-Power-Script/releases/latest"><img src="https://img.shields.io/github/v/release/borferkic/K1C-CFS-Power-Script?style=flat-square&color=2ea44f" alt="Latest release" /></a>
  <a href="https://github.com/borferkic/K1C-CFS-Power-Script/commits/main"><img src="https://img.shields.io/github/last-commit/borferkic/K1C-CFS-Power-Script?style=flat-square&color=555" alt="Last commit" /></a>
  <img src="https://img.shields.io/badge/Printer-Creality%20K1C-0078D6?style=flat-square" alt="Printer: Creality K1C" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
</div>

## About

CFS Power Script prepares a **Creality K1C with the CFS** in one go: you answer one question and it
installs everything. You get:

- **Control from your phone or computer,** with the four spools of the CFS on the screen.
- **PowerScreen,** a new interface for the touch screen of the printer.
- **Better prints with the CFS:** it fixes the bed coordinates, the wipe of the nozzle, the purge and the temperatures of each filament change.
- **A way back.** Everything is saved first, and one option leaves the printer as it was.

It is a fork of the [Creality Helper Script](https://github.com/Guilouz/Creality-Helper-Script) by
Guilouz, adapted to the K1C and to the **CFS Upgrade Kit firmware** (tested on `2.3.5.34`).

> [!IMPORTANT]
> **This guide and this script are made for the Creality K1C** (220 × 220 mm bed). Do you have a **K1 Max**?
> Its bed is bigger: you have to adjust the bed values yourself before you print. Read [K1 Max](#k1-max) first and do not use *Install everything*.

**Go to:** [Quick guide](#quick-guide) · [Update](#update) · [Go back to Creality](#go-back-to-creality) · [Something went wrong?](#something-went-wrong) · [K1 Max](#k1-max) · [Every module in detail](#modules) · [Guía en español](#guía-rápida-en-español)

## Quick guide

Follow the steps in order. You do not need to know Linux: you copy, paste and press `Enter`.

### Before you start

- [ ] A Creality **K1C** with the **CFS Upgrade Kit firmware**.
- [ ] The printer is on, connected to the **Wi-Fi**, and not printing.
- [ ] The **date and time** of the printer are right.
- [ ] A computer on the same network.
- [ ] If you installed Moonraker, Fluidd or Mainsail with another script, remove them first with that script.

A factory reset before the first installation is recommended, because the script expects a clean printer.

### Step 1. Get the address and the password of the printer

On the screen of the printer:

1. Open **Settings → Network** and write down the **IP address**. It looks like `192.168.1.50`.
2. Open **Settings → Root account information**, accept the notice and write down the **user** (`root`) and the **password**.

### Step 2. Connect from your computer

Open **PowerShell** (Windows) or **Terminal** (Mac and Linux) and type this with the address of your printer:

```sh
ssh root@YOUR_K1C_IP
```

- The first time it asks if you trust the printer: type `yes`.
- Then it asks for the password. **You do not see anything while you type it. That is normal.** Press `Enter` at the end.

### Step 3. Download the script and open it

Copy these two lines, one at a time, and press `Enter` after each one:

```sh
git clone --depth 1 https://github.com/borferkic/K1C-CFS-Power-Script.git /usr/data/helper-script
```

```sh
sh /usr/data/helper-script/helper.sh
```

From now on you only need to type `helper` to open it.

### Step 4. Choose 1, *Install everything*

<p align="center">
  <img src="docs/screenshots/start-welcome.png" alt="First screen of the script, with Install everything highlighted" width="560" />
</p>

Type `1` and press `Enter`. That is all: it works alone for several minutes. Leave the printer on and the window open.

> [!NOTE]
> PowerScreen replaces the Creality screen, so **Creality Cloud, Creality Print over Wi-Fi and the Creality updates stop working**.
> If you need them, choose `2`, *Install, but keep the Creality screen*.

<p align="center">
  <img src="docs/screenshots/installing.png" alt="The five steps of the installation, with a check mark on the finished ones" width="560" />
</p>

When it ends, it shows the address of your printer and the text for the next step:

<p align="center">
  <img src="docs/screenshots/install-done.png" alt="Last screen of the installation, with the address of Fluidd and the start G-code" width="560" />
</p>

### Step 5. Change one text in your slicer

**Do not skip this step:** without it the bed can stay cold.

In **OrcaSlicer**:

1. Edit the printer and open **Machine G-code → Machine start G-code**.
2. Delete what is there, paste this and **save the profile**:

```
START_PRINT EXTRUDER_TEMP=[nozzle_temperature_initial_layer] BED_TEMP=[bed_temperature_initial_layer_single] PRINT_MIN={first_layer_print_min[0]},{first_layer_print_min[1]} PRINT_MAX={first_layer_print_max[0]},{first_layer_print_max[1]}
T[initial_no_support_extruder]
M204 S2000
M104 S[nozzle_temperature_initial_layer]
G1 Z3 F600
M83
G92 E0
G1 Z1 F600
```

3. **Slice your files again.** The ones you sliced before keep the old text.

Do you use PrusaSlicer or Cura? See [Slicer setup](#slicer-setup-other-slicers-and-details).

### Step 6. Open Fluidd

Fluidd is the page to control the printer. In the browser of your phone or computer, open the address that the script showed:

```text
http://YOUR_K1C_IP:4408
```

<p align="center">
  <img src="docs/screenshots/fluidd-dashboard.png" alt="Fluidd with the PowerUI theme: temperatures, movement and console" width="720" />
</p>

Scroll down to find the **CFS card**. Click a spool to say what filament it is and its color:

<p align="center">
  <img src="docs/screenshots/fluidd-cfs-refresh.png" alt="The CFS card in Fluidd with four slots, humidity and temperature" width="560" />
</p>

**You are done.** Print something small first, and stay close to the printer until the first layer is down.

## Update

Type `helper`. When there is a new version, the first option is **Update everything**: type `1`.

<table>
  <tr>
    <td align="center"><b>A new version is ready</b><br /><img src="docs/screenshots/update-available.png" alt="Start screen with Update everything highlighted" width="100%" /></td>
    <td align="center"><b>Done</b><br /><img src="docs/screenshots/update-done.png" alt="Last screen of the update" width="100%" /></td>
  </tr>
</table>

**Macros you have edited are never overwritten.** The new version is left next to yours, with `.new` at the end of its name.

## Go back to Creality

Type `helper` and choose **Remove everything**. The Creality screen, Creality Cloud and your original settings come back.
At the end, turn the printer off and on.

<p align="center">
  <img src="docs/screenshots/remove-everything.png" alt="Remove everything: what comes back and what is not deleted" width="560" />
</p>

Your print files, videos, print history and CFS filaments are **not** deleted.

## Something went wrong?

If a step fails, the script says what happened and what to do. Opening it again with `helper` continues where it stopped.

| What you see | What to do |
|---|---|
| `no matching host key type found` when you connect | Use `ssh -o HostKeyAlgorithms=+ssh-rsa root@YOUR_K1C_IP` |
| The download fails with an SSL error | Check the date and time of the printer. If they are right, use the command [below this table](#ssl-error-in-the-download) |
| *The printer can't connect to GitHub* | Check the Wi-Fi of the printer |
| *Klipper did not start* | Restart the printer, wait until it is ready, type `helper` and choose *Repair the installation* |
| The CFS card is not in Fluidd | Close every Fluidd tab and open it again, twice if needed |
| The bed stays cold | Do [step 5](#step-5-change-one-text-in-your-slicer) again and slice the file again |
| The CFS says it is disconnected | See [CFS Diagnostics](#cfs-diagnostics-beta) |

Do you need help? Open an [issue](https://github.com/borferkic/K1C-CFS-Power-Script/issues) and attach the file `/usr/data/power-script-install.log`.

#### SSL error in the download

This skips the certificate check, for this download only:

```sh
GIT_SSL_NO_VERIFY=true git clone --depth 1 https://github.com/borferkic/K1C-CFS-Power-Script.git /usr/data/helper-script
```

## K1 Max

**This script is made for the K1C and tested only on the K1C.** It also opens on a K1 Max, but the values it installs are for a
220 × 220 mm bed, and the K1 Max has a 300 × 300 mm one. With the values of the K1C the printer can wipe, purge or cut in the wrong place, and **the toolhead can hit something**.

If you want to try it on a K1 Max, at your own risk:

1. **Do not choose *Install everything*.** Choose *Let me choose* and install one module at a time.
2. **Do not install Bed Coordinates Fix or PowerScreen.** They are only for the K1C.
3. **Save your configuration first:** `[Backup & Restore] Menu → 1`.
4. If you install the **Power Macros**, change these values to the ones of your printer **before you move anything**. Your original files are in `/usr/data/helper-script-backup/power-config/`: copy the values from there.

| File | What to adjust | Value of the K1C |
|---|---|---|
| `printer.cfg` | `[stepper_y]` limits, `[prtouch_v2]` wipe and `[bed_mesh]` area | Keep yours: do not copy the ones of the K1C |
| `box.cfg` | Where the CFS cuts: `pre_cut_pos_x`, `pre_cut_pos_y`, `cut_pos_x`, `cut_pos_y` | `42`, `160`, `42`, `222.8` |
| `box.cfg` | Where it purges and wipes: `extrude_pos_*`, `clean_left_pos_*`, `clean_right_pos_*`, `safe_pos_y` | `148.5 / 224.5`, `153.5 / 222.5`, `178 / 222.5`, `215` |
| `gcode_macro.cfg` | `variable_max_x_position` and the fixed positions of the load, unload, wipe and park macros (`X148.5`, `Y225`, `X42`, `Y180`...) | `220` and the ones in the file |

5. Home the printer and run each movement with your hand on the power switch before the first print.

We do not have a K1 Max, so we cannot tell you the right numbers. If you adjust it, open an issue and share them.

## Features

- **PowerScreen touch interface.** Replaces the Creality touch screen with [PowerScreen](https://github.com/borferkic/K1C-CFS-POWER-SCREEN), a K1C interface aware of the CFS. *Install everything* installs the `stable` version; the advanced menu lets you choose the `nightly` build. Everything is backed up and can be restored, and updates come from Fluidd.
- **Bed Coordinates Fix.** The CFS firmware misaligns the bed coordinates and limits of the K1C: the nozzle misses the cleaning brush, the slicer cannot use Y beyond 215 mm on a 220 mm bed and the bed mesh leaves the edges unmeasured. This module corrects all three, with a backup of the original values.
- **Power Macros.** Installs the Power Script `gcode_macro.cfg`, `printer_params.cfg` and `box.cfg` (your originals are backed up) with the extra `STRESS_TEST` (motion stress test), `PID_HOTEND` (hotend PID calibration) and `RELOAD_CAMERA` (restart the camera service), `CAMERA_OFF` and `CAMERA_ON` (turn the camera off and on) macros.
- **Manual filament change with `M600`** (written `m600` in the slicer, see [M600 Support](#m600-support)). The CFS firmware has no `M600`; this module adds it, keeps the CFS `RESUME` untouched and opens the PowerScreen **MANUAL FILAMENT CHANGE** menu (unload, load, resume, stop).
- **Bed mesh and purge line switches.** Part of the Power Macros: choose in Fluidd whether each print measures the bed (off, adaptive or full) and where it purges (see [Bed mesh and purge line switches](#bed-mesh-and-purge-line-switches)).
- **Custom boot animation.** The nozzle prints a lightning bolt with four filaments, one at a time. Applied automatically the first time the script runs, with the original animation backed up.
- **CFS Diagnostics and USB auto-recovery (beta).** The random disconnection of the CFS is a critical fault of the printer with the CFS; this module records it and tries to recover from it. The CFS box sometimes shows as disconnected because the USB-serial adapter drops or its read channel stalls, and the Creality firmware does not recover. A small service **monitors the work of the CFS**: it logs every drop with its probable cause and, when the box stays disconnected, resets the USB adapter by software (never while printing). Its log can be switched off, downloaded and deleted from the **CFS DIAGNOSTICS** button of the Fluidd card.
- **CFS Search Pause.** Without the CFS, the Creality firmware keeps looking for it and writes every attempt in `klippy.log`. Klipper now waits while the USB adapter of the CFS is unplugged and searches again when you plug it in. It also uses the temperatures of your slicer in every filament change and keeps the CFS feeding after a short USB drop (see [CFS Search Pause](#cfs-search-pause)).
- **Camera on and off, to take the video traffic off the CFS.** The camera and the USB adapter of the CFS share one USB hub, and the drops of the adapter (`disabled by hub (EMI?)`) that disconnect the CFS box and leave the buffer blocked are being investigated together with the camera traffic: it is **not proven** to be the cause, but it is the easiest thing to switch off to find out. The Power Macros add `CAMERA_OFF` and `CAMERA_ON`, and PowerScreen has a **camera icon at the top right** of the title bar: tap it to turn the camera off or on, no SSH needed (see [Camera off and on](#camera-off-and-on-important-for-cfs-disconnections)).
- **CFS card for Fluidd.** A card in the Fluidd dashboard with the four slots of the CFS (a spool in the real color, the material, the remaining filament and the loaded slot) and the humidity and temperature of the box. Click a spool to change its material and color. It can be undocked and dragged anywhere. It talks to Moonraker only: it does not need the Creality web server.
- **CFS custom filaments.** Most spools have no RFID tag, so the CFS does not know what they are. Add filaments of your own (brand, name, material, temperatures and color) to the material database from the *New filament* button of the card, and PowerScreen and Fluidd show what each spool really is.
- **Camera Support.** Brightness, saturation and contrast macros, plus optional USB camera support, in a single entry.
- **Web interfaces and remote access.** Moonraker and Nginx, Fluidd (with the PowerUI theme by default), and OctoEverywhere, Moonraker Obico or Mobileraker Companion for remote monitoring and notifications.
- **Print and printer utilities.** Moonraker Timelapse, Save Z-Offset Macros, Screws Tilt Adjust, Entware, and Klipper and Moonraker backup and restore.
- **Safe by design.** Every module can be removed, dependencies are checked before installing, and configuration files are backed up before they are replaced.

## Slicer setup: other slicers and details

`START_PRINT` heats, wipes the nozzle, checks the bed mesh and purges. It only knows the temperatures and the area of the print that the slicer sends it. For OrcaSlicer, use the text of [step 5](#step-5-change-one-text-in-your-slicer).

**Other slicers:** the start G-code needs the same `START_PRINT` line, with the names that your slicer gives to the first layer temperatures (not tested by us):

| Slicer | Line |
|---|---|
| PrusaSlicer | `START_PRINT EXTRUDER_TEMP={first_layer_temperature[initial_extruder]} BED_TEMP={first_layer_bed_temperature[initial_extruder]} PRINT_MIN={first_layer_print_min[0]},{first_layer_print_min[1]} PRINT_MAX={first_layer_print_max[0]},{first_layer_print_max[1]}` |
| Cura | `START_PRINT EXTRUDER_TEMP={material_print_temperature_layer_0} BED_TEMP={material_bed_temperature_layer_0}` |

Check these four things:

- **Everything goes on the same line as `START_PRINT`.** On a second line the printer does not receive `BED_TEMP` and the bed starts at 0 °C.
- **`PRINT_MIN` and `PRINT_MAX` are the area of the first layer**, with the skirt, the brim and the prime tower. The adaptive purge line stays out of it. Without them (Cura) the classic line is used.
- **No `ADAPT_PURGE_MOD` or other purge line:** `START_PRINT` already purges.
- **The plate type matches yours.** Each plate has its own bed temperature in the filament profile.

## Boot animation

<p align="center">
  <img src="docs/images/boot-animation.gif" alt="Power Script boot animation: the nozzle prints a lightning bolt in four colors" width="480" />
</p>

The nozzle of the K1C pushes the Creality name off the screen and prints a lightning bolt, one filament at a time: green, blue,
yellow and red. Then "POWER SCRIPT" appears with "LOADING...". The whole animation lasts 6 seconds.

## Screenshots

### Start screen

Type `helper` to open it. It shows what is installed and the address of Fluidd.

<p align="center">
  <img src="docs/screenshots/start-installed.png" alt="Start screen with everything installed" width="560" />
</p>

### PowerScreen

<p align="center">
  <img src="docs/screenshots/powerscreen.png" alt="PowerScreen: Home with the CFS, Movement, Bed Mesh and a print in progress" width="720" />
</p>

All its screens are in the [PowerScreen repository](https://github.com/borferkic/K1C-CFS-POWER-SCREEN).

### Advanced menu

To install or remove one module at a time. Open it with `helper` → *Advanced menu* (*Let me choose* if nothing is installed yet).

<p align="center">
  <img src="docs/screenshots/main-menu.png" alt="Advanced menu" width="480" />
</p>

<table>
  <tr>
    <td align="center"><b>Install</b><br /><img src="docs/screenshots/install-menu.png" alt="Install menu" width="100%" /></td>
    <td align="center"><b>Information</b><br /><img src="docs/screenshots/information-menu.png" alt="Information menu" width="100%" /></td>
  </tr>
  <tr>
    <td align="center"><b>Customize &amp; PowerScreen</b><br /><img src="docs/screenshots/customize-menu.png" alt="Customize and PowerScreen menu" width="100%" /></td>
    <td align="center"><b>Tools</b><br /><img src="docs/screenshots/tools-menu.png" alt="Tools menu" width="100%" /></td>
  </tr>
  <tr>
    <td align="center"><b>Backup &amp; Restore</b><br /><img src="docs/screenshots/backup-menu.png" alt="Backup and Restore menu" width="100%" /></td>
    <td></td>
  </tr>
</table>

### CFS card for Fluidd

<p align="center">
  <img src="docs/screenshots/fluidd-cfs-refresh.png" alt="The CFS card in the Fluidd dashboard, with the REFRESH SLOTS and CFS DIAGNOSTICS buttons" width="600" />
</p>

<table>
  <tr>
    <td align="center"><b>Edit a spool</b><br /><img src="docs/screenshots/fluidd-cfs-edit-slot.png" alt="Editing a spool of the CFS card in Fluidd" width="100%" /></td>
    <td align="center"><b>New filament</b><br /><img src="docs/screenshots/fluidd-cfs-new-filament.png" alt="Adding a filament of your own to the material database" width="100%" /></td>
  </tr>
  <tr>
    <td align="center"><b>CFS Diagnostics</b><br /><img src="docs/screenshots/fluidd-cfs-diagnostics.png" alt="The CFS DIAGNOSTICS window of the Fluidd card: service, log and USB auto-recovery" width="100%" /></td>
    <td></td>
  </tr>
</table>

## Modules

This part is for people who want to know what each module does. **You do not need it to install the script.**

The paths such as `[Install] Menu → 5)` are in the **advanced menu** (`helper` → *Advanced menu*).

| | Modules |
|---|---|
| **Included in *Install everything*** | Moonraker and Nginx, Fluidd with its theme and the CFS card, Klipper Gcode Shell Command, Power Macros, Bed Coordinates Fix, M600 Support, CFS Diagnostics, CFS Custom Filaments, CFS Search Pause, PowerScreen and the boot animation |
| **Optional, from the advanced menu** | Entware, Save Z-Offset Macros, Screws Tilt Adjust, Moonraker Timelapse, Camera Support, OctoEverywhere, Moonraker Obico and Mobileraker Companion |

### PowerScreen

```text
[Customize & PowerScreen] Menu → 1) Install PowerScreen
```

PowerScreen replaces the Creality touch screen. Before installing, the script
shows a warning and asks for confirmation, because the Creality screen and the
Creality services (Creality Cloud, Creality Print LAN connection and OTA firmware
updates) are **disabled**. It then asks which build to install (`stable` or
`nightly`); *Install everything* installs `stable` without asking. Everything is backed up and restored with
`[Customize & PowerScreen] Menu → 2) Remove PowerScreen`.

### Power Macros

```text
[Install] Menu → 5) Install Power Macros
```

Installs the Power Script macros and parameters:

- **Replaces** `gcode_macro.cfg`, `printer_params.cfg` and `box.cfg` with the Power Script versions, and adds the `[include gcode_macro.cfg]`, `[include printer_params.cfg]` and `[include box.cfg]` lines to `printer.cfg` when they are missing. The versions add the `STRESS_TEST` (motion stress test), `PID_HOTEND` (hotend PID calibration) and `RELOAD_CAMERA` (restart the camera service), `CAMERA_OFF` and `CAMERA_ON` (turn the camera off and on) macros.
- Sets the CFS purge to a single 100 mm purge per color change in `box.cfg` (`box_first_clean_length`, `box_need_clean_length`, `box_need_clean_length_max` at 100), instead of the Creality 140 mm purge done twice. The firmware purges in whole rounds of that length, so you get a single round only while the flushing volume of the slicer is about 240 mm³ or less; above that it purges twice (see [Double purge on color changes](#double-purge-on-color-changes-orcaslicer)). Klipper refuses to start if `box_need_clean_length` is larger than `box_first_clean_length`.
- Sets `Tn_extrude` to 200 (Creality: 140), the length the extruder pushes on the first load of each print. It was changed because of the **distance the filament has to travel** (a longer filament path, such as a longer tube between the CFS and the printer): with a long path the CFS can report a load error (`key835` *extrude error, maybe it's blocked at the connections*, or `key849` *retrude error*) on a spool that is not blocked, and on our K1C the loads that failed with 100 worked with 200. It is a tuning value, not a guaranteed fix: we also saw one load fail with 200, and the first load now pushes 200 mm instead of 100 (the log shows `extrude = 200.0`), so with a short, healthy path you can set it back to 100 in `box.cfg`.
- Adds the bed mesh and purge line switches (`Helper-Script/adaptive-print.cfg`), turned off.

Requirement: *Klipper Gcode Shell Command* must be installed (`RELOAD_CAMERA` needs it).

After installing them, change the start G-code of your slicer: see [Slicer setup](#slicer-setup-other-slicers-and-details).

#### Bed mesh and purge line switches

Three switches appear in the **Outputs** card of Fluidd, and `START_PRINT` reads them. All are off until you turn them on:

| Switch | On |
|---|---|
| `PS_MESH_ADAPTIVE` | Measures only the area of the objects before the print (9 points for a small part, up to the 25 of the full mesh). It does not replace your saved `default` mesh |
| `PS_MESH_FULL` | Creality check: 4 corners, and the whole bed if it changed. The new mesh replaces the saved one |
| `PS_PURGE_ADAPTIVE` | Heats the nozzle and purges 50 mm of filament in a line 10 mm outside the first layer, skirt and prime tower included. Without space, or without `PRINT_MIN` and `PRINT_MAX` in the [start G-code](#slicer-setup-other-slicers-and-details), it uses the classic line. Off: Creality line at the left edge of the bed |

With both mesh switches off, **nothing is measured**: the saved mesh is loaded (the bed is only measured if there is none). If both are on, the adaptive one is used.

The same from the console: `PS_ADAPTIVE_SETTINGS MESH=0 PURGE=0` (`MESH`: 0 off, 1 adaptive, 2 full; `PURGE`: 0 classic, 1 adaptive). The choice of the last print survives a restart.

The adaptive mesh needs the objects in the file (**Exclude objects** in OrcaSlicer). Without them, the full mesh is measured.

#### Camera off and on (Important for CFS disconnections)

<p align="center">
  <img src="docs/screenshots/powerscreen-camera-icon.png" alt="The camera icon in the title bar of PowerScreen, with the camera off" width="160" />
</p>

`CAMERA_OFF` stops the camera service (`cam_app` and `mjpg_streamer`) and `CAMERA_ON` starts it again, from the Fluidd *Macros* panel, the console, or the **camera icon at the top right of the PowerScreen title bar** (next to the Wi-Fi icon and the clock): tap it to switch. The picture above shows the icon with the camera **off** (crossed out); with the camera on it is green and without the cross. PowerScreen asks for confirmation if you turn the camera off while printing. While the camera is off it stops using the USB hub it shares with the CFS adapter, which is useful to check whether the video traffic has to do with the CFS disconnections, and there are no timelapse photos. The camera comes back on its own after a restart of the printer.

Before replacing anything, the first copy of each file is saved in
`/usr/data/helper-script-backup/power-config/` and is never overwritten.
`[Remove] Menu → 5) Remove Power Macros` restores those originals.

### Bed Coordinates Fix

```text
[Install] Menu → 6) Install Bed Coordinates Fix
```

**The problem.** The CFS firmware for the K1C misaligns the bed coordinates and their limits. As a result:

- The nozzle does not pass over the cleaning brush when it wipes itself.
- The slicer cannot use the Y axis beyond 215 mm, although the bed is 220 mm deep.
- The default bed mesh area leaves the edges of the bed unmeasured, so the mesh is incomplete.

**What the fix does.** It corrects the coordinates and limits so the whole bed is usable and the nozzle wipes on the brush. It changes only these keys of `printer.cfg` and does not need any other module:

| Section | Key | Value | Purpose |
|---|---|---|---|
| `[stepper_y]` | `position_endstop`, `position_min` | `-0.5` | Y origin and lower limit |
| `[stepper_y]` | `position_max` | `227.5` | Y travel, enough to reach the brush area |
| `[stepper_y]` | `gcode_position_max` | `220` | Maximum Y the slicer can use (the full depth of the bed) |
| `[prtouch_v2]` | `clr_noz_start_x`, `clr_noz_start_y`, `clr_noz_len_x`, `clr_xy_quick_spd` | `59`, `223`, `25`, `70` | Nozzle wipe on the brush: from X 59 to X 84 at Y 223, at 70 mm/s (the firmware default is 100). `clr_noz_start_y` is left as a single value: the firmware only uses the first of its `#`-separated values (`223#205#210#223`), so the rest is removed |
| `[bed_mesh]` | `mesh_min`, `mesh_max` | `1,1`, `220,215` | Area probed by the bed mesh: X from 1 to 220 and Y from 1 to 215. Y stops at 215 because the toolhead collides beyond it, so the mesh is more complete without reaching that point |

**Bed leveling.** The bed mesh now probes from `1,1` to `220,215`. The firmware default is `10,10` to `210,210`, which leaves a border of about 10 mm without measurement. The mesh grows to cover almost the whole bed: X reaches 220 mm and Y stops at 215 mm, because the toolhead collides beyond that point on the Y axis.

**Result.** With the fix installed, Y can be used up to 220 mm in the slicer, the nozzle passes over the cleaning brush and the bed mesh covers the bed up to X 220 and Y 215 instead of leaving the edges out.

**Backup and removal.** The original values are saved in `/usr/data/helper-script-backup/bed-fix/`.
`[Remove] Menu → 6) Remove Bed Coordinates Fix` puts them back without touching the includes added by other modules.

**Only for the K1C.** These values are for its 220 × 220 mm bed: do not install this module on a [K1 Max](#k1-max).

### M600 Support

```text
[Install] Menu → 9) Install M600 Support
```

The CFS firmware does not define `M600`. This module adds it so the slicer can
insert manual filament changes:

> [!IMPORTANT]
> **Write it in lowercase in the slicer: `m600`.** When the firmware reads a print file it replaces every line that starts with `M600` by a plain `PAUSE`, so the menu never opens. In OrcaSlicer: edit the printer → **Machine G-code** → **Change filament G-code** → `m600`. Slice your files again after the change.

1. Add `m600` in the slicer at the layer where the color must change (or let the filament sensor trigger it when the filament runs out).
2. The printer pauses and parks the toolhead. Without PowerScreen, it also unloads the filament.
3. With PowerScreen installed, the **MANUAL FILAMENT CHANGE** menu opens and the filament stays in place until you press `UNLOAD`, which cuts it first. The menu has five buttons (`UNLOAD`, `LOAD`, `RESUME`, `STOP`, `CLOSE`). `LOAD` and `UNLOAD` are disabled while a print is running. Without PowerScreen, a Fluidd prompt is shown instead.
4. Change the filament with the buttons and press `RESUME` in that same menu to continue the print. With PowerScreen, it purges 5 mm first; the other resume buttons do not.

If the print is already paused, `M600` only opens the menu.

The module does not override the CFS `RESUME`: it adds `FILAMENT_CHANGE_RESUME` and
`FILAMENT_CHANGE_CANCEL`, which restore the fan, the idle timeout and the module state and
then call the firmware commands. The automatic CFS color changes do not use `M600`.

### PowerUI Theme for Fluidd

```text
[Customize & PowerScreen] Menu → 5) Install PowerUI Theme for Fluidd
```

Adds the **PowerUI** theme to Fluidd and selects it: the Power Script logo in the top bar and as the faint
background logo of the page (Fluidd's own *background logo* setting), and the Power Script green (`#4ADE80`) as the accent
color. **It is applied automatically every time you install Fluidd from this script**, so it is the default theme; choose
another one in the Fluidd theme settings if you prefer. If Fluidd is already installed, the script adds the theme at the top of its list the next time it starts, and selects it only if you never chose a theme; run this option to select it.
It is added to the Fluidd `config.json` without replacing it, so the themes of your Fluidd version
are kept. If a Fluidd update removes it, the script adds it back the next time it starts.

Fluidd needs Moonraker running to remember the selected theme; if it is not running, pick PowerUI in the
Fluidd theme settings. Close the Fluidd tabs and clear the browser cache if the theme does not change.

### CFS Panel for Fluidd

> [!IMPORTANT]
> This module needs **Fluidd** (`[Install] Menu → 2`).

```text
[Customize & PowerScreen] Menu → 6) Install CFS Panel for Fluidd
```

**It is added automatically with Fluidd**, and to a Fluidd that is already installed the next time the script starts. If you remove it, it stays removed until you run this option.

Adds a card to the Fluidd dashboard with the look of Fluidd's own cards (see the [screenshots](#cfs-card-for-fluidd) above):

- **The four slots of the CFS box:** a spool in the real color, the material, the remaining filament in meters when the box reports it, and a green dot on the loaded slot. Empty slots are dimmed. With more than one box connected, each box gets its own group.
- **Humidity and temperature of the box.**
- **Click a spool to edit it** (or `Tab` and `Enter`). Choose the brand, the material and the filament from the Creality material database (the nozzle temperatures of the filament are shown) and the color, with a picker or a palette. Saving sends the same two commands as the Creality interface and PowerScreen (`BOX_MODIFY_TN_DATA` for `material_type` and `color_value`) and then checks that the CFS reports the change. Editing is blocked while a print is running.
- **Move it, dock it or undock it.** The card starts docked in the dashboard, below the cards of its column. Drag it by its title (with a finger, by the word *CFS*) and drop it between two Fluidd cards, in any column: a line shows where it will go and `Esc` cancels. While you use Fluidd's own layout mode, the card waits below its column and then goes back to its place. The button in its title bar undocks it into a floating card that you can drag anywhere, and the same button docks it again. The arrow collapses it, like the one of the Fluidd cards. The mode, the position and the collapsed state are kept in the browser.

The card reads Moonraker only (the `box` object of Klipper and the gcode endpoint): it does not need the Creality web server and it does not change Klipper. It only appears when the printer has a CFS, and it says *CFS disconnected* when the box is not connected and *No data from the printer* when Moonraker or Klipper does not answer.

It is added by copying `power-cfs-panel.js` to the Fluidd folder and adding one `<script>` tag to Fluidd's `index.html`. Fluidd keeps its own page in the browser cache (it is a PWA), so the module also updates the revision of `index.html` in Fluidd's `sw.js`: that is what makes the browsers load the new page. If a Fluidd update replaces those files, the script adds the card back the next time it starts. After installing, close every Fluidd tab and open it again (twice if the card is not there yet); `Ctrl+Shift+R` also works.
`[Customize & PowerScreen] Menu → 7) Remove CFS Panel for Fluidd` takes it out again.

### Camera Support

```text
[Install] Menu → 11) Install Camera Support
```

Installs the macros to adjust the camera (brightness, saturation, contrast...)
and, when you answer yes, USB Camera Support to use a third-party USB camera
(needs Entware). Cameras with the new hardware always get the USB service.
*Klipper Gcode Shell Command* is required.

### CFS Diagnostics (beta)

> **Critical fault and beta status.** The random disconnection of the CFS box is a critical fault of the K1C with the CFS: the print can fail and the box may only come back after unplugging the USB cable. This module and its reconnection script were created because of it. They are in **beta**: the USB reset is proven by hand and in simulation, and it still has to be confirmed on real drops. Use the logs to report what happens.

```text
[Install] Menu → 15) Install CFS Diagnostics
```

Installs a small service (`/usr/data/helper-script/files/cfs-diag/cfs_diag.sh`) that watches the CFS box through Moonraker and writes `/usr/data/printer_data/logs/cfs_diag.log`.

- **How often it checks:** every 5 seconds, and every 60 seconds once the CFS has been unplugged for 5 minutes.
- **What it records:** every time the box goes from `connect` to `disconnect`, a snapshot with the state of the USB adapter, the kernel log and the Klipper log, the duration, and the probable cause (the USB hub disabling the adapter port, the adapter read channel stalling with `urb stopped: -32`, the adapter disappearing, or communication timeouts). A one-line summary per event is kept.
- **USB auto-recovery (on by default when installed):** when the box has been disconnected for 20 seconds, the USB adapter is still present and the printer is **not printing**, it resets the USB device (the same as unplugging and plugging the cable). It tries at most 3 times per event, 60 seconds apart, and at most 6 times per hour, and logs each attempt. It never changes Klipper, the firmware or the box.
- **Macros:** `CFS_DIAG_STATUS`, `CFS_DIAG_SUMMARY`, `CFS_DIAG_SNAPSHOT`, `CFS_DIAG_CLEAN`, `CFS_DIAG_AUTORECOVER_ON`, `CFS_DIAG_AUTORECOVER_OFF`, `CFS_DIAG_LOG_ON`, `CFS_DIAG_LOG_OFF`, `CFS_DIAG_ENABLE` and `CFS_DIAG_DISABLE`.
- **Log size:** the log is rotated at 1 MB and one backup (`cfs_diag.log.1`) is kept, so it never takes more than about 2 MB. `CFS_DIAG_LOG_OFF` stops writing it altogether while the watcher and the USB auto-recovery keep running (`CFS_DIAG_DISABLE` stops everything, recovery included).
- **Refresh slots (Fluidd):** if you take a spool out (or put one in) the card does not notice by itself: the CFS only checks its slots when it is asked to, and the Creality firmware only does it when you press the refresh button of its screen. The card has a **REFRESH SLOTS** button that sends the same command as the printer screen (`BOX_INFO_REFRESH`, all the slots): the CFS moves the filament of each slot a little to see if a spool is there and reads its RFID tag. It is disabled while printing, because that movement could upset a color change.
- **From Fluidd:** with the CFS Panel for Fluidd installed, the card has a **CFS DIAGNOSTICS** button. Its window shows the state, turns the service, the log and the USB auto-recovery on and off, downloads the log (and the previous one) and deletes it. It only needs the macros above, so it appears once CFS Diagnostics is installed.

Requirement: *Klipper Gcode Shell Command* must be installed.
`[Remove] Menu → 15) Remove CFS Diagnostics` turns the auto-recovery off, stops the service and removes the macros; the log is kept.

### CFS Custom Filaments

```text
[Install] Menu → 16) Install CFS Custom Filaments
```

Most spools have no RFID tag, so the CFS does not know what they are and they show as *Not set*. This module lets you add filaments of your own to the material database of the K1C and then choose them for a slot, so that PowerScreen and the CFS card of Fluidd show what the spool really is, for example *K3D PLA MATE*.

- **Add a filament:** open a spool in the CFS card of Fluidd and press **New filament** (the button only appears when this module is installed). Pick a similar filament as the base, because the new one starts as a copy of it, and give it a brand, a name, the material, the nozzle, minimum and maximum temperatures and a color. Names use letters, digits, spaces and `. _ + -`, up to 24 characters.
- **Delete a filament:** **Delete this filament** in the same editor. Spools that were using it show as an unknown material until you choose another one.
- **Ids:** the new filaments get the ids `90001` to `99999`; Creality uses `00001` to `29001`, so they never collide.
- **Where it writes:** `material_database.json` and `material_option.json` in `/usr/data/creality/userdata/box`. The first time, a copy of both originals is kept in `/usr/data/backup-cfs-materials`, and every file is written whole and checked before it replaces the old one. Your own list is kept in `/usr/data/printer_data/config/Helper-Script/cfs-custom-materials.json`.
- **Firmware updates:** an update restores the original database. The next time the script starts it puts your filaments back from that list.
- **PowerScreen** reads the material database when it starts: restart PowerScreen (or the printer) to see a new filament there. The CFS card of Fluidd shows it right away.
- **Macros:** `CFS_ADD_MATERIAL`, `CFS_REMOVE_MATERIAL` and `CFS_LIST_MATERIALS`. They refuse to run while printing. Values have no spaces: a `~` stands for a space and the color is `RRGGBB` without `#`:

  ```text
  CFS_ADD_MATERIAL BASE=00001 BRAND=K3D NAME=PLA~MATE TYPE=PLA NOZZLE=220 MIN=190 MAX=230 COLOR=FFFFFF
  CFS_REMOVE_MATERIAL ID=90001
  ```

Requirement: *Klipper Gcode Shell Command* must be installed (the install adds an `include` to `printer.cfg` and restarts Klipper).
`[Remove] Menu → 16) Remove CFS Custom Filaments` removes the macros but **keeps your filaments** in the database. To take them all out: `sh /usr/data/helper-script/files/cfs-materials/cfs_materials.sh remove-all`.

### CFS Search Pause

Without the CFS, Klipper looks for the box without stopping: a round of about 31 seconds, with its messages in `klippy.log` and in the log of CFS Diagnostics. This module makes it wait while the USB adapter of the CFS is not there. When you plug the CFS in, Klipper searches again within 5 seconds, without a restart.

It also corrects three things of the filament changes with the CFS:

- **Temperatures of your slicer.** The firmware went back to the part at the temperature of the purge (220 °C, or 250 °C after PETG). Now the nozzle cools down over the purge chute, pushes 20 mm of filament to fill itself, wipes and then goes back at the temperature of your slicer. Each change that has to cool down takes longer: about 40 seconds to go from 250 to 205 °C, and 7 more to fill and wipe.
- **The CFS keeps feeding after a short USB drop.** The firmware sent it to idle when it connected again, and the printer went on printing in the air. *Tested on a PC with the code of the firmware; not yet seen in a real drop.*
- **The print pauses if the CFS does not come back** in about 30 seconds, and the console of Fluidd says why.

- **Installed automatically** the next time the script starts, on printers with the CFS configuration (`[auto_addr]` in `box.cfg`). Klipper restarts once. If you remove it, it stays removed until you install it again.
- **After unplugging the CFS** Klipper needs about 2 minutes to mark it as disconnected, and about 5 minutes after starting without it. The search stops then.
- **What it does not stop:** two messages per second of the firmware (`HEART_PROCESS` and `CHeck connect`).
- **It does not change any file of the firmware.** It is a small Klipper module, `cfs_search.py`, linked in `klippy/extras`. If a firmware update deletes it, Klipper reports that `[cfs_search]` is not valid: start the script once and it is linked again.

```text
[Install] Menu → 17) Install CFS Search Pause
[Remove] Menu → 17) Remove CFS Search Pause
```

### Boot animation

The first time the script runs it replaces the boot animation in
`/etc/boot-display` with the Power Script one (see the preview above). The original animation is saved in
`/usr/data/helper-script-backup/boot-display-original.tar.gz`. There is no menu
entry: if a firmware update restores the Creality animation, clone the script
again to apply it again.

## Updates in detail

`helper` → *Update everything* downloads the new version and applies its changes: see [Update](#update). Fluidd and the
components with an update manager entry can also be updated from Fluidd (**Settings → Software Updates**).

### Moonraker and Fluidd versions

| Component | Version installed | Updates |
|---|---|---|
| Moonraker | `v0.11.0-41` (commit `c390c46`), always the same | Only with a new version of this script, after testing it |
| Fluidd | The latest official release. Tested with `v1.39.0` | From Fluidd itself, as usual |

> [!WARNING]
> **Do not update Moonraker by hand, and do not remove `pinned_commit` from `moonraker.conf`.** Moonraker may stop
> starting, and without it Fluidd and PowerScreen lose the connection with the printer.

**Why Moonraker stays at one version.** The K1C comes with Python 3.8 and has no compiler. Since August 2026 the
Python packages that Moonraker asks for are meant for newer versions of Python. The code of `v0.11.0-41` works on the K1C with the
packages that this script brings, but the *Update* button of Fluidd also tries to build the new packages on the printer.
It cannot, it can fill the system partition, and Moonraker does not start again. This happened on a real K1C.

**Why Fluidd is not fixed.** It is only web files, with nothing to build on the printer. The CFS card and the themes
are kept when it is updated.

**If Moonraker is already installed,** the script keeps the version you have and only stops its updates.

## Menus

| Menu | Content |
|---|---|
| Start screen | Install, update, repair or remove everything, and open the advanced menu |
| `[Install]` | 1 Moonraker and Nginx, 2 Fluidd, 3 Entware, 4 Klipper Gcode Shell Command, 5 Power Macros, 6 Bed Coordinates Fix, 7 Save Z-Offset Macros, 8 Screws Tilt Adjust Support, 9 M600 Support, 10 Moonraker Timelapse, 11 Camera Support, 12 OctoEverywhere, 13 Moonraker Obico, 14 Mobileraker Companion, 15 CFS Diagnostics, 16 CFS Custom Filaments, 17 CFS Search Pause |
| `[Remove]` | The same 17 entries |
| `[Customize & PowerScreen]` | 1 Install / 2 Remove PowerScreen, 3 Remove / 4 Restore the Creality Web Interface, 5 PowerUI Theme for Fluidd, 6 Install / 7 Remove CFS Panel for Fluidd |
| `[Backup & Restore]` | Klipper configuration files and Moonraker database |
| `[Tools]` | Klipper configuration updates, camera settings, service restarts, Entware updates, cache and log cleanup, firmware restore and factory reset |
| `[Information]` | Installed components and their status |

## Known issues

### Files sliced for KAMP

KAMP was a module of this script until `v1.3.10`. The Power Macros now have a single `START_PRINT` that heats,
wipes the nozzle, checks the bed mesh and purges at the temperature of the filament, so **`ADAPT_PURGE_MOD` no longer exists**.

- **On the printer:** open the script (`helper`) and choose *Update everything*. It removes KAMP and brings the new `START_PRINT`, unless you edited your macros: then the new version is next to yours, with `.new` at the end.
- **In the slicer:** delete `ADAPT_PURGE_MOD` from the machine start G-code and pass both temperatures on one line, as in [step 5](#step-5-change-one-text-in-your-slicer).
- **Files sliced before:** `ADAPT_PURGE_MOD` only gives an *Unknown command* warning, because `START_PRINT` already purged. Without `BED_TEMP` the bed starts at 0 °C, so slice again the files that need a heated bed.

### Double purge on color changes (OrcaSlicer)

On a CFS color change the firmware purges in rounds of a fixed length (`box_need_clean_length`: 100 mm with the Power Macros, 140 mm in the Creality original) and every round is pushed whole. The slicer asks for a flushing volume in mm³, the firmware converts it to a length (`volume / 2.405` mm for 1.75 mm filament) and the number of rounds is that length divided by the round, rounded up. With the 100 mm round, a volume above about **240 mm³** needs a second round, so the printer purges **twice**. This applies to files that do not purge in the prime tower (`purge_in_prime_tower = 0`), which is the usual case with the CFS.

To keep a single round in OrcaSlicer:

1. Open **Preferences** and disable the automatic calculation of the flushing volumes. Otherwise Orca recalculates them every time the filaments or their colors change and overwrites your values (the dialog says so itself).
2. Open the flushing volumes dialog and set **235** in every cell outside the diagonal (the diagonal stays at 0). **Leave the multiplier at 1:** the slicer and the firmware both apply it, so a smaller one purges too little and the colors mix.
3. Slice again.

<p align="center">
  <img src="docs/screenshots/orca-flushing-volumes.png" alt="OrcaSlicer flushing volumes dialog with 235 mm3 in every filament pair" width="380" />
</p>

With 235 mm³ the Klipper log shows `flush_len: 97` and one round, `length: [100]`, on every color change instead of two. Check it with your own filaments: the less filament is purged, the more of the previous color can remain when going from a dark color to a light one. If that happens, raise the value of that pair, keeping it at or below 240.

### Repository error when installing Moonraker

To avoid a repository warning when installing Moonraker, mark it as a safe Git
directory:

```sh
git config --global --add safe.directory /usr/data/moonraker/moonraker
```

## Guía rápida en español

> [!IMPORTANT]
> **Esta guía y este script están hechos para la Creality K1C** (cama de 220 × 220 mm). Si tienes una **K1 Max**, su cama es más grande:
> tendrás que ajustar los valores de la cama antes de imprimir. No uses *Install everything* y lee antes la sección [K1 Max](#k1-max).

**Antes de empezar:** una K1C con el firmware del CFS, encendida, con Wi-Fi, con la fecha y la hora correctas y sin imprimir.

1. **Busca los datos en la pantalla de la impresora.** En *Settings → Network* está la dirección IP. En *Settings → Root account information* están el usuario (`root`) y la contraseña.
2. **Conéctate desde tu computadora.** Abre PowerShell (Windows) o Terminal (Mac y Linux) y escribe esto con la dirección de tu impresora. La contraseña no se ve mientras la escribes: es normal.

   ```sh
   ssh root@IP_DE_TU_K1C
   ```

3. **Descarga el script y ábrelo.** Copia las dos líneas, una por una:

   ```sh
   git clone --depth 1 https://github.com/borferkic/K1C-CFS-Power-Script.git /usr/data/helper-script
   ```

   ```sh
   sh /usr/data/helper-script/helper.sh
   ```

4. **Escribe `1` (*Install everything*) y pulsa `Enter`.** Trabaja solo durante varios minutos. No apagues la impresora ni cierres la ventana. PowerScreen reemplaza la pantalla de Creality, así que Creality Cloud, Creality Print por Wi-Fi y las actualizaciones de Creality dejan de funcionar. Si las necesitas, elige `2`.
5. **Cambia el texto de inicio en OrcaSlicer.** Edita la impresora, abre *Machine G-code → Machine start G-code*, borra lo que hay, pega el texto del [paso 5](#step-5-change-one-text-in-your-slicer) y guarda el perfil. Después vuelve a laminar tus archivos. Sin este paso la cama puede quedarse fría.
6. **Abre Fluidd en el navegador:** `http://IP_DE_TU_K1C:4408`. Más abajo está la tarjeta del CFS: haz clic en una bobina para elegir su material y su color.

**Para actualizar:** escribe `helper` y elige *Update everything*. Las macros que hayas editado no se sobrescriben.

**Para volver a Creality:** escribe `helper`, elige *Remove everything* y, al terminar, apaga y enciende la impresora. Tus archivos, videos, historial y filamentos no se borran.

**Si algo falla:** el script dice qué pasó y qué hacer. Al abrirlo otra vez con `helper`, continúa donde se quedó.

## Credits

- [Guilouz](https://github.com/Guilouz) — author of the original
  [Creality Helper Script](https://github.com/Guilouz/Creality-Helper-Script)
  and its [Wiki](https://guilouz.github.io/Creality-Helper-Script-Wiki/).
- [Nik-oli](https://github.com/Nik-oli) — CFS firmware adaptations
  ([Creality-Helper-Script-K1-CFS](https://github.com/Nik-oli/Creality-Helper-Script-K1-CFS)).

- [Kyle Hansen (kyleisah)](https://github.com/kyleisah/Klipper-Adaptive-Meshing-Purging) — KAMP,
  the base of the adaptive bed mesh and purge line.

### AI assistance

Part of this project was developed with the help of Claude (Anthropic): roughly
30% of the QA work, the performance tests and simulations, and about 60% of the
documentation writing. Design decisions, code review, and testing on the printer
were done by the author.

## License

This project is licensed under the GNU General Public License v3.0. See
[LICENSE](LICENSE).
