#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

# Copyright (c) 2026 Marlboro62
# Engine: community-scripts ORG (https://github.com/community-scripts/core)
# License: MIT | https://github.com/Marlboro62/linky-tic-proxmox/raw/main/LICENSE
# Source: https://github.com/Marlboro62/linky-tic-addon

APP="Linky TIC"
var_tags="${var_tags:-energy;linky;tempo;home-automation}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-1024}"
var_disk="${var_disk:-4}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_unprivileged="${var_unprivileged:-1}"
#var_arm64="${var_arm64:-no}" # unset = ask the user; set yes/no only when verified

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -d /opt/linky-tic ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  if check_for_gh_release "linky-tic" "Marlboro62/linky-tic-addon"; then
    msg_info "Stopping Linky TIC"
    systemctl stop linky-tic
    msg_ok "Stopped Linky TIC"

    create_backup /opt/linky-tic/.env

    CLEAN_INSTALL=1 fetch_and_deploy_gh_release "linky-tic" "Marlboro62/linky-tic-addon" "tarball"

    restore_backup

    msg_info "Updating Linky TIC"
    cd /opt/linky-tic
    $STD uv venv --python 3.12 /opt/linky-tic/.venv
    $STD uv pip install --python /opt/linky-tic/.venv/bin/python /opt/linky-tic/linky_tic/app
    msg_ok "Updated Linky TIC"

    msg_info "Starting Linky TIC"
    systemctl start linky-tic
    msg_ok "Started Linky TIC"
    msg_ok "Updated successfully!"
  fi
  exit
}

if command -v pveversion >/dev/null 2>&1; then
  if [[ -z "${var_ha_url:-}" ]]; then
    read -rp "Home Assistant URL (ex. http://192.168.1.10:8123): " var_ha_url
  fi
  if [[ -z "${var_ha_token:-}" ]]; then
    read -rsp "Home Assistant long-lived access token: " var_ha_token
    echo
  fi
  export var_ha_url var_ha_token
fi

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Home Assistant URL and token are stored in /opt/linky-tic/.env, ZLinky entities in /data/options.json (restart after editing: systemctl restart linky-tic)${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:8099${CL}"
