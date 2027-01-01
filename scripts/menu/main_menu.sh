#!/bin/sh

set -e

if [ ! -f /etc/init.d/S58factoryreset ]; then
  cp /usr/data/helper-script/files/services/S58factoryreset /etc/init.d/S58factoryreset
  chmod 755 /etc/init.d/S58factoryreset
fi

# This script only supports the Creality K1 series (K1, K1C, K1 Max).
get_model=$( /usr/bin/get_sn_mac.sh model 2>&1 )
if echo "$get_model" | grep -iq "K1"; then
  model="K1"
else
  echo "This script only supports Creality K1 series printers (detected: ${get_model})."
  exit 1
fi

function get_script_version() {
  local version
  cd "${HELPER_SCRIPT_FOLDER}"
  version="$(git describe HEAD --always --tags | sed 's/-.*//')"
  echo "${cyan}${version}${white}"
}

function version_line() {
  local content="$1"
  local content_length="${#content}"
  local width=$((75))
  local padding_length=$((width - content_length - 3))
  printf " │ %*s%s%s\n" $padding_length '' "$content" " │"
}

function script_title() {
  echo "K1C"
}

function main_menu_ui() {
  top_line
  title "• CFS POWER SCRIPT FOR CREALITY $(script_title) •" "${blue}"
  title "Copyright © Boris Fernandez (Boris SdK)" "${white}"
  inner_line
  title "/!\\ ONLY USE THIS SCRIPT WITH LATEST FIRMWARE VERSION /!\\" "${darkred}"
  inner_line
  hr
  main_menu_option '1' '[Install everything]' '(recommended)'
  main_menu_option '2' '[Install]' 'Menu'
  main_menu_option '3' '[Remove]' 'Menu'
  main_menu_option '4' '[Customize & PowerScreen]' 'Menu'
  main_menu_option '5' '[Backup & Restore]' 'Menu'
  main_menu_option '6' '[Tools]' 'Menu'
  main_menu_option '7' '[Information]' 'Menu'
  hr
  inner_line
  hr
  bottom_menu_option 'q' 'Exit' "${darkred}"
  hr
  version_line "$(get_script_version)"
  bottom_line
}

function main_menu() {
  clear
  main_menu_ui
  local main_menu_opt
  while true; do
    read -p "${white} Type your choice and validate with Enter: ${yellow}" main_menu_opt
    case "${main_menu_opt}" in
      1) clear
         express_install
         exit 0;;
      2) clear
         install_menu_k1
         break;;
      3) clear
         remove_menu_k1
         break;;
      4) clear
         customize_menu_k1
         break;;
      5) clear
         backup_restore_menu
         break;;
      6) clear
         tools_menu_k1
         break;;
      7) clear
         info_menu_k1
         break;;
      Q|q)
         clear; exit 0;;
      *)
         error_msg "Please select a correct choice!";;
    esac
  done
  main_menu
}
