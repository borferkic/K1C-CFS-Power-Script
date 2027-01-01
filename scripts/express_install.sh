#!/bin/sh

set -e

# Install everything: the whole package with one answer, in the order the modules need. It uses the
# same install functions as the menus. With EXPRESS=1 they do not ask and they leave the Klipper
# restart to the end. What is already installed is skipped, so running it again continues.

EXPRESS_NAMES="Web control|Macros and bed|CFS tools|Restart and check|PowerScreen"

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
}

function express_step_4(){
  EXPRESS=""
  restart_klipper
  express_wait_klipper
}

function express_step_5(){
  express_module "PowerScreen" install_powerscreen express_has_powerscreen
}

# Shows the list of steps. $1 is the step in progress and $2 the number of steps.
function express_progress(){
  local i=1 name
  express_title
  echo " Installing. You don't need to do anything."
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
  echo -e " ${darkred}✗ The installation stopped at: ${1}${white}"
  echo
  echo -e " ${yellow}What happened${white}"
  echo "   $2"
  echo
  echo -e " ${yellow}What to do${white}"
  echo "   1. $3"
  echo -e "   2. Type ${yellow}helper${white} and choose 1."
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

function express_run(){
  local steps="$1" i=1 code
  echo "===== $(date) - $(git -C "$HELPER_SCRIPT_FOLDER" describe --always --tags)" >> "$EXPRESS_LOG"
  express_check
  while [ $i -le "$steps" ]; do
    express_progress $i "$steps"
    echo "===== Step ${i}" >> "$EXPRESS_LOG"
    set +e
    ( set -e; EXPRESS=1; express_step_$i ) >> "$EXPRESS_LOG" 2>&1 < /dev/null
    code=$?
    set -e
    if [ $code -ne 0 ] && [ $i -eq 4 ]; then
      express_failed "step 4, Restart and check" "Klipper did not start." "Restart the printer and wait until it is ready."
    elif [ $code -ne 0 ]; then
      express_failed "step ${i}, $(echo "$EXPRESS_NAMES" | cut -d '|' -f $i)" "This step could not finish." "Check the Wi-Fi of the printer and restart it."
    fi
    i=$((i + 1))
  done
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
  echo " PowerScreen replaces the Creality screen. Creality Cloud, Creality Print"
  echo " over Wi-Fi and the Creality updates stop working. You can go back whenever"
  echo " you want."
}

# First screen of the script. What it offers depends on what is installed.
function start_menu(){
  local choice actions
  express_title
  if ! express_has_package; then
    actions="all keep advanced"
    echo " Welcome! Let's get your printer ready."
    echo
    echo -e "   ${green}✓${white} Control it from your phone or computer"
    echo -e "   ${green}✓${white} Better start, purge and filament change"
    echo -e "   ${green}✓${white} PowerScreen on the touch screen of the printer"
    echo -e "   ${green}✓${white} Tools for the CFS"
    echo
    echo -e " ${yellow}Good to know${white}"
    express_powerscreen_note
    echo
    express_option 1 "Install everything" "recommended"
    express_option 2 "Install, but keep the Creality screen"
    express_option 3 "Let me choose  (advanced menu)"
  elif express_has_powerscreen; then
    actions="all advanced"
    echo -e " ${green}✓ Everything is installed${white}      version $(get_script_version | sed 's/v//')"
    echo
    express_option 1 "Repair the installation"
    express_option 2 "Advanced menu  (one module at a time)"
  else
    actions="all keep advanced"
    echo -e " ${green}✓ Installed, with the Creality screen${white}      version $(get_script_version | sed 's/v//')"
    echo
    express_powerscreen_note
    echo
    express_option 1 "Add PowerScreen"
    express_option 2 "Repair the installation"
    express_option 3 "Advanced menu  (one module at a time)"
  fi
  express_option q "Exit"
  echo
  echo " Macros you have edited are never overwritten here."
  echo
  while true; do
    read -p " ${white}Your choice: ${yellow}" choice
    echo -e "${white}"
    case "${choice}" in
      [1-3]) choice=$(echo "$actions" | cut -d ' ' -f "$choice");;
      Q|q) clear; exit 0;;
      *) choice="";;
    esac
    case "${choice}" in
      all) express_run 5; exit 0;;
      keep) express_run 4; exit 0;;
      advanced) main_menu; break;;
      *) error_msg "Please select a correct choice!";;
    esac
  done
}
