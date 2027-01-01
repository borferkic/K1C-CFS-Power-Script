#!/bin/sh

set -e

function cfs_search_message(){
  top_line
  title 'CFS Search Pause' "${yellow}"
  inner_line
  hr
  echo -e " │ ${cyan}Klipper looks for the CFS all the time, even when it is        ${white}│"
  echo -e " │ ${cyan}unplugged. This makes it wait while the USB adapter of the     ${white}│"
  echo -e " │ ${cyan}CFS is not there, and search again when you plug it in.        ${white}│"
  echo -e " │ ${cyan}It also makes the CFS print with the temperatures of your      ${white}│"
  echo -e " │ ${cyan}slicer, and wait for them before it goes back to the part.     ${white}│"
  echo -e " │ ${cyan}It does not change any file of the firmware.                   ${white}│"
  hr
  bottom_line
}

# The firmwares with CFS support have the [auto_addr] section in box.cfg.
function cfs_search_supported(){
  grep -qs "^\[include box\.cfg\]" "$PRINTER_CFG" && grep -qs "^\[auto_addr\]" "$KLIPPER_CONFIG_FOLDER/box.cfg"
}

# Used by the menu and by the migration that installs it by default.
function apply_cfs_search(){
  echo -e "${white}"
  echo -e "Info: Linking files..."
  mkdir -p "$HS_CONFIG_FOLDER" "$HS_BACKUP_FOLDER"
  ln -sf "$CFS_SEARCH_MODULE_URL" "$CFS_SEARCH_MODULE_FILE"
  ln -sf "$CFS_SEARCH_URL" "$CFS_SEARCH_FILE"
  ensure_printer_include "Helper-Script/cfs-search.cfg"
  rm -f "$CFS_SEARCH_REMOVED"
  power_file_offered "$CFS_SEARCH_MODULE_URL"
  echo -e "Info: Restarting Klipper service..."
  restart_klipper
}

function install_cfs_search(){
  cfs_search_message
  local yn
  while true; do
    install_msg "CFS Search Pause" yn
    case "${yn}" in
      Y|y)
        apply_cfs_search
        ok_msg "CFS Search Pause has been installed successfully!"
        return;;
      N|n)
        error_msg "Installation canceled!"
        return;;
      *)
        error_msg "Please select a correct choice!";;
    esac
  done
}

function remove_cfs_search(){
  cfs_search_message
  local yn
  while true; do
    remove_msg "CFS Search Pause" yn
    case "${yn}" in
      Y|y)
        echo -e "${white}"
        echo -e "Info: Removing files..."
        sed -i '/^\[include Helper-Script\/cfs-search\.cfg\]/d' "$PRINTER_CFG"
        rm -f "$CFS_SEARCH_FILE" "$CFS_SEARCH_MODULE_FILE" "${CFS_SEARCH_MODULE_FILE}c"
        # It is installed by default: remember that it is not wanted.
        mkdir -p "$HS_BACKUP_FOLDER"
        touch "$CFS_SEARCH_REMOVED"
        echo -e "Info: Restarting Klipper service..."
        restart_klipper
        ok_msg "CFS Search Pause has been removed successfully!"
        return;;
      N|n)
        error_msg "Deletion canceled!"
        return;;
      *)
        error_msg "Please select a correct choice!";;
    esac
  done
}
