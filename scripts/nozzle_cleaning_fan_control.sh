#!/bin/sh

set -e

# No longer offered: this only removes it from the printers that have it.
function nozzle_cleaning_fan_control_message(){
  top_line
  title 'Nozzle Cleaning Fan Control' "${yellow}"
  inner_line
  hr
  echo -e " │ ${cyan}This is a Klipper extension to control fans during nozzle      ${white}│"
  echo -e " │ ${cyan}cleaning.                                                      ${white}│"
  hr
  bottom_line
}

function remove_nozzle_cleaning_fan_control(){
  nozzle_cleaning_fan_control_message
  local yn
  while true; do
    remove_msg "Nozzle Cleaning Fan Control" yn
    case "${yn}" in
      Y|y)
        echo -e "${white}"
        echo -e "Info: Removing files..."
        rm -rf "$NOZZLE_CLEANING_FOLDER" 
        rm -f "$HS_CONFIG_FOLDER"/nozzle-cleaning-fan-control.cfg
        if grep -q "include Helper-Script/nozzle-cleaning-fan-control" "$PRINTER_CFG" ; then
          echo -e "Info: Removing Nozzle Cleaning Fan Control configurations in printer.cfg file..."
          sed -i '/include Helper-Script\/nozzle-cleaning-fan-control\.cfg/d' "$PRINTER_CFG"
        else
          echo -e "Info: Nozzle Cleaning Fan Control configurations are already removed in printer.cfg file..."
        fi
        if [ ! -n "$(ls -A "$HS_CONFIG_FOLDER")" ]; then
          rm -rf "$HS_CONFIG_FOLDER"
        fi
        echo -e "Info: Restarting Klipper service..."
        restart_klipper
        ok_msg "Nozzle Cleaning Fan Control has been removed successfully!"
        return;;
      N|n)
        error_msg "Deletion canceled!"
        return;;
      *)
        error_msg "Please select a correct choice!";;
    esac
  done
}