#!/bin/sh

set -e
clear

HELPER_SCRIPT_FOLDER="$(dirname "$(readlink -f "$0")")"
for script in "${HELPER_SCRIPT_FOLDER}/scripts/"*.sh; do . "${script}"; done
for script in "${HELPER_SCRIPT_FOLDER}/scripts/menu/"*.sh; do . "${script}"; done
for script in "${HELPER_SCRIPT_FOLDER}/scripts/menu/K1/"*.sh; do . "${script}"; done

function update_available() {
  [[ ! -d "${HELPER_SCRIPT_FOLDER}/.git" ]] && return
  local remote current
  cd "${HELPER_SCRIPT_FOLDER}"
  ! git branch -a | grep -q "\* main" && return
  git fetch -q > /dev/null 2>&1 || return 0
  remote=$(git rev-parse --short=8 FETCH_HEAD)
  current=$(git rev-parse --short=8 HEAD)
  if [[ ${remote} != "${current}" ]]; then
    echo "true"
  fi
}

if [ ! -L /usr/bin/helper ]; then
  ln -sf "$HELPER_SCRIPT_FOLDER"/helper.sh /usr/bin/helper > /dev/null 2>&1
fi
rm -rf /root/.cache
set_paths
set_permissions
# After "Remove everything" the printer keeps the Creality animation.
[ -f "$EXPRESS_REMOVED" ] || install_boot_animation
run_migrations
case "$1" in
  # Used right after the download: there is nothing to update.
  install) start_menu;;
  # Used by "Update everything", with the new version already downloaded.
  updated) express_updated;;
  *) UPDATE_AVAILABLE=$(update_available) || true; start_menu;;
esac
