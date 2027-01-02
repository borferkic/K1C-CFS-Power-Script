# Changelog

All notable changes to the CFS Power Script. Each release on GitHub carries the entry of its version.

## v2.0.0

The CFS Power Script is now one package: you answer one question and your K1C is ready. This is what changed since `v1.3.9`.

### Added
- **Install everything.** One option installs Fluidd with the CFS card, the Power Macros, the bed fix, the CFS tools and PowerScreen. If a step fails, it says what to do and continues where it stopped.
- **Update everything.** One option downloads the new version and applies it, macros included. The files you have edited are never overwritten: the new version is left next to them, with `.new` at the end of its name.
- **Remove everything.** One option brings back the Creality screen, Creality Cloud and the settings you had before. Your print files, videos, history and CFS filaments stay.
- **New start screen.** It shows what is installed, the address of Fluidd and the recommended option. The menus to install one module at a time are now in the advanced menu.
- **Adaptive bed mesh and purge line,** only where the print is. You turn them on and off in Fluidd.
- **New README,** with a step by step guide, pictures and a short guide in Spanish.
- **New boot animation.** The nozzle prints the lightning bolt with four filaments.

### Better prints with the CFS
- **The CFS uses the temperatures of your slicer.** Before, it could go back to the part with the nozzle still at the temperature of the purge, 220 °C or 250 °C after PETG.
- **The nozzle goes back clean and full.** After a purge it cools down over the chute, pushes 20 mm of filament and wipes. Each change that has to cool down takes longer and uses a little more filament.
- **The CFS keeps feeding after a short USB drop.** Before, the printer could go on printing in the air. If the CFS does not come back in about 30 seconds, the print pauses. Tested on a PC, not yet seen in a real drop.
- **Without the CFS, Klipper waits** instead of looking for it without stopping and filling its log.
- **The manual cut is as gentle as the one of the CFS.**

### Fixed
- **Pause and filament change:** `RESUME` restores the temperature of the print, and the filament change menu opens while printing. In the slicer, write `m600` in lowercase.
- **Start of the print:** it waits until the bed is hot before the purge, and plates that need no heat no longer block it.
- **Purge line:** it is drawn outside the whole first layer, so the nozzle does not hit it.
- **CFS card of Fluidd:** it stays after a Fluidd update, can be moved between the other cards, shows the name of each filament and says when there is no data from the printer.
- **Moonraker no longer stays off after a restart.** When it took more than a second to close, it did not start again, and PowerScreen waited for the printer forever. *Install everything* and *Remove everything* also start it if it was off. *Update everything* brings the fix too.
- **Moonraker** stays at a version that works on the K1C, `v0.11.0-41`, and is not offered as an update.
- **Obico, OctoEverywhere and Mobileraker:** installing one of them no longer turns off the certificate check of Git.

### Removed
- **KAMP.** The Power Macros do the same with a single `START_PRINT`. The script takes it out by itself.
- **Mainsail, Buzzer Support, Nozzle Cleaning Fan Control, Git Backup and Creality Dynamic Logos** are no longer offered. If you have one, it keeps working until you remove it.

### How to update
1. Type `helper` and choose *Update everything*. With a version older than `v1.8.0`, answer `y` to the update and type `helper` again: the macros are updated then.
2. **Coming from `v1.4.2` or older?** Change the start G-code of your slicer ([step 5 of the guide](https://github.com/borferkic/K1C-CFS-Power-Script#step-5-change-one-text-in-your-slicer)) and slice your files again. Without it the purge line does not know where your print is, and from `v1.3.10` or older the bed can stay cold.
3. If you edited your macros, compare them with the files that end in `.new`.

### Good to know
- **Made for the K1C.** On a K1 Max you have to adjust the bed values first: see the README.
- PowerScreen replaces the Creality screen, so Creality Cloud, Creality Print over Wi-Fi and the Creality updates stop working. To keep them, choose *Install, but keep the Creality screen*.
- *Install everything* installs the stable version of [PowerScreen](https://github.com/borferkic/K1C-CFS-POWER-SCREEN), `1.0.0` on the day of this release, and the Creality logo no longer shows after the boot animation. The nightly build is optional, from the advanced menu.

**Tested on a K1C with firmware `2.3.5.34`:** prints with one filament and with PLA and PETG from the CFS, pause and resume, filament change without the CFS, the manual cut, updates and the boot animation.

**Tested in a simulation with the K1C firmware,** not yet on a printer: installing from a factory reset and *Remove everything*.

## v1.8.5

### Changed
- **New README.** A step by step guide with pictures: what you need, how to connect, install, update and go back to Creality, what to do when something fails, and a short guide in Spanish. It says clearly that the script is made for the K1C, and what has to be adjusted on a K1 Max.
- **New boot animation.** The nozzle of the K1C prints the lightning bolt with four filaments. It lasts 6 seconds. *Update everything* installs it.

### Fixed
- After *Remove everything*, opening the script or updating it no longer changes the boot animation: the one of Creality stays until you install again.

### Good to know
- At the end of the animation the Creality logo can show for a moment before PowerScreen starts. The fix belongs to PowerScreen and comes in one of its next versions.

**Installing, updating and removing were tested in a simulation with the K1C firmware.**

## v1.8.4

### Changed
- **The manual cut no longer hits the cutter harder than the CFS.** The `PS_NOCFS_UNLOAD_FILAMENT` macro moved to the cutter and cut 50% faster than the CFS, and went 1.1 mm further. Now it uses the cutting speed and position of the CFS, read from `box.cfg`, so they stay the same if you change them there.

### Good to know
- If you edited `gcode_macro.cfg`, your file is not changed: the new version is left next to it as `gcode_macro.cfg.new`.
- The **Unload** button of PowerScreen uses its own macro and does not change with this version.

**Tested on a PC,** not yet with a real cut on a printer. The first time, check that the filament comes out cut.

## v1.8.3

### Changed
- **New start screen.** When you type `helper` you now see the name of the script over four filament colors, what is installed, the address of Fluidd and the recommended option highlighted. The options are the same as before.

**Tested in a simulation with the K1C firmware,** not yet on a printer.

## v1.8.2

### Fixed
- **The CFS keeps feeding when its USB connection drops for a moment during a print.** When the CFS connected again, the Creality firmware sent it to idle even with a print running, and the printer could go on printing in the air. Now the CFS keeps feeding the same spool.
- **The print pauses if the CFS does not come back.** After about 30 seconds without feeding, the print is paused and the console of Fluidd says why.
- **The nozzle no longer goes back to the part half empty after a purge.** It drips while it cools down, so now it waits over the purge chute, pushes 20 mm of filament at the print temperature, wipes the nozzle and then goes back.

### Good to know
- Every filament change where the nozzle has to cool down uses 20 mm more of filament and takes about 7 seconds more.
- This does not prevent the USB drops themselves. If one happens in the middle of a filament change, the Creality firmware still handles it.
- This is part of the **CFS Search Pause** module. If you removed it, install it again to get these changes.

**Tested on a PC with the CFS code of the K1C firmware,** not yet in a print.

## v1.8.1

### Fixed
- **The nozzle waits before it goes back to the part.** After a filament change, or when you resume a pause, the Creality firmware returned to the part while the nozzle was still at the temperature of the purge (220 °C, or 250 °C after PETG). Now it cools down over the purge chute, wipes the nozzle and then goes back.
- **The CFS prints with the temperatures of your slicer,** also the first layer one. Before, it used the ones of the material database, or 220 °C when it did not know the filament. After a pause it keeps the temperature that the print had. The purge itself stays as hot as before.
- **The CFS card of Fluidd saves the material the way the firmware expects it,** so the CFS knows the filament that you chose, and the card shows its name instead of `Material 190003`.

### Good to know
- A filament change takes longer when the nozzle has to cool down, for example from PETG to PLA.
- This is part of the **CFS Search Pause** module. If you removed it, install it again to get these changes.
- PowerScreen still shows `Material 1xxxxx` for the spools that you save from the Fluidd card. Set them from PowerScreen if you want to see the name there.

**Tested on a PC with the CFS code of the K1C firmware,** not yet in a print.

## v1.8.0

### Added
- **Update everything:** when there is a new version, the start screen shows it and one option downloads it, applies it and restarts Klipper. If something fails, it says what happened and what to do.
- **The Power Macros are updated too.** Until now you had to reapply them by hand after an update.
- **Your edited macros and settings are never overwritten.** If you changed one of these files, the new version is left next to it, with `.new` at the end of its name, and the script tells you once.

### Changed
- If you update from Fluidd, the macros are applied the next time you open the script with `helper`.
- The confirmation of **Remove everything** says that a copy of your edited macros and settings is saved first.

**To get this version,** the script still updates the old way: answer `y` and type `helper` again. *Update everything* works from the next version on.

**Tested in a simulation with the K1C firmware,** updating from v1.0.0, v1.3.6, v1.4.0, v1.4.4 and v1.7.0, not yet on a printer.

## v1.7.0

### Added
- **Remove everything:** a new option of the start screen takes out PowerScreen and every module, and your printer goes back to how it was before, with the Creality screen and your original settings. If you installed extras, such as Timelapse or OctoEverywhere, it names them before you confirm.
- It keeps your print files, videos, print history and CFS filaments, and saves a copy of the settings that you had in `/usr/data/helper-script-backup`. If a step fails, run it again and it continues where it stopped.
- **The original boot animation** comes back with it. If you install everything again later, the Power Script one returns.

### Fixed
- **Removing PowerScreen** also restores the original Python graphics library and deletes the links that were left behind.
- **Removing Screws Tilt Adjust Support** deletes its Klipper module on the firmwares that did not have one.

**Tested in a simulation with the K1C firmware,** not yet on a printer.

## v1.6.2

### Removed
- **Mainsail, Buzzer Support, Nozzle Cleaning Fan Control, Git Backup and Creality Dynamic Logos for Fluidd** are no longer offered. Fluidd is the web interface of this script, with the CFS card and the PowerUI theme.
- **If you already have one of them, it keeps working.** The `[Remove]` menu shows it under *No longer offered* until you remove it. The Creality theme stays in Fluidd, but the script no longer adds it again after a Fluidd update.

### Changed
- **New numbers in the menus:** `[Install]` and `[Remove]` go from 21 options to 17, and `[Customize & PowerScreen]` from 8 to 7. `[Information]` only lists the modules that are offered.

## v1.6.1

### Changed
- **New start screen:** `helper` opens a simple screen that depends on your printer. If something is missing it offers to install everything; if all is installed it says so and offers to repair it. Without PowerScreen it offers to add it.
- **Advanced menu:** the menu with one module at a time is now behind the start screen, and its options have the numbers of always: `[Install]` is 1 again.

## v1.6.0

### Added
- **Install everything:** option 1 of the main menu installs the whole package with one answer: Moonraker, Nginx, Fluidd with the CFS card and the theme, the Power Macros, the Bed Coordinates Fix, M600 Support, CFS Diagnostics, CFS Custom Filaments and the latest nightly of PowerScreen. You can also keep the Creality screen.
- It shows the steps and, if one of them fails, says what to do. Run it again and it continues where it stopped. The details are saved in `/usr/data/power-script-install.log`.
- What is already installed is skipped, and the macros that you have edited are not changed.

### Changed
- **Main menu:** the other options move down one number. `[Install]` is now 2.

**First version of the new installer.** It has been simulated from a factory K1C, but not yet tested on a printer from scratch. The menus to install one module at a time are still there.

## v1.5.2

### Fixed
- **Moonraker stays at a tested version.** The newest Moonraker asks for Python packages that the K1C cannot build, and updating it from Fluidd could leave it without starting. New installations get `v0.11.0-41`, and it is no longer offered as an update. If Moonraker is already installed, the script keeps the version you have and restarts Moonraker once.

### Changed
- **README:** the versions of Moonraker and Fluidd that are installed, and why.

**To get it:** update the script and run it once. Do not update Moonraker from Fluidd before that.

## v1.5.1

### Changed
- **CFS panel for Fluidd:** the humidity and temperature labels have the shape and the gray of the Fluidd buttons.

**To get it:** update the script, run it once, close every Fluidd tab and open it again.

## v1.5.0

### Added
- **CFS Search Pause.** Without the CFS, Klipper kept looking for it without stopping and filled `klippy.log` with the attempts. It now waits while the USB adapter of the CFS is unplugged, and searches again within 5 seconds when you plug it in. It is installed the next time the script starts, restarts Klipper once and does not change any file of the firmware. To take it out, use the Remove menu, option 21: it stays removed.

Checked in simulation with the Klipper modules of firmware 2.3.5.34 and a simulated CFS, not on the printer yet.

**To get it:** update the script and run it once.

## v1.4.8

### Changed
- **PowerUI is the default Fluidd theme.** It is the first of the list, and it is selected if you never chose a theme. The theme you chose is not changed.
- **CFS Diagnostics:** it checks every 60 seconds instead of every 5 once the CFS has been unplugged for 5 minutes.

### Fixed
- **Obico, OctoEverywhere and Mobileraker:** installing one of them turned off the certificate check of Git for every later download. It is now skipped for that installation only. The guide had the same problem.
- **CFS Diagnostics:** with the CFS unplugged, every Klipper restart was recorded as a new disconnection.
- **Screws Tilt Adjust Support:** the installation stopped when `screws_tilt_adjust.pyc` was missing.
- **Nozzle Cleaning Fan Control:** the previous folder was not removed when installing again.
- Wrong texts in the menus.

Checked in simulation, not on the printer yet.

**To get it:** update the script, run it once and restart the printer.

**If you installed Obico, OctoEverywhere or Mobileraker with an older version**, or used the old command of the guide, turn the check on again with `git config --global --unset http.sslVerify`.

## v1.4.7

### Added
- **CFS panel for Fluidd: move the card between the Fluidd cards.** Drag it by its title (with a finger, by the word *CFS*) and drop it in any column. A line shows where it will go and `Esc` cancels. The place is kept in the browser. While you use Fluidd's own layout mode, the card waits below its column.
- **CFS panel for Fluidd: keyboard.** `Tab` and `Enter` open a spool, `Esc` closes the window.

### Changed
- **CFS panel for Fluidd:** without the CFS connected it asks the printer every 10 seconds instead of every 3.

### Fixed
- **CFS panel for Fluidd:** when Moonraker or Klipper did not answer, the card kept showing the last data as if it was current. It now says *No data from the printer* and recovers by itself.

Checked in a browser with Fluidd v1.39.0 and a simulated printer, not on the printer yet.

**To get it:** update the script, run it once, close every Fluidd tab and open it again.

## v1.4.6

### Changed
- **The CFS panel and the PowerUI theme are added to Fluidd automatically.** Installing Fluidd now adds the CFS panel too. If Fluidd is already installed, the script adds the panel and the theme when they are missing, the next time it starts. The theme you use is not changed.
- **Removing the CFS panel is remembered.** It stays removed until you install it again (Customize menu, option 7). If you removed it with an older version, it is added once more.

### Fixed
- **Fluidd themes:** the script could leave the Fluidd `config.json` with permissions that the web server cannot read.

Without the CFS connected, the card stays in the dashboard and says *CFS disconnected*.

Checked in simulation with Fluidd v1.39.0, not on the printer yet.

**To get it:** update the script, run it once, close every Fluidd tab and open it again.

## v1.4.5

### Fixed
- **Power Macros, `PS_NOCFS_UNLOAD_FILAMENT`: the acceleration stayed changed.** After cutting the filament it now goes back to the values it had.
- **Moonraker Timelapse: Moonraker was not restarted.** The module changes the Moonraker configuration, but only Klipper was restarted. Both are now restarted when installing and when removing it.
- **Git Backup: Stop did not disable the service.** The automatic backups came back after a reboot. They now stay off until you resume them.
- **Fluidd updates deleted the CFS panel and the theme logos.** Updating Fluidd from its own interface empties its folder. Moonraker now keeps those files, and the script adds the panel and the themes back to Fluidd the next time it starts.
- **M600 Support:** the installer now says that the slicer needs `m600` in lowercase.

### Removed
- **Remove and Information menus:** Improved Shapers, Fans Control Macros and Useful Macros. No release of this script could install them.
- **Tools menu:** *Fix printing Gcode files from folder*. The firmware already prints from folders and the old file is not compatible with it. The options after it move up one number.

Checked in simulation with the factory configuration of the K1C (firmware 2.3.5.34), not on the printer yet.

**To get it:** update the script, run it once (it restarts Moonraker) and reapply *Power Macros* (Install menu, option 6).

## v1.4.4

### Fixed
- **M600 Support, guide: the filament change menu did not open while printing.** The firmware replaces every line of a print file that starts with `M600` by a plain `PAUSE`. Write it in lowercase in the slicer, `m600`, and the menu opens by itself (see *M600 Support* in the README).
- **M600 Support, idle timeout: the bed could stay on.** After resuming from outside the filament change menu, the idle timeout only turned off the nozzle. It now turns everything off, unless the print is still paused for the filament change.

Checked: `m600` opens the menu on a K1C with a test file that prints nothing. The idle timeout, in simulation only.

**To get it:** update the script, restart Klipper and change `M600` to `m600` in your slicer. Files sliced before keep the old `M600`.

## v1.4.3

### Fixed
- **Power Macros, adaptive purge line: the nozzle could hit it.** The line was placed 10 mm from the objects without knowing about the skirt and the prime tower, so the first layer could cross it. It is now placed outside the whole first layer, with the area that the slicer sends in `PRINT_MIN` and `PRINT_MAX`. Without that area, the classic purge line is used.

Checked with files sliced in OrcaSlicer 2.5.5 (skirt, brim, supports and prime tower) and in simulation, not on the printer yet.

**To get it:** update the script, reapply the Power Macros (`[Install] Menu → 6`), which overwrites your manual changes to `gcode_macro.cfg`, `printer_params.cfg` and `box.cfg`, and **change the start G-code of your slicer** (see *Slicer setup* in the README). Files sliced before use the classic purge line.

## v1.4.2

Checked in simulation, not on the printer yet.

### Added
- **Power Macros: three switches in Fluidd** to choose the bed mesh and the purge line of each print: `PS_MESH_ADAPTIVE`, `PS_MESH_FULL` and `PS_PURGE_ADAPTIVE`. `PS_ADAPTIVE_SETTINGS` accepts `MESH=0` (off), `1` (adaptive) and `2` (full). The choice is saved.

### Fixed
- **Power Macros, `START_PRINT`: the bed mesh is optional again.** Since `v1.4.0`, every print without the adaptive mesh ran the Creality check, which measures the whole bed when it finds a difference. With the switches off, the saved mesh is loaded and nothing is measured.

### Removed
- The choices saved by the old KAMP module in `variables.cfg`.

**To get it:** update the script and reapply the Power Macros (`[Install] Menu → 6`), which overwrites your manual changes to `gcode_macro.cfg`, `printer_params.cfg` and `box.cfg`.

## v1.4.1

Checked in simulation, not on the printer yet.

### Fixed
- **Power Macros, `START_PRINT` with a cold bed:** with a plate that needs no heat (for example `BED_TEMP=1`), `v1.4.0` could stay in the nozzle wipe forever, waiting for the bed to cool down to that temperature. Below 40 °C the wipe no longer receives the bed temperature.
- **Power Macros, `START_PRINT` with a heated bed:** it now waits until the bed is hot before the purge. Before, the first layer could start on a bed that was still heating.

**To get it:** update the script and reapply the Power Macros (`[Install] Menu → 6`), which overwrites your manual changes to `gcode_macro.cfg`, `printer_params.cfg` and `box.cfg`. If you come from `v1.3.10` or older, open the script once (`helper`) and read the notes of `v1.4.0` too.

## v1.4.0

Checked in simulation, not on the printer yet.

### Removed
- **KAMP is no longer a module.** It had its own `START_PRINT` and disabled the one of the Power Macros, so removing the modules in a different order could leave the printer with no `START_PRINT` or with two. The script removes it by itself the next time you open it and turns `START_PRINT` on again. The PrusaSlicer object macros that came with it are gone too. The Install and Remove options after 7 move up one number.

### Added
- **Power Macros: adaptive bed mesh and purge line of our own** (`PS_ADAPTIVE_MESH`, `PS_ADAPTIVE_PURGE`), based on KAMP and without its virtual pins. They are off; turn them on with `PS_ADAPTIVE_SETTINGS MESH=1 PURGE=1`.

### Fixed
- **Power Macros, `START_PRINT`:** the nozzle wipe uses the bed temperature of the print, and the CFS is only asked to load filament when it is connected.
- **Purge temperature:** with KAMP the purge line was drawn at the default 200 °C. It now uses the temperature of the filament.

**To get it:** update the script, open it once (`helper`) and reapply the Power Macros (`[Install] Menu → 6`), which overwrites your manual changes to `gcode_macro.cfg`, `printer_params.cfg` and `box.cfg`. Then delete `ADAPT_PURGE_MOD` from the start G-code of the slicer and add `BED_TEMP` to `START_PRINT` (see *Files sliced for KAMP* in the README).

## v1.3.10

Checked in simulation with the printer's own macros, not on the printer yet: do the first filament change on a small print and stay next to it.

### Fixed
- **Power Macros: `RESUME` is back.** The Creality `RESUME` was commented out and part of it had ended up inside `TUNOFFINPUTSHAPER`, so a resumed print did not restore the nozzle temperature or the extruder motor current. It is now the factory macro again, and it only moves the toolhead when there is a paused print: a second `RESUME` no longer lowers the nozzle towards the part.
- **M600 Support: `M600` during a pause** only opens the menu. Before, it saved the lowered pause temperature (180 °C) as the print temperature.

### Changed
- **M600 Support: with PowerScreen installed, `M600` no longer unloads the filament by itself.** It pauses, parks and opens the menu, and the `UNLOAD` button cuts the filament before pulling it out. Without PowerScreen it works as before.
- **Power Macros: `PS_NOCFS_LOAD_FILAMENT`** uses `EXTRUDER_TEMP` (220 °C by default) or the temperature of the paused print, instead of always 220 °C. It restores the extruder motor current, purges the same 100 mm at 5 mm/s, and turns the nozzle off at the end when no print is paused.

**To get it:** update the script and restart Klipper for the `M600` changes. For `RESUME` and `PS_NOCFS_LOAD_FILAMENT`, also reapply the Power Macros (`[Install] Menu → 6`), which overwrites your manual changes to `gcode_macro.cfg`, `printer_params.cfg` and `box.cfg`.

## v1.3.9

### Fixed
- **M600 Support: the filament change menu never opened and `RESUME` paused the print again.** Klipper reads a command name as the letters before the first digits plus those digits, and everything after them as parameters. So `_M600_PROMPT` was read as `_M600` (`Unknown command:_M600`) and `M600_RESUME` / `M600_CANCEL` were read as `M600`, which ran the whole pause again. The three macros are renamed to `_FILAMENT_CHANGE_PROMPT`, `FILAMENT_CHANGE_RESUME` and `FILAMENT_CHANGE_CANCEL`, names that Klipper reads whole. Reinstall M600 Support (`[Install] Menu → 13) Install M600 Support`) and restart Klipper to get it. PowerScreen 0.37.14 and later no longer depends on these names (its buttons use `PS_RESUME` and `PS_CANCEL`).

## v1.3.8

### Added
- **CFS panel for Fluidd: REFRESH SLOTS button.** Taking a spool out of the CFS (or putting one in) was not shown on the card until something refreshed the slots. The Creality firmware does not do it by itself either: its screen sends `BOX_INFO_REFRESH ADDR=<box> NUM=15` when you press the refresh button, and the new button sends the same command (the CFS moves the filament of each slot a little to see if a spool is there and reads its RFID tag). It needs no extra module (the macro is Creality's own, also in the Power Macros), it is disabled while printing or paused, hidden when the CFS is disconnected, and shows the error if Moonraker refuses the command. Update the panel (`[Customize & PowerScreen] Menu → 7) Install CFS Panel for Fluidd`) and reload Fluidd.

## v1.3.7

### Changed
- **Power Macros, `box.cfg`: `Tn_extrude` is now 200** (it was 100; the Creality original is 140). It is the length the extruder pushes on the first load of a print (`extrude = 200.0` in the Klipper log). It was changed because of the **distance the filament has to travel** (a longer filament path, such as a longer tube between the CFS and the printer), where a load can fail with `key835` (*extrude error, maybe it's blocked at the connections*) or `key849` (*retrude error*) without anything being blocked; on the K1C where it was tested the loads that failed with 100 worked with 200. It is not a guaranteed fix, and the first load of a print now pushes 200 mm instead of 100. Reinstall the Power Macros (`[Install] Menu → 6`) to get it; your Creality original `box.cfg` stays in the backup folder.

## v1.3.6

### Documentation
- **README screenshots:** the CFS card of Fluidd is shown with its new *CFS DIAGNOSTICS* button and an emptied slot drawn as empty, and the CFS DIAGNOSTICS window (service, log and USB auto-recovery controls, download and delete) has its own picture.

## v1.3.5

### Changed
- **CFS DIAGNOSTICS window of the Fluidd card:** the name of each row is now followed by a colon and a gap before its state (`Service:     Running`), instead of both words running together.

### Documentation
- **Double purge on color changes (OrcaSlicer):** new section in *Known issues* with the picture of the flushing volumes dialog. The CFS purges in whole rounds, so a flushing volume above about 240 mm³ makes the printer purge twice; setting 235 mm³ in every pair and disabling the automatic calculation of the flushing volumes in the Orca preferences keeps a single round.
- **Camera off and on:** the README explains the `CAMERA_OFF` / `CAMERA_ON` macros and the camera icon at the top right of PowerScreen (with a picture of it), and that the camera shares the USB hub with the CFS adapter, which is being investigated as a possible factor in the disconnections (not proven).
- **CFS Diagnostics** is described as the monitor of the work of the CFS, with its log controls in the Fluidd card.

## v1.3.4

### Fixed
- **CFS Diagnostics: stopping and starting the service right away left it running but reported as stopped.** The old process takes up to a poll interval to react to the stop signal and, when it finally did, it deleted the PID file of the new one. Now a stopping service only removes its own PID file, and `stop` waits until the process is gone. This is what the *Stop* and *Start* buttons of the new CFS DIAGNOSTICS window do.

## v1.3.3

### Added
- **CFS DIAGNOSTICS button in the CFS card of Fluidd:** opens a window to turn the diagnostics service, its log and the USB auto-recovery on and off, to download the log (and the previous one) and to delete it, without SSH. The service writes its state to `cfs_diag.status` (only when it changes) for the card to read.
- **`CFS_DIAG_LOG_ON` / `CFS_DIAG_LOG_OFF` macros (`cfs_diag.sh logging on|off`):** stop and resume writing the log while the watcher and the USB auto-recovery keep running. The setting survives a reboot.

### Fixed
- **CFS card showed an emptied slot as loaded:** the box keeps the color and material of the last spool of a slot, so a slot with no filament (`vender: none`) was drawn with a spool. It is now shown as empty; a spool without an RFID tag (`vender: unknown`) is not affected.

## v1.3.2

### Added
- **CAMERA_OFF and CAMERA_ON macros (Power Macros):** turn the camera off and on from the Fluidd *Macros* panel or the console, without SSH. `CAMERA_OFF` stops the camera service (`cam_app` and `mjpg_streamer`), so the camera stops using the USB hub it shares with the CFS adapter; `CAMERA_ON` starts it again (the same as `RELOAD_CAMERA`). There are no timelapse photos while the camera is off. PowerScreen uses them: tap the camera icon of its title bar to switch the camera. Install the Power Macros again (Install menu, option 6) to get them.

## v1.3.1

### Changed
- **Customize & PowerScreen menu:** the options are now grouped in pairs. *Install CFS Panel for Fluidd* and *Remove CFS Panel for Fluidd* (options 7 and 8) have their own group, apart from the Creality Dynamic Logos and the PowerUI Theme (options 5 and 6). The menu screenshots of the README are the ones of this version.

## v1.3.0

### Added
- **CFS Panel for Fluidd (Customize menu, options 7 and 8):** a card in the Fluidd dashboard, with the look of Fluidd's own cards, that shows the four slots of the CFS (a spool in the real color, the material, the remaining filament and the loaded slot) and the humidity and temperature of the box. Click a spool to change its material and color: it sends the same two commands as the Creality interface and PowerScreen (`BOX_MODIFY_TN_DATA`), checks that the CFS reports the change and refuses to edit while printing. The card can be undocked into a floating card that is dragged anywhere, and docked again; its mode, position and collapsed state are kept in the browser. It talks to Moonraker only, so it does not need the Creality web server. It is added with one script tag in Fluidd's `index.html`, and the module also updates the revision of that page in Fluidd's service worker (`sw.js`) so that the browsers load it; if a Fluidd update replaces those files, the script puts the card back the next time it starts.
- **CFS Custom Filaments (Install menu, option 21):** most spools have no RFID tag, so the CFS does not know what they are. This module adds filaments of your own to the material database of the K1C (brand, name, material, temperatures and color, with the ids `90001` to `99999`), from the **New filament** button in the editor of a spool of the CFS card, or with the macros `CFS_ADD_MATERIAL`, `CFS_REMOVE_MATERIAL` and `CFS_LIST_MATERIALS`. PowerScreen and the card show them (PowerScreen after it restarts). The first time, a copy of the original `material_database.json` and `material_option.json` is kept in `/usr/data/backup-cfs-materials`; your list is kept in the config folder and put back the next time the script starts if a firmware update restores the original database. It requires *Klipper Gcode Shell Command*; removing the module keeps your filaments.

### Changed
- The *Diagnostics* section of the Install, Remove and Information menus is now called *CFS*, because it also holds CFS Custom Filaments.
- *Klipper Gcode Shell Command* cannot be removed while CFS Custom Filaments is installed.

## v1.2.0

### Added
- **CFS Diagnostics with USB auto-recovery (Install menu, option 20) - BETA:** the random disconnection of the CFS is a **critical fault of the printer with the CFS**: the box shows as disconnected, the print can fail and sometimes only unplugging the USB cable brings it back. This module was created to record it and to recover from it automatically, and it is in **beta**: the recovery is proven by hand and in simulation, and it still has to be confirmed on real drops. It is a service that logs each CFS box disconnection with its probable cause and, when the box stays disconnected for 20 seconds while the USB adapter is present and the printer is not printing, resets the USB adapter by software (max 3 attempts per event, 60 seconds apart, 6 per hour). The cause behind the drops is the USB-serial adapter (the hub disabling its port, or its read channel stalling) and the Creality firmware does not recover from it. Macros: `CFS_DIAG_STATUS`, `CFS_DIAG_SUMMARY`, `CFS_DIAG_SNAPSHOT`, `CFS_DIAG_CLEAN`, `CFS_DIAG_AUTORECOVER_ON`, `CFS_DIAG_AUTORECOVER_OFF`, `CFS_DIAG_ENABLE`, `CFS_DIAG_DISABLE`. It requires *Klipper Gcode Shell Command*; the install starts the service and turns the auto-recovery on, and the removal turns it off and keeps the log.

### Changed
- **Power Macros, CFS purge:** `box.cfg` now purges 100 mm once per color change (`box_first_clean_length`, `box_need_clean_length`, `box_need_clean_length_max` and every `Tn_extrude` at 100) instead of 140 mm twice. Reapply *Power Macros* from the Install menu to get it.
- **Bed Coordinates Fix, nozzle wipe:** the wipe on the brush is now 25 mm long (X 59 to X 84) at 70 mm/s (`clr_noz_len_x` 25, `clr_xy_quick_spd` 70). It is applied on the next run of the script, also on printers that already had the fix; the original speed is backed up.

## v1.1.9

### Fixed
- **PowerScreen removal message:** removing PowerScreen from the menu showed the same warning as installing it ("the following will be disabled"). It now shows its own message: what is restored (the Creality screen and its services: Creality Cloud, Creality Print LAN connection and OTA firmware updates) and what is removed (PowerScreen, its configuration and its Moonraker Update Manager entry).

## v1.1.8

### Changed
- **Boot animation:** the final "LOADING..." no longer lasts as long: its dots cycle twice instead of six times, so the whole animation goes from about 11.5 to about 7 seconds. It is applied once on the next run of the script, also on printers that already had the previous animation.

## v1.1.7

### Changed
- **PowerUI Theme for Fluidd:** the theme is now called **PowerUI** (it was "Power Script" in 1.1.6; the old preset is replaced). The logo watermark now uses Fluidd's own *background logo* setting, which draws the logo of the selected theme over the page, as the Creality theme does. The `custom.css` file in the `.theme` folder is no longer used or created, so the theme no longer depends on that folder. Reinstall it from *Customize & PowerScreen* option 6 to turn the background logo on.

## v1.1.6

### Added
- **Power Script Theme for Fluidd:** new Fluidd theme with the Power Script logo, the Power Script green and a faint logo watermark over the page background (`custom.css` in the `.theme` folder of the Klipper configuration). It is applied and selected by default every time Fluidd is installed from the script, and it can be installed or reapplied from *Customize & PowerScreen* → option 6. The Creality theme and the other Fluidd themes are kept, and the theme is added back after a Fluidd update that replaces `config.json`.

## v1.1.5

### Changed
- **Boot animation:** new Power Script boot animation. A lightning bolt strikes the Creality logo, the Power Script logo flashes in, "POWER" assembles, the bolt glows twice, "SCRIPT" is typed and "LOADING..." with its cycling dots moves to the top right. It is applied once on the next run of the script, also on printers that already had the previous animation (the original Creality one stays backed up).
- **README:** new Power Script logo in the title and a boot animation preview before the screenshots.

## v1.1.4

### Changed
- **Power Macros:** the last Spanish texts in the configuration are now in English: the inherited comments of `gcode_macro.cfg` and the value comments of `box.cfg`. No behavior change; reapply *Power Macros* from the Install menu to get them.

## v1.1.3

### Changed
- **Power Macros:** the descriptions and the internal comments of the manual filament macros (`PS_NOCFS_UNLOAD_FILAMENT`, `PS_NOCFS_LOAD_FILAMENT`, `PS_NOCFS_CLEAN_BRUSH`) are now in English. No behavior change.

## v1.1.2

### Changed
- **Power Macros:** the alert messages of the manual filament macros are now in English (`The printer must be homed before loading filament.` and `PS_NOCFS_CLEAN_BRUSH: The toolhead must be at X148.5 Y225.`). Reapply *Power Macros* from the Install menu to get them.

## v1.1.1

### Fixed
- **Power Macros:** the manual filament macros could not be called from the console (`Unknown command: K1`), because Klipper reads a letter followed by a digit at the start of a name as a G-code command. They are now `PS_NOCFS_UNLOAD_FILAMENT`, `PS_NOCFS_LOAD_FILAMENT` and `PS_NOCFS_CLEAN_BRUSH`. Reapply *Power Macros* from the Install menu to get the new names.

## v1.1.0

### Added
- **Reapply installed modules:** *Power Macros* (Install 6), *Bed Coordinates Fix* (Install 7) and *Creality Dynamic Logos for Fluidd* (Customize 5) now offer to **reapply** when they are already installed, instead of just saying "already installed". Useful to refresh the configuration after a script update without uninstalling.

## v1.0.9

### Fixed
- **KAMP:** the bed mesh type (adaptive, full or none) and the purge line type (adaptive or classic) are now saved and restored when Klipper starts. Before, they went back to *adaptive* on every restart. The choice is stored in `variables.cfg`, the same file Save Z-Offset uses. Until you choose something, the defaults stay adaptive.

## v1.0.8

### Changed
- **Fluidd theme:** a single theme called **Creality**, with the Creality logo in the Creality green (`#8EB631`). The *Creality V1* theme and its logo are gone. Existing installations are migrated on startup, and the theme is added back if a Fluidd update removes it.

## v1.0.7

### Changed
- The Creality V2 Fluidd theme uses the Creality green (`#8EB631`, measured on the official Creality boot image) instead of blue, in the theme preset and in the selected theme.

## v1.0.6

### Changed
- **Bed Coordinates Fix:** `clr_noz_start_y` is set to a single `223` (the firmware only used the first value of `223#205#210#223`), and the bed mesh is `mesh_min: 1,1` and `mesh_max: 220,215` (Y stops at 215 because the toolhead collides at 220).
- README: explains the bed leveling change.

## v1.0.5

### Fixed
- **Creality Dynamic Logos for Fluidd:** the themes are merged into the existing Fluidd `config.json` instead of replacing it (a Fluidd update no longer removes them), and the Creality theme is selected automatically through the Moonraker database.
- The Klipper/Moonraker check of the PowerScreen install option used the system `curl`, which does not accept `-s` on the K1C. It now uses the script's `curl`.

## v1.0.4

### Added
- **Bed Coordinates Fix:** sets the bed mesh area (`mesh_min: 1,1`, `mesh_max: 220,220`) so the mesh covers the whole bed. Existing installations receive it on startup.

## v1.0.3

### Added
- **Bed Coordinates Fix:** corrects the nozzle wipe position on the brush (`clr_noz_start_x: 59`, `clr_noz_len_x: 36`, from X 59 to X 95). Removing the fix restores `printer.cfg` exactly.

## v1.0.2

### Changed
- **Bed Coordinates Fix** is its own option (Install/Remove 7), independent from **Power Macros** (6). Installations from v1.0.x are migrated automatically.
- The Customize menu is now **Customize & PowerScreen**. Install and Remove have 19 entries.

## v1.0.1

### Added
- Power Macros & Bed Coordinates Fix in the Install and Remove menus. It also sets `gcode_position_max: 220` in `[stepper_y]`.
- Startup migrations: fix the Moonraker update manager warning (`not permitted to restart service CFS-Power-Script`).

### Changed
- Module description boxes aligned with the menu frame, typo fixes, the System menu removed, the main menu title names the K1C.
- PowerScreen removal recommends restarting the printer.

## v1.0.0

First release of the CFS Power Script for the Creality K1C with the CFS firmware.

- PowerScreen install and remove (stable or nightly).
- Power Macros & Bed Coordinates Fix: Y axis coordinates and the Power Script macros.
- M600 Support that keeps the CFS `RESUME` and opens the PowerScreen filament change menu.
- Camera Support and a custom boot animation.
- Removed the modules that duplicated PowerScreen or did not fit the K1C.
