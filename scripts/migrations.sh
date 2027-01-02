#!/bin/sh

set -e

# Fixes configuration written by older versions of the script. Every migration
# is idempotent and runs each time the script starts.

# Moonraker asks for permission to restart the "CFS-Power-Script" service unless
# its update_manager entry says it is not a system service.
function migrate_update_manager_entry(){
  [ -f "$MOONRAKER_CFG" ] || return 0
  grep -q "^\[update_manager CFS-Power-Script\]" "$MOONRAKER_CFG" || return 0
  if awk '/^\[/ { in_section = ($0 == "[update_manager CFS-Power-Script]") }
          in_section && /^is_system_service[ \t]*:/ { found = 1 }
          END { exit !found }' "$MOONRAKER_CFG"; then
    return 0
  fi
  echo -e "${white}Info: Fixing the CFS Power Script entry in moonraker.conf file..."
  awk '{ print }
       /^\[update_manager CFS-Power-Script\]/ { print "is_system_service: False" }' "$MOONRAKER_CFG" > "${MOONRAKER_CFG}.tmp"
  mv "${MOONRAKER_CFG}.tmp" "$MOONRAKER_CFG"
  if [ -d "$MOONRAKER_FOLDER" ]; then
    echo -e "Info: Restarting Moonraker service..."
    stop_moonraker
    start_moonraker
  fi
}

# A Fluidd update from Moonraker empties the Fluidd folder. Keep the files of the CFS panel and of the
# themes: with them, the migrations below know what was installed and add it back to Fluidd.
function migrate_fluidd_persistent_files(){
  [ -f "$MOONRAKER_CFG" ] || return 0
  grep -q "^\[update_manager fluidd\]" "$MOONRAKER_CFG" || return 0
  if awk '/^\[/ { in_section = ($0 ~ /^\[update_manager fluidd\]/) }
          in_section && /^persistent_files[ \t]*:/ { found = 1 }
          END { exit !found }' "$MOONRAKER_CFG"; then
    return 0
  fi
  echo -e "${white}Info: Keeping the CFS panel and the themes when Fluidd is updated..."
  awk '{ print }
       /^\[update_manager fluidd\]/ {
         print "persistent_files:"
         print "  power-cfs-panel.js"
         print "  logo_power_script.svg"
         print "  logo_creality_v2.svg"
       }' "$MOONRAKER_CFG" > "${MOONRAKER_CFG}.tmp"
  mv "${MOONRAKER_CFG}.tmp" "$MOONRAKER_CFG"
  if [ -d "$MOONRAKER_FOLDER" ]; then
    echo -e "Info: Restarting Moonraker service..."
    stop_moonraker
    start_moonraker
  fi
}

# Updating Moonraker from Fluidd asks for Python packages that the K1C cannot build, and Moonraker may not
# start again. Keep the version that is installed, unless the user already pinned one.
function migrate_moonraker_pin(){
  [ -f "$MOONRAKER_CFG" ] || return 0
  if awk '/^\[/ { in_section = ($0 ~ /^\[update_manager moonraker\]/) }
          in_section && /^pinned_commit[ \t]*:/ { found = 1 }
          END { exit !found }' "$MOONRAKER_CFG"; then
    return 0
  fi
  local commit
  commit=$(git --git-dir="$MOONRAKER_FOLDER/moonraker/.git" rev-parse HEAD 2>/dev/null) || return 0
  echo -e "${white}Info: Keeping Moonraker at the installed version..."
  if ! grep -q "^\[update_manager moonraker\]" "$MOONRAKER_CFG"; then
    printf '\n[update_manager moonraker]\n' >> "$MOONRAKER_CFG"
  fi
  sed -i "s/^\[update_manager moonraker\].*/&\npinned_commit: ${commit}/" "$MOONRAKER_CFG"
  echo -e "Info: Restarting Moonraker service..."
  stop_moonraker
  start_moonraker
}

# Version 1.0.1 installed the Y axis fix together with the Power Macros and kept
# the original printer.cfg in the Power Macros backup. Move what the Bed
# Coordinates Fix needs to its own backup folder.
function migrate_split_power_config(){
  local old="$POWER_CONFIG_BACKUP_FOLDER/printer.cfg"
  [ -f "$old" ] || return 0
  if [ ! -f "$BED_FIX_BACKUP_FOLDER/stepper_y.orig" ]; then
    mkdir -p "$BED_FIX_BACKUP_FOLDER"
    cp -p "$old" "$BED_FIX_BACKUP_FOLDER/printer.cfg.orig"
    awk -v keys="^(${BED_FIX_KEYS})[ \t]*:" '
      /^\[/ { in_y = ($0 ~ /^\[stepper_y\]/) }
      in_y && $0 ~ keys { print }' "$old" > "$BED_FIX_BACKUP_FOLDER/stepper_y.orig"
  fi
  rm -f "$old"
}

# Versions before 1.0.1 left gcode_position_max of [stepper_y] as set by the
# firmware. Correct it on printers where the Bed Coordinates Fix is
# already installed.
function migrate_stepper_y_gcode_max(){
  [ -f "$BED_FIX_BACKUP_FOLDER/stepper_y.orig" ] || return 0
  [ -f "$PRINTER_CFG" ] || return 0
  if awk '/^\[/ { in_y = ($0 ~ /^\[stepper_y\]/) }
          in_y && /^gcode_position_max[ \t]*:[ \t]*220[ \t]*$/ { ok = 1 }
          END { exit !ok }' "$PRINTER_CFG"; then
    return 0
  fi
  echo -e "${white}Info: Correcting gcode_position_max in [stepper_y]..."
  patch_stepper_y
  echo -e "Info: Restarting Klipper service..."
  restart_klipper
}

# Version 1.0.3 also sets the nozzle wipe position on the brush (Y start added in
# 1.0.6). Apply it on printers where the Bed Coordinates Fix is already installed.
function migrate_bed_fix_wipe(){
  [ -f "$BED_FIX_BACKUP_FOLDER/stepper_y.orig" ] || return 0
  [ -f "$PRINTER_CFG" ] || return 0
  if [ ! -f "$BED_FIX_BACKUP_FOLDER/prtouch.orig" ]; then
    if [ -f "$BED_FIX_BACKUP_FOLDER/printer.cfg.orig" ]; then
      extract_bed_fix_original "$BED_FIX_BACKUP_FOLDER/printer.cfg.orig"
    else
      extract_bed_fix_original "$PRINTER_CFG"
    fi
  fi
  # Backups written before the Y start was managed do not have its original value.
  if ! grep -q "^clr_noz_start_y" "$BED_FIX_BACKUP_FOLDER/prtouch.orig"; then
    local source="$PRINTER_CFG"
    [ -f "$BED_FIX_BACKUP_FOLDER/printer.cfg.orig" ] && source="$BED_FIX_BACKUP_FOLDER/printer.cfg.orig"
    awk '/^\[/ { in_p = ($0 ~ /^\[prtouch_v[0-9]+\]/) }
         in_p && /^clr_noz_start_y[ \t]*:/ { print }' "$source" >> "$BED_FIX_BACKUP_FOLDER/prtouch.orig"
  fi
  # Backups written before the wipe speed was managed do not have its original value.
  if ! grep -q "^clr_xy_quick_spd" "$BED_FIX_BACKUP_FOLDER/prtouch.orig"; then
    local spd_source="$PRINTER_CFG"
    [ -f "$BED_FIX_BACKUP_FOLDER/printer.cfg.orig" ] && spd_source="$BED_FIX_BACKUP_FOLDER/printer.cfg.orig"
    awk '/^\[/ { in_p = ($0 ~ /^\[prtouch_v[0-9]+\]/) }
         in_p && /^clr_xy_quick_spd[ \t]*:/ { print }' "$spd_source" >> "$BED_FIX_BACKUP_FOLDER/prtouch.orig"
  fi
  if awk -v x="$BED_FIX_WIPE_X" -v y="$BED_FIX_WIPE_Y" -v len="$BED_FIX_WIPE_LEN_X" -v spd="$BED_FIX_WIPE_SPEED" '
       /^\[/ { in_p = ($0 ~ /^\[prtouch_v[0-9]+\]/) }
       in_p && $0 ~ ("^clr_noz_start_x[ \t]*:[ \t]*" x "[ \t]*$") { a = 1 }
       in_p && $0 ~ ("^clr_noz_start_y[ \t]*:[ \t]*" y "[ \t]*$") { c = 1 }
       in_p && $0 ~ ("^clr_noz_len_x[ \t]*:[ \t]*" len "[ \t]*$") { b = 1 }
       in_p && /^clr_xy_quick_spd[ \t]*:/ { has_spd = 1 }
       in_p && $0 ~ ("^clr_xy_quick_spd[ \t]*:[ \t]*" spd "[ \t]*$") { d = 1 }
       END { exit !(a && b && c && (d || !has_spd)) }' "$PRINTER_CFG"; then
    return 0
  fi
  echo -e "${white}Info: Applying the nozzle wipe position of the Bed Coordinates Fix..."
  patch_nozzle_wipe
  echo -e "Info: Restarting Klipper service..."
  restart_klipper
}

# Version 1.0.4 sets the bed mesh area (mesh_max changed in 1.0.6). Apply it on printers where the Bed
# Coordinates Fix is already installed.
function migrate_bed_fix_mesh(){
  [ -f "$BED_FIX_BACKUP_FOLDER/stepper_y.orig" ] || return 0
  [ -f "$PRINTER_CFG" ] || return 0
  if [ ! -f "$BED_FIX_BACKUP_FOLDER/bed_mesh.orig" ]; then
    if [ -f "$BED_FIX_BACKUP_FOLDER/printer.cfg.orig" ]; then
      extract_bed_fix_original "$BED_FIX_BACKUP_FOLDER/printer.cfg.orig"
    else
      extract_bed_fix_original "$PRINTER_CFG"
    fi
  fi
  if awk -v min="$BED_FIX_MESH_MIN" -v max="$BED_FIX_MESH_MAX" '
       /^\[/ { in_m = ($0 ~ /^\[bed_mesh\]/) }
       in_m && $0 ~ ("^mesh_min[ \t]*:[ \t]*" min "[ \t]*$") { a = 1 }
       in_m && $0 ~ ("^mesh_max[ \t]*:[ \t]*" max "[ \t]*$") { b = 1 }
       END { exit !(a && b) }' "$PRINTER_CFG"; then
    return 0
  fi
  echo -e "${white}Info: Applying the bed mesh area of the Bed Coordinates Fix..."
  patch_bed_mesh
  echo -e "Info: Restarting Klipper service..."
  restart_klipper
}

# The PowerUI theme is the first of the Fluidd list. Add it again when it is not: Fluidd was installed
# before the theme existed, or an update replaced config.json. It is also the default theme: it is
# selected when nobody has chosen one, and the theme that the user chose is never changed.
function migrate_fluidd_power_theme(){
  [ -f "$FLUIDD_FOLDER/config.json" ] || return 0
  [ -f "$FLUIDD_THEME_LOGO_FILE" ] || copy_power_script_theme_files
  if ! jq -e '.themePresets[0].name == "PowerUI"' "$FLUIDD_FOLDER/config.json" > /dev/null 2>&1; then
    echo -e "${white}Info: Adding the PowerUI theme to the Fluidd config.json file..."
    add_power_script_theme_preset || true
  fi
  if fluidd_theme_not_chosen; then
    echo -e "${white}Info: Selecting the PowerUI theme in Fluidd..."
    select_power_script_theme || true
  fi
}

# The CFS panel is part of Fluidd unless the user removed it. Add it when it is missing, refresh it
# when this version of the script brings a newer one, and add the tag back after a Fluidd update
# replaces index.html.
function migrate_fluidd_cfs_panel(){
  [ -f "$FLUIDD_FOLDER/index.html" ] || return 0
  if [ ! -f "$FLUIDD_CFS_PANEL_FILE" ] && [ -f "$FLUIDD_CFS_PANEL_REMOVED" ]; then
    return 0
  fi
  if [ -f "$FLUIDD_CFS_PANEL_URL" ] && ! cmp -s "$FLUIDD_CFS_PANEL_URL" "$FLUIDD_CFS_PANEL_FILE"; then
    echo -e "${white}Info: Copying the CFS panel for Fluidd..."
    cp "$FLUIDD_CFS_PANEL_URL" "$FLUIDD_CFS_PANEL_FILE"
    chmod 644 "$FLUIDD_CFS_PANEL_FILE"
  fi
  if ! grep -q "POWER_CFS_PANEL_START" "$FLUIDD_FOLDER/index.html"; then
    echo -e "${white}Info: Adding the CFS panel to the Fluidd page..."
    add_cfs_panel_tag || true
  fi
}

# A firmware update restores the original material database and the custom filaments disappear.
# Put them back from the list kept in the config folder.
function migrate_cfs_custom_filaments(){
  [ -f "$CFS_MATERIALS_FILE" ] || return 0
  [ -f "$CFS_CUSTOM_MATERIALS_FILE" ] || return 0
  sh "$CFS_MATERIALS_SCRIPT" reapply || true
}

# Enables START_PRINT again in a gcode_macro.cfg where the KAMP module commented it out.
function enable_start_print(){
  [ -f "$1" ] || return 0
  grep -q "^\[gcode_macro START_PRINT\]" "$1" && return 0
  grep -q "^#\[gcode_macro START_PRINT\]" "$1" || return 0
  sed -i -e 's/^#\[gcode_macro START_PRINT\]/[gcode_macro START_PRINT]/' \
         -e '/^\[gcode_macro START_PRINT\]/,/^\s*$/ s/^\(\s*\)#/\1/' "$1"
}

# KAMP is no longer a module: the Power Macros have a single START_PRINT. Remove it from the
# printers that have it. files/kamp and files/klipper-virtual-pins stay in the repository because
# those printers link to them until this runs.
function migrate_remove_kamp(){
  [ -f "$PRINTER_CFG" ] || return 0
  # This backup can keep START_PRINT disabled even when KAMP was already removed.
  enable_start_print "$POWER_CONFIG_BACKUP_FOLDER/gcode_macro.cfg"
  if [ ! -d "$KAMP_FOLDER" ] && ! grep -q "^\[include Helper-Script/KAMP/" "$PRINTER_CFG"; then
    return 0
  fi
  echo -e "${white}Info: Removing KAMP, START_PRINT of gcode_macro.cfg is used again..."
  enable_start_print "$MACROS_CFG"
  sed -i -e '/^\[include Helper-Script\/KAMP\//d' -e '/^\[virtual_pins\]/d' "$PRINTER_CFG"
  rm -rf "$KAMP_FOLDER"
  rm -f "$VIRTUAL_PINS_FILE" "${VIRTUAL_PINS_FILE}c"
  echo -e "Info: Restarting Klipper service..."
  restart_klipper
}

# Klipper looks for the CFS only while it is plugged in, unless the user removed the module. It is also
# linked again when a firmware update deletes it: Klipper does not start without it.
function migrate_cfs_search(){
  [ ! -f "$CFS_SEARCH_REMOVED" ] || return 0
  cfs_search_supported || return 0
  if [ -f "$CFS_SEARCH_MODULE_FILE" ] && [ -f "$CFS_SEARCH_FILE" ] && \
     grep -q "^\[include Helper-Script/cfs-search\.cfg\]" "$PRINTER_CFG"; then
    # The module is a link, so an update of the script changes it: Klipper has to load it again, once.
    if ! grep -qx "$(file_md5 "$CFS_SEARCH_MODULE_URL")" "$POWER_FILES_OFFERED" 2>/dev/null; then
      echo -e "${white}Info: Updating CFS Search Pause..."
      mkdir -p "$HS_BACKUP_FOLDER"
      power_file_offered "$CFS_SEARCH_MODULE_URL"
      POWER_FILES_UPDATED="1"
      echo -e "Info: Restarting Klipper service..."
      restart_klipper
    fi
    return 0
  fi
  echo -e "${white}Info: Installing CFS Search Pause..."
  apply_cfs_search
}

# The Power Macros are copies, so an update of the script does not change them. Replace the ones that
# are equal to any published version: files/power-config/published.md5 has the md5 of all of them, and
# every release that changes one of these files adds its md5 there. A file that the user edited is never
# changed: the new version is left next to it, once. gcode_macro.cfg, adaptive-print.cfg and
# ps_switches.py need each other, so when one of them was edited the three stay as they are.
function migrate_power_files(){
  POWER_FILES_UPDATED=""
  POWER_FILES_EDITED=""
  express_has_macros || return 0
  local pair src dst keep="" edited
  for dst in "$MACROS_CFG" "$ADAPTIVE_PRINT_FILE" "$PS_SWITCHES_FILE"; do
    if [ -f "$dst" ] && ! power_file_published "$dst"; then keep="1"; fi
  done
  for pair in $(power_files); do
    src="${pair%%|*}"
    dst="${pair#*|}"
    case "$dst" in
      "$MACROS_CFG"|"$ADAPTIVE_PRINT_FILE"|"$PS_SWITCHES_FILE") edited="$keep";;
      *) edited=""; if [ -f "$dst" ] && ! power_file_published "$dst"; then edited="1"; fi;;
    esac
    if cmp -s "$src" "$dst"; then
      power_file_offered "$src"
    elif [ -z "$edited" ]; then
      echo -e "${white}Info: Updating $(basename "$dst")..."
      mkdir -p "$(dirname "$dst")"
      cp "$src" "$dst"
      power_file_offered "$src"
      POWER_FILES_UPDATED="1"
    elif [ -f "$dst" ] && ! grep -qx "$(file_md5 "$src")" "$POWER_FILES_OFFERED" 2>/dev/null; then
      cp "$src" "$dst.new"
      power_file_offered "$src"
      POWER_FILES_EDITED="$POWER_FILES_EDITED $dst"
    fi
  done
  [ -n "$POWER_FILES_UPDATED" ] || return 0
  if [ -z "$keep" ]; then
    ensure_printer_include "Helper-Script/adaptive-print.cfg"
  fi
  echo -e "Info: Restarting Klipper service..."
  restart_klipper
}

# The service is a copy, so an update of the script does not change it. The one of older versions could
# leave Moonraker stopped after a restart.
function migrate_moonraker_service(){
  [ -f "$INITD_FOLDER"/S56moonraker_service ] || return 0
  cmp -s "$MOONRAKER_SERVICE_URL" "$INITD_FOLDER"/S56moonraker_service && return 0
  echo -e "${white}Info: Updating the Moonraker service..."
  cp "$MOONRAKER_SERVICE_URL" "$INITD_FOLDER"/S56moonraker_service
  chmod +x "$INITD_FOLDER"/S56moonraker_service
}

function run_migrations(){
  migrate_moonraker_service
  migrate_update_manager_entry
  migrate_fluidd_persistent_files
  migrate_moonraker_pin
  migrate_remove_kamp
  migrate_split_power_config
  migrate_stepper_y_gcode_max
  migrate_bed_fix_wipe
  migrate_bed_fix_mesh
  migrate_fluidd_power_theme
  migrate_fluidd_cfs_panel
  migrate_cfs_custom_filaments
  migrate_power_files
  migrate_cfs_search
}
