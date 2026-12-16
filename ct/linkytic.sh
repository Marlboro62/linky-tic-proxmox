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

# DNS of the container, written in its Proxmox configuration: Proxmox rewrites /etc/resolv.conf at every start.
# Without it the container inherits the host's DNS; if that one does not answer from the container (127.0.0.1, a
# local resolver that is down…), no name resolves any more after a reboot, even when the install worked.
# Default: the router (default gateway, if it answers on port 53), then 1.1.1.1. var_ns="…" overrides it;
# var_ns="" keeps the host's DNS. Only on the Proxmox host: `update` inside the container leaves it alone.
if [[ -z "${var_ns+x}" ]] && command -v pct >/dev/null 2>&1; then
  _lt_gw="$(ip -4 route show default 2>/dev/null | awk 'NR == 1 {print $3}')"
  if [[ -n "$_lt_gw" ]] && timeout 2 bash -c ">/dev/tcp/${_lt_gw}/53" 2>/dev/null; then
    var_ns="${_lt_gw} 1.1.1.1"
  else
    var_ns="1.1.1.1 9.9.9.9"
  fi
  unset _lt_gw
fi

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

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Open the URL below: the Configuration tab asks where to read the ZLinky (Zigbee2MQTT or Home Assistant)${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:8099${CL}"
