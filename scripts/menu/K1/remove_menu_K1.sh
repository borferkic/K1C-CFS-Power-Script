#!/bin/sh

set -e

# Modules that are no longer offered: shown only on the printers that still have them.
function retired_modules_ui_k1() {
  if [ ! -d "$MAINSAIL_FOLDER" ] && [ ! -f "$BUZZER_FILE" ] && [ ! -d "$NOZZLE_CLEANING_FOLDER" ] && [ ! -f "$GIT_BACKUP_FILE" ]; then
    return 0
  fi
  subtitle '•NO LONGER OFFERED:'
  if [ -d "$MAINSAIL_FOLDER" ]; then menu_option '18' 'Remove' 'Mainsail (port 4409)'; fi
  if [ -f "$BUZZER_FILE" ]; then menu_option '19' 'Remove' 'Buzzer Support'; fi
  if [ -d "$NOZZLE_CLEANING_FOLDER" ]; then menu_option '20' 'Remove' 'Nozzle Cleaning Fan Control'; fi
  if [ -f "$GIT_BACKUP_FILE" ]; then menu_option '21' 'Remove' 'Git Backup'; fi
  hr
}

function remove_menu_ui_k1() {
  top_line
  title '[ REMOVE MENU ]' "${yellow}"
  inner_line
  hr
  subtitle '•ESSENTIALS:'
  menu_option ' 1' 'Remove' 'Moonraker and Nginx'
  menu_option ' 2' 'Remove' 'Fluidd (port 4408)'
  hr
  subtitle '•UTILITIES:'
  menu_option ' 3' 'Remove' 'Entware'
  menu_option ' 4' 'Remove' 'Klipper Gcode Shell Command'
  hr
  subtitle '•POWER SCRIPT:'
  menu_option ' 5' 'Remove' 'Power Macros'
  menu_option ' 6' 'Remove' 'Bed Coordinates Fix'
  hr
  subtitle '•IMPROVEMENTS:'
  menu_option ' 7' 'Remove' 'Save Z-Offset Macros'
  menu_option ' 8' 'Remove' 'Screws Tilt Adjust Support'
  menu_option ' 9' 'Remove' 'M600 Support'
  hr
  subtitle '•CAMERA:'
  menu_option '10' 'Remove' 'Moonraker Timelapse'
  menu_option '11' 'Remove' 'Camera Support'
  hr
  subtitle '•REMOTE ACCESS:'
  menu_option '12' 'Remove' 'OctoEverywhere'
  menu_option '13' 'Remove' 'Moonraker Obico'
  menu_option '14' 'Remove' 'Mobileraker Companion'
  hr
  subtitle '•CFS:'
  menu_option '15' 'Remove' 'CFS Diagnostics'
  menu_option '16' 'Remove' 'CFS Custom Filaments'
  menu_option '17' 'Remove' 'CFS Search Pause'
  hr
  retired_modules_ui_k1
  inner_line
  hr
  bottom_menu_option 'b' 'Back to [Main Menu]' "${yellow}"
  bottom_menu_option 'q' 'Exit' "${darkred}"
  hr
  version_line "$(get_script_version)"
  bottom_line
}

function remove_menu_k1() {
  clear
  remove_menu_ui_k1
  local remove_menu_opt
  while true; do
    read -p " ${white}Type your choice and validate with Enter: ${yellow}" remove_menu_opt
    case "${remove_menu_opt}" in
      1)
        if [ ! -d "$MOONRAKER_FOLDER" ] && [ ! -d "$NGINX_FOLDER" ]; then
          error_msg "Moonraker and Nginx are not installed!"
        elif [ -d "$POWERSCREEN_FOLDER" ]; then
          error_msg "Moonraker is needed to use PowerScreen, please uninstall it first!"
        else
         run "remove_moonraker_nginx" "remove_menu_ui_k1"
        fi;;
      2)
        if [ ! -d "$FLUIDD_FOLDER" ]; then
          error_msg "Fluidd is not installed!"
        elif [ ! -f "$CREALITY_WEB_FILE" ] && [ ! -d "$MAINSAIL_FOLDER" ]; then
          error_msg "Creality Web Interface is removed!"
          echo -e " ${darkred}Please restore Creality Web Interface first if you want to remove Fluidd.${white}"
          echo
        else
          run "remove_fluidd" "remove_menu_ui_k1"
        fi;;
      3)
        if [ ! -f "$ENTWARE_FILE" ]; then
          error_msg "Entware is not installed!"
        elif [ -f "$TIMELAPSE_FILE" ]; then
          error_msg "Entware is needed to use Moonraker Timelapse, please uninstall it first!"
        elif [ -f "$GIT_BACKUP_FILE" ]; then
          error_msg "Entware is needed to use Git Backup, please uninstall it first!"
        elif [ -d "$OCTOEVERYWHERE_FOLDER" ]; then
          error_msg "Entware is needed to use OctoEverywhere, please uninstall it first!"
        elif [ -d "$MOONRAKER_OBICO_FOLDER" ]; then
          error_msg "Entware is needed to use Moonraker Obico, please uninstall it first!"
        elif [ -f "$USB_CAMERA_FILE" ]; then
          error_msg "Entware is needed to use USB Camera Support, please uninstall it first!"
        else
          run "remove_entware" "remove_menu_ui_k1"
        fi;;
      4)
        if [ ! -f "$KLIPPER_SHELL_FILE" ]; then
          error_msg "Klipper Gcode Shell Command is not installed!"
        elif [ -f "$BUZZER_FILE" ]; then
          error_msg "Klipper Gcode Shell Command is needed to use Buzzer Support, please uninstall it first!"
        elif [ -f "$CFS_DIAG_FILE" ]; then
          error_msg "Klipper Gcode Shell Command is needed to use CFS Diagnostics, please uninstall it first!"
        elif [ -f "$CFS_MATERIALS_FILE" ]; then
          error_msg "Klipper Gcode Shell Command is needed to use CFS Custom Filaments, please uninstall it first!"
        elif [ -f "$CAMERA_SETTINGS_FILE" ]; then
          error_msg "Klipper Gcode Shell Command is needed to use Camera Settings Control, please uninstall it first!"
        elif [ -f "$GIT_BACKUP_FILE" ]; then
          error_msg "Klipper Gcode Shell Command is needed to use Git Backup, please uninstall it first!"
        elif [ -f "$POWER_CONFIG_BACKUP_FOLDER/gcode_macro.cfg" ]; then
          error_msg "Klipper Gcode Shell Command is needed to use Power Macros, please remove them first!"
        else
          run "remove_gcode_shell_command" "remove_menu_ui_k1"
        fi;;
      5)
        if [ ! -f "$POWER_CONFIG_BACKUP_FOLDER/gcode_macro.cfg" ]; then
          error_msg "Power Macros are not installed!"
        else
          run "remove_power_macros" "remove_menu_ui_k1"
        fi;;
      6)
        if [ ! -f "$BED_FIX_BACKUP_FOLDER/stepper_y.orig" ]; then
          error_msg "Bed Coordinates Fix is not installed!"
        else
          run "remove_bed_coordinates_fix" "remove_menu_ui_k1"
        fi;;
      7)
        if [ ! -f "$SAVE_ZOFFSET_FILE" ]; then
          error_msg "Save Z-Offset Macros are not installed!"
        else
          run "remove_save_zoffset_macros" "remove_menu_ui_k1"
        fi;;
      8)
        if [ ! -f "$SCREWS_ADJUST_FILE" ]; then
          error_msg "Screws Tilt Adjust Support is not installed!"
        else
          run "remove_screws_tilt_adjust" "remove_menu_ui_k1"
        fi;;
      9)
        if [ ! -f "$M600_SUPPORT_FILE" ]; then
          error_msg "M600 Support is not installed!"
        else
          run "remove_m600_support" "remove_menu_ui_k1"
        fi;;
      10)
        if [ ! -f "$TIMELAPSE_FILE" ]; then
          error_msg "Moonraker Timelapse is not installed!"
        else
          run "remove_moonraker_timelapse" "remove_menu_ui_k1"
        fi;;
      11)
        if [ ! -f "$CAMERA_SETTINGS_FILE" ] && [ ! -f "$USB_CAMERA_FILE" ]; then
          error_msg "Camera Support is not installed!"
        else
          run "remove_camera_support" "remove_menu_ui_k1"
        fi;;
      12)
        if [ ! -d "$OCTOEVERYWHERE_FOLDER" ]; then
          error_msg "OctoEverywhere is not installed!"
        else
          run "remove_octoeverywhere" "remove_menu_ui_k1"
        fi;;
      13)
        if [ ! -d "$MOONRAKER_OBICO_FOLDER" ]; then
          error_msg "Moonraker Obico is not installed!"
        else
          run "remove_moonraker_obico" "remove_menu_ui_k1"
        fi;;
      14)
        if [ ! -d "$MOBILERAKER_COMPANION_FOLDER" ]; then
          error_msg "Mobileraker Companion is not installed!"
        else
          run "remove_mobileraker_companion" "remove_menu_ui_k1"
        fi;;
      15)
        if [ ! -f "$CFS_DIAG_FILE" ]; then
          error_msg "CFS Diagnostics is not installed!"
        else
          run "remove_cfs_diag" "remove_menu_ui_k1"
        fi;;
      16)
        if [ ! -f "$CFS_MATERIALS_FILE" ]; then
          error_msg "CFS Custom Filaments is not installed!"
        else
          run "remove_cfs_custom_filaments" "remove_menu_ui_k1"
        fi;;
      17)
        if [ ! -f "$CFS_SEARCH_FILE" ]; then
          error_msg "CFS Search Pause is not installed!"
        else
          run "remove_cfs_search" "remove_menu_ui_k1"
        fi;;
      18)
        if [ ! -d "$MAINSAIL_FOLDER" ]; then
          error_msg "Mainsail is not installed!"
        elif [ ! -f "$CREALITY_WEB_FILE" ] && [ ! -d "$FLUIDD_FOLDER" ]; then
          error_msg "Creality Web Interface is removed!"
          echo -e " ${darkred}Please restore Creality Web Interface first if you want to remove Mainsail.${white}"
          echo
        else
          run "remove_mainsail" "remove_menu_ui_k1"
        fi;;
      19)
        if [ ! -f "$BUZZER_FILE" ]; then
          error_msg "Buzzer Support is not installed!"
        else
          run "remove_buzzer_support" "remove_menu_ui_k1"
        fi;;
      20)
        if [ ! -d "$NOZZLE_CLEANING_FOLDER" ]; then
          error_msg "Nozzle Cleaning Fan Control is not installed!"
        else
          run "remove_nozzle_cleaning_fan_control" "remove_menu_ui_k1"
        fi;;
      21)
        if [ ! -f "$GIT_BACKUP_FILE" ]; then
          error_msg "Git Backup is not installed!"
        else
          run "remove_git_backup" "remove_menu_ui_k1"
        fi;;
      B|b)
        clear; main_menu; break;;
      Q|q)
         clear; exit 0;;
      *)
        error_msg "Please select a correct choice!";;
    esac
  done
  remove_menu_k1
}
