#!/bin/sh

set -e

# No longer offered: this only removes it from the printers that have it.
function mainsail_message(){
  top_line
  title 'Mainsail' "${yellow}"
  inner_line
  hr
  echo -e " │ ${cyan}Mainsail makes Klipper more accessible by adding a             ${white}│"
  echo -e " │ ${cyan}lightweight, responsive web user interface, centred around     ${white}│"
  echo -e " │ ${cyan}an intuitive and consistent design philosophy.                 ${white}│"
  echo -e " │ ${cyan}It will be accessible on port 4409.                            ${white}│"
  hr
  bottom_line
}

function remove_mainsail(){
  mainsail_message
  local yn
  while true; do
    remove_msg "Mainsail" yn
    case "${yn}" in
      Y|y)
        echo -e "${white}"
        echo -e "Info: Removing files..."
        rm -rf "$MAINSAIL_FOLDER"
        if grep -q "\[update_manager mainsail\]" "$MOONRAKER_CFG" ; then
          echo -e "Info: Disabling Mainsail configurations for Update Manager..."
          sed -i '/^\[update_manager mainsail\]/,/^\s*$/ s/^\(\s*\)\([^#]\)/#\1\2/' "$MOONRAKER_CFG"
          echo -e "Info: Restarting Nginx service..."
          restart_nginx
          echo -e "Info: Restarting Moonraker service..."
          stop_moonraker
          start_moonraker
        else
          echo -e "Info: Mainsail configurations are already disabled for Update Manager..."
        fi
        ok_msg "Mainsail has been removed successfully!"
        return;;
      N|n)
        error_msg "Deletion canceled!"
        return;;
      *)
        error_msg "Please select a correct choice!";;
    esac
  done
}