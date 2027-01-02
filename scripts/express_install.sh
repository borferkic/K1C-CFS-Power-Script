#!/bin/sh

set -e

# Install everything: the whole package with one answer, in the order the modules need. It uses the
# same install functions as the menus. With EXPRESS=1 they do not ask and they leave the Klipper
# restart to the end. What is already installed is skipped, so running it again continues.

EXPRESS_NAMES="Web control|Macros and bed|CFS tools|Restart and check|PowerScreen"
EXPRESS_REMOVE_NAMES="Creality screen|Extras|CFS tools|Macros and bed|Restart and check|Web control"

function express_title(){
  clear
  echo
  echo -e " ${yellow}⚡ POWER SCRIPT${white}  for the Creality K1C"
  echo
}

# Each check is true when its module is completely installed.
function express_has_moonraker(){ [ -e "$SYSTEMCTL_FILE" ] && [ -f "$MOONRAKER_CFG" ]; }
function express_has_fluidd(){ [ -f "$FLUIDD_FOLDER/config.json" ] && grep -q "^\[update_manager fluidd\]" "$MOONRAKER_CFG"; }
function express_has_shell(){ [ -e "$KLIPPER_SHELL_FILE" ]; }
function express_has_macros(){
  [ -f "$POWER_CONFIG_BACKUP_FOLDER/gcode_macro.cfg" ] && ! cmp -s "$POWER_CONFIG_BACKUP_FOLDER/gcode_macro.cfg" "$MACROS_CFG"
}
function express_has_bed_fix(){ [ -f "$BED_FIX_BACKUP_FOLDER/stepper_y.orig" ]; }
function express_has_m600(){ [ -e "$M600_SUPPORT_FILE" ] && grep -q "include Helper-Script/M600-support" "$PRINTER_CFG"; }
function express_has_cfs_diag(){ [ -e "$CFS_DIAG_FILE" ] && grep -q "include Helper-Script/cfs-diag" "$PRINTER_CFG"; }
function express_has_filaments(){ [ -e "$CFS_MATERIALS_FILE" ] && grep -q "include Helper-Script/cfs-materials" "$PRINTER_CFG"; }
function express_has_powerscreen(){ [ -f "$INITD_FOLDER/S99powerscreen" ]; }

# Installs one module unless it is there. With "set -e", the last check stops the step when it fails.
function express_module(){
  echo "=== $1"
  if $3; then
    echo "Already installed"
    return
  fi
  $2
  $3
}

function express_wait_klipper(){
  local state="" i=0
  # Without Moonraker there is no answer: start it if it was stopped
  "$CURL" -s localhost:7125/server/info > /dev/null || start_moonraker
  while [ $i -lt 24 ]; do
    sleep 5
    state=$("$CURL" -s localhost:7125/server/info | jq -r .result.klippy_state) || state=""
    echo "Klipper: ${state:-no answer}"
    [ "$state" = "ready" ] && return 0
    i=$((i + 1))
  done
  return 1
}

function express_step_1(){
  express_module "Moonraker and Nginx" install_moonraker_nginx express_has_moonraker
  express_module "Fluidd" install_fluidd express_has_fluidd
}

function express_step_2(){
  express_module "Klipper Gcode Shell Command" install_gcode_shell_command express_has_shell
  express_module "Power Macros" install_power_macros express_has_macros
  express_module "Bed Coordinates Fix" install_bed_coordinates_fix express_has_bed_fix
  express_module "M600 Support" install_m600_support express_has_m600
}

function express_step_3(){
  express_module "CFS Diagnostics" install_cfs_diag express_has_cfs_diag
  # A firmware without CFS support does not have the material database.
  if [ -f "$CFS_MATERIAL_DB_FILE" ]; then
    express_module "CFS Custom Filaments" install_cfs_custom_filaments express_has_filaments
  fi
  # These two come with the script: "Remove everything" took them out.
  if [ -f "$EXPRESS_REMOVED" ]; then
    rm -f "$CFS_SEARCH_REMOVED" "$BOOT_ANIMATION_MARKER"
    install_boot_animation
    migrate_cfs_search
    rm -f "$EXPRESS_REMOVED"
  fi
}

function express_step_4(){
  EXPRESS=""
  restart_klipper
  express_wait_klipper
}

function express_step_5(){
  express_module "PowerScreen" install_powerscreen express_has_powerscreen
}

# Remove everything: the same functions of the Remove menu, in the opposite order.

# Modules that are not part of the package, as "name|function|file". Entware is the last one because
# others need it.
function express_extras(){
  cat <<EOF
Moonraker Timelapse|remove_moonraker_timelapse|$TIMELAPSE_FILE
Camera Support|remove_camera_support|$CAMERA_SETTINGS_FILE
USB camera|remove_camera_support|$USB_CAMERA_FILE
OctoEverywhere|express_remove_octoeverywhere|$OCTOEVERYWHERE_FOLDER
Moonraker Obico|remove_moonraker_obico|$MOONRAKER_OBICO_FOLDER
Mobileraker Companion|express_remove_mobileraker|$MOBILERAKER_COMPANION_FOLDER
Save Z-Offset Macros|remove_save_zoffset_macros|$SAVE_ZOFFSET_FILE
Screws Tilt Adjust Support|remove_screws_tilt_adjust|$SCREWS_ADJUST_FILE
Mainsail|remove_mainsail|$MAINSAIL_FOLDER
Buzzer Support|remove_buzzer_support|$BUZZER_FILE
Nozzle Cleaning Fan Control|remove_nozzle_cleaning_fan_control|$NOZZLE_CLEANING_FOLDER
Git Backup|remove_git_backup|$GIT_BACKUP_FILE
Entware|remove_entware|$ENTWARE_FILE
EOF
}

function express_extras_installed(){
  express_extras | while IFS='|' read -r name action file; do
    if [ -e "$file" ]; then echo "$name"; fi
  done
}

# The uninstallers of these two ask again. When they fail, take out at least the service and the folder.
function express_remove_octoeverywhere(){
  echo y | remove_octoeverywhere || true
  rm -f "$INITD_FOLDER"/S*octoeverywhere*
  rm -rf "$OCTOEVERYWHERE_FOLDER"
}
function express_remove_mobileraker(){
  echo y | remove_mobileraker_companion || true
  rm -f "$INITD_FOLDER"/S*mobileraker*
  rm -rf "$MOBILERAKER_COMPANION_FOLDER"
}

# Removes one module if it is there. $1 is the name, $2 the function and $3 a file or folder of it.
function express_take_out(){
  if [ ! -e "$3" ] && [ ! -L "$3" ]; then
    return 0
  fi
  echo "=== $1"
  $2
  if [ -e "$3" ] || [ -L "$3" ]; then
    echo "It is still there: $3"
    return 1
  fi
}

function express_remove_step_1(){
  mkdir -p "$HS_BACKUP_FOLDER"
  touch "$EXPRESS_REMOVED"
  express_take_out "PowerScreen" remove_powerscreen "$POWERSCREEN_FOLDER"
  if [ ! -f "$CREALITY_WEB_FILE" ] && [ -f "$CREALITY_WEB_FILE.disabled" ]; then
    echo "=== Creality Web Interface"
    restore_creality_web_interface
  fi
  restore_boot_animation
}

function express_remove_step_2(){
  local name action file
  while IFS='|' read -r name action file <&3; do
    express_take_out "$name" "$action" "$file"
  done 3<<EOF
$(express_extras)
EOF
}

function express_remove_step_3(){
  express_take_out "CFS Search Pause" remove_cfs_search "$CFS_SEARCH_FILE"
  express_take_out "CFS Custom Filaments" remove_cfs_custom_filaments "$CFS_MATERIALS_FILE"
  express_take_out "CFS Diagnostics" remove_cfs_diag "$CFS_DIAG_FILE"
}

function express_remove_step_4(){
  # The macros go back to the originals: keep the ones that were in use.
  if [ -f "$POWER_CONFIG_BACKUP_FOLDER/gcode_macro.cfg" ]; then
    tar czf "$HS_BACKUP_FOLDER/config-before-removal-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$PRINTER_DATA_FOLDER" config
  fi
  express_take_out "M600 Support" remove_m600_support "$M600_SUPPORT_FILE"
  express_take_out "Bed Coordinates Fix" remove_bed_coordinates_fix "$BED_FIX_BACKUP_FOLDER/stepper_y.orig"
  express_take_out "Power Macros" remove_power_macros "$POWER_CONFIG_BACKUP_FOLDER/gcode_macro.cfg"
  express_take_out "Klipper Gcode Shell Command" remove_gcode_shell_command "$KLIPPER_SHELL_FILE"
  rm -f "$HS_CONFIG_FOLDER/variables.cfg"
  rmdir "$HS_CONFIG_FOLDER" 2>/dev/null || true
}

# Before removing Moonraker, which is the one that says if Klipper started.
function express_remove_step_5(){
  EXPRESS=""
  restart_klipper
  if [ -f "$INITD_FOLDER/S56moonraker_service" ]; then
    express_wait_klipper
  fi
}

function express_remove_step_6(){
  express_take_out "Fluidd" remove_fluidd "$FLUIDD_FOLDER"
  express_take_out "Moonraker and Nginx" remove_moonraker_nginx "$MOONRAKER_FOLDER"
}

# Shows the list of steps. $1 is the step in progress and $2 the number of steps.
function express_progress(){
  local i=1 name
  express_title
  echo " ${EXPRESS_TITLE}. You don't need to do anything."
  echo
  while [ $i -le "$2" ]; do
    name=$(echo "$EXPRESS_NAMES" | cut -d '|' -f $i)
    if [ $i -lt "$1" ]; then
      echo -e "   ${green}✓${white} ${i}. ${name}"
    elif [ $i -eq "$1" ]; then
      echo -e "   ${yellow}●${white} ${i}. ${name}: working..."
    else
      echo -e "   ○ ${i}. ${name}"
    fi
    i=$((i + 1))
  done
  echo
  echo " Please keep the printer on and this window open. It takes several minutes."
  echo
}

# $1 is the step, $2 what happened and $3 what to do.
function express_failed(){
  express_title
  echo -e " ${darkred}✗ The ${EXPRESS_NOUN} stopped at: ${1}${white}"
  echo
  echo -e " ${yellow}What happened${white}"
  echo "   $2"
  echo
  echo -e " ${yellow}What to do${white}"
  echo "   1. $3"
  echo -e "   2. Type ${yellow}helper${white} and choose ${EXPRESS_RETRY}."
  echo "      It continues where it stopped."
  echo
  echo -e " Need help? Send us this file: ${yellow}${EXPRESS_LOG}${white}"
  echo
  exit 1
}

function express_check(){
  local code=0
  if [ -d "$MOONRAKER_FOLDER" ] && [ -f "$MOONRAKER_CFG" ] && ! grep -q "^\[update_manager CFS-Power-Script\]" "$MOONRAKER_CFG"; then
    express_failed "Before starting" "Moonraker was installed with another script." "Remove Moonraker, Fluidd and Mainsail with that script."
  fi
  "$CURL" -s -f -L -o /dev/null https://github.com 2>> "$EXPRESS_LOG" || code=$?
  case "$code" in
    0) return;;
    35|60) express_failed "Before starting" "The printer could not make a secure connection to GitHub." "Check that the date and time of the printer are right.";;
    *) express_failed "Before starting" "The printer can't connect to GitHub." "Check the Wi-Fi of the printer.";;
  esac
}

# Runs the steps one by one. $1 is the beginning of their function names and $2 how many there are.
function express_steps(){
  local steps="$2" i=1 code name
  while [ $i -le "$steps" ]; do
    name=$(echo "$EXPRESS_NAMES" | cut -d '|' -f $i)
    express_progress $i "$steps"
    echo "===== Step ${i}" >> "$EXPRESS_LOG"
    set +e
    ( set -e; EXPRESS=1; ${1}_$i ) >> "$EXPRESS_LOG" 2>&1 < /dev/null
    code=$?
    set -e
    if [ $code -ne 0 ] && [ "$name" = "Restart and check" ]; then
      express_failed "step ${i}, ${name}" "Klipper did not start." "Restart the printer and wait until it is ready."
    elif [ $code -ne 0 ]; then
      express_failed "step ${i}, ${name}" "This step could not finish." "Check the Wi-Fi of the printer and restart it."
    fi
    i=$((i + 1))
  done
}

function express_log_start(){
  echo "===== $(date) - $(git -C "$HELPER_SCRIPT_FOLDER" describe --always --tags) - $EXPRESS_TITLE" >> "$EXPRESS_LOG"
}

function express_run(){
  EXPRESS_TITLE="Installing"
  EXPRESS_NOUN="installation"
  EXPRESS_RETRY="1"
  express_log_start
  express_check
  express_steps express_step "$1"
  express_title
  echo -e " ${green}✓ All done! Your K1C is ready.${white}"
  echo
  echo -e " ${yellow}Control your printer${white}"
  echo "   Open this in your browser: http://$(check_ipaddress):4408"
  echo
  echo -e " ${yellow}One last step, in your slicer${white}"
  echo "   OrcaSlicer: Printer settings > Machine G-code > Machine start G-code."
  echo "   Replace what is there with this:"
  echo
  awk '/^START_PRINT EXTRUDER_TEMP=\[/ { p = 1 } p && /^```/ { exit } p' "$HELPER_SCRIPT_FOLDER/README.md"
  echo
  echo -e " To update or remove it later, type: ${yellow}helper${white}"
  echo
}

function express_remove(){
  EXPRESS_TITLE="Removing"
  EXPRESS_NOUN="removal"
  EXPRESS_RETRY="Remove everything"
  EXPRESS_NAMES="$EXPRESS_REMOVE_NAMES"
  express_log_start
  express_steps express_remove_step 6
  express_title
  echo -e " ${green}✓ All done! Your K1C is as it was before.${white}"
  echo
  echo -e " ${yellow}One last step${white}"
  echo "   Turn the printer off and on."
  echo
  echo " The settings you had are saved in $HS_BACKUP_FOLDER"
  echo
  echo -e " To install it again, type: ${yellow}helper${white}"
  echo
}

function express_remove_menu(){
  local choice extras
  extras=$(express_extras_installed)
  express_title
  echo -e " ${yellow}Remove everything${white}"
  echo " Your printer goes back to how it was before:"
  echo
  echo -e "   ${green}✓${white} The Creality screen returns"
  echo -e "   ${green}✓${white} Creality Cloud works again"
  echo -e "   ${green}✓${white} Your original settings are restored"
  echo
  if [ -n "$extras" ]; then
    echo " These extras are removed too:"
    echo
    echo "$extras" | sed 's/^/   - /'
    echo
  fi
  echo " Your print files, videos, print history and CFS filaments are not deleted."
  echo " The macros and settings you edited are saved in a copy first."
  echo
  express_option 1 "Yes, remove everything"
  express_option 2 "No, go back"
  echo
  while true; do
    read -p " ${white}Your choice: ${yellow}" choice
    echo -e "${white}"
    case "${choice}" in
      1) express_remove; exit 0;;
      2) start_menu; break;;
      *) error_msg "Please select a correct choice!";;
    esac
  done
}

# True when there is something to remove. CFS Search Pause does not count: it comes with the script.
function express_has_something(){
  [ -d "$POWERSCREEN_FOLDER" ] || [ -d "$MOONRAKER_FOLDER" ] || [ -d "$FLUIDD_FOLDER" ] || [ -e "$KLIPPER_SHELL_FILE" ] ||
    express_has_bed_fix || [ -n "$(express_extras_installed)" ] ||
    grep "^\[include Helper-Script/" "$PRINTER_CFG" | grep -qv "cfs-search"
}

# Everything but PowerScreen, which is optional.
function express_has_package(){
  express_has_moonraker && express_has_fluidd && express_has_shell && express_has_macros &&
    express_has_bed_fix && express_has_m600 && express_has_cfs_diag &&
    { [ ! -f "$CFS_MATERIAL_DB_FILE" ] || express_has_filaments; }
}

function express_option(){
  echo -e "   ${yellow}${1}${white}  ${2}  ${green}${3}${white}"
}

function express_powerscreen_note(){
  echo "  PowerScreen replaces the Creality screen. Creality Cloud,"
  echo "  Creality Print over Wi-Fi and the Creality updates stop"
  echo "  working. You can go back whenever you want."
}

# First screen of the script. What it offers depends on what is installed.
# Downloads the new version and opens it. The new version applies its own changes: see run_migrations.
function express_update(){
  EXPRESS_TITLE="Updating"
  EXPRESS_NOUN="update"
  EXPRESS_RETRY="Update everything"
  express_log_start
  express_check
  express_title
  echo " Updating. You don't need to do anything."
  echo
  cd "$HELPER_SCRIPT_FOLDER"
  if ! { git reset --hard && git pull; } >> "$EXPRESS_LOG" 2>&1; then
    express_failed "Download" "The new version could not be downloaded." "Check the Wi-Fi of the printer."
  fi
  exec sh "$HELPER_SCRIPT_FOLDER/helper.sh" updated
}

function express_edited_note(){
  [ -n "$POWER_FILES_EDITED" ] || return 0
  local file
  echo " You edited your macros or settings, so these files were not changed:"
  for file in $POWER_FILES_EDITED; do
    echo "   $(basename "$file")"
  done
  echo " The new version is next to each one, with .new at the end of its name."
  echo
}

# The last screen of "Update everything".
function express_updated(){
  EXPRESS_NOUN="update"
  EXPRESS_RETRY="Repair the installation"
  if [ -n "$POWER_FILES_UPDATED" ]; then
    echo " Waiting for Klipper..."
    if ! express_wait_klipper >> "$EXPRESS_LOG" 2>&1; then
      express_failed "Restart and check" "Klipper did not start." "Restart the printer and wait until it is ready."
    fi
  fi
  express_title
  echo -e " ${green}✓ All done! Your K1C is up to date.${white}      version $(get_script_version | sed 's/v//')"
  echo
  express_edited_note
  echo -e " To open the menu, type: ${yellow}helper${white}"
  echo
}

# Header of the start screen: the name over four filaments, the same ones of the boot animation.
function start_title(){
  clear
  echo -e "
  ${yellow}█▀█ █▀█ █ █ █ █▀▀ █▀█   █▀▀ █▀▀ █▀█ █ █▀█ ▀█▀
  █▀▀ █ █ █ █ █ █▀▀ █▀▄   ▀▀█ █   █▀▄ █ █▀▀  █
  ▀   ▀▀▀  ▀▀▀  ▀▀▀ ▀ ▀   ▀▀▀ ▀▀▀ ▀ ▀ ▀ ▀    ▀${white}

  \033[38;5;203m━━━━━━━━━━━━━━━\033[38;5;214m━━━━━━━━━━━━━━━\033[38;5;75m━━━━━━━━━━━━━━━\033[38;5;78m━━━━━━━━━━━━━━━${white}
  for the Creality K1C                           ${grey}version $(cyan=""; white=""; get_script_version | sed 's/v//')${white}
"
}

# Shows the next option of the start screen and adds its action to the list. $3 is an optional note.
# The recommended one is always the first and is highlighted.
function start_option(){
  actions="$actions $1"
  if [ "$3" = "recommended" ]; then
    printf '  \033[48;5;220;38;5;16m 1  %-27s%12s %s\n' "$2" "$3" "$white"
  else
    echo -e "   ${yellow}$(echo "$actions" | wc -w)${white}  ${2}  ${grey}${3}${white}"
  fi
}

function start_menu(){
  local choice actions="" version="" grey="\033[38;5;245m" powerscreen="${green}●${white} PowerScreen"
  start_title
  if ! express_has_package; then
    echo "  Welcome! Let's get your printer ready."
    echo
    echo -e "  \033[38;5;203m●${white} Control it from your phone or computer"
    echo -e "  \033[38;5;214m●${white} Better start, purge and filament change"
    echo -e "  \033[38;5;75m●${white} PowerScreen on the touch screen of the printer"
    echo -e "  \033[38;5;78m●${white} Tools for the CFS"
    echo
    echo -e "  ${yellow}Good to know${white}"
    express_powerscreen_note
    echo
  else
    express_has_powerscreen || powerscreen="${grey}○ PowerScreen  (you have the Creality screen)${white}"
    echo -e "  ${green}●${white} Web control                ${green}●${white} CFS tools"
    echo -e "  ${green}●${white} Macros and bed             ${powerscreen}"
    echo
    echo -e "  ${grey}Fluidd${white}   ${cyan}http://$(check_ipaddress):4408${white}"
    echo
    if ! express_has_powerscreen; then
      express_powerscreen_note
      echo
    fi
  fi
  if [ "$UPDATE_AVAILABLE" = "true" ]; then
    version=$(git -C "$HELPER_SCRIPT_FOLDER" describe --always --tags FETCH_HEAD | sed 's/v//; s/-.*//')
    echo -e "  ${yellow}↑ Version ${version} is ready to install${white}"
    echo
  elif express_has_package && express_has_powerscreen; then
    echo -e "  ${green}✓ Everything is installed${white}"
    echo
  fi
  express_edited_note
  if [ "$UPDATE_AVAILABLE" = "true" ]; then
    start_option update "Update everything" "recommended"
  fi
  if ! express_has_package; then
    start_option all "Install everything" "recommended"
    start_option keep "Install, but keep the Creality screen"
    start_option advanced "Let me choose" "advanced menu"
    if express_has_something; then
      start_option remove "Remove everything"
    fi
  else
    if express_has_powerscreen; then
      start_option all "Repair the installation"
    else
      start_option all "Add PowerScreen"
      start_option keep "Repair the installation"
    fi
    start_option remove "Remove everything"
    start_option advanced "Advanced menu" "one module at a time"
  fi
  echo -e "   ${yellow}q${white}  Exit"
  echo
  echo "  Macros you have edited are never overwritten when you install or update."
  echo
  while true; do
    read -p "  ${yellow}Your choice: ${white}" choice
    echo -e "${white}"
    case "${choice}" in
      [1-5]) choice=$(echo $actions | cut -d ' ' -f "$choice");;
      Q|q) clear; exit 0;;
      *) choice="";;
    esac
    case "${choice}" in
      update) express_update;;
      all) express_run 5; exit 0;;
      keep) express_run 4; exit 0;;
      remove) express_remove_menu; break;;
      advanced) main_menu; break;;
      *) error_msg "Please select a correct choice!";;
    esac
  done
}
