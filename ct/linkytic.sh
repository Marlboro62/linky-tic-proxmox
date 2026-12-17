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
# local resolver that is down or not started yet…), no name resolves any more after a reboot, even when the install
# worked. Each candidate is asked for github.com (UDP, then TCP) and kept only if it returns an address: first the host's
# own DNS servers (a local AdGuard or Pi-hole stays in use), then the router (default gateway). The first one that
# works comes first, 1.1.1.1 second as a fallback; when none works: 1.1.1.1 and 9.9.9.9.
# var_ns="…" overrides it; var_ns="" keeps the host's DNS. Only on the Proxmox host: `update` inside the container
# leaves it alone.
_lt_dns_ok() {
  local q='\x4c\x54\x01\x00\x00\x01\x00\x00\x00\x00\x00\x00\x06github\x03com\x00\x00\x01\x00\x01'
  # UDP first, then TCP (2-byte length prefix); answer kept if RCODE = 0 and ANCOUNT > 0.
  timeout 3 bash -c 'exec 3<>"/dev/udp/$1/53" && printf "$2" >&3 && set -- $(head -c 8 <&3 | od -An -tu1) &&
    [[ $# -eq 8 && $(($4 & 15)) -eq 0 && $(($7 * 256 + $8)) -gt 0 ]]' _ "$1" "$q" 2>/dev/null ||
    timeout 3 bash -c 'exec 3<>"/dev/tcp/$1/53" && printf "\x00\x1c$2" >&3 && set -- $(head -c 10 <&3 | od -An -tu1) &&
    [[ $# -eq 10 && $(($6 & 15)) -eq 0 && $(($9 * 256 + ${10})) -gt 0 ]]' _ "$1" "$q" 2>/dev/null
}
if [[ -z "${var_ns+x}" ]] && command -v pct >/dev/null 2>&1; then
  var_ns="1.1.1.1 9.9.9.9"
  for _lt_ns in $(awk '$1 == "nameserver" && $2 ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/ && $2 !~ /^127\./ {print $2}' /etc/resolv.conf 2>/dev/null) \
    $(ip -4 route show default 2>/dev/null | awk 'NR == 1 {print $3}'); do
    if [[ "$_lt_ns" != "1.1.1.1" ]] && _lt_dns_ok "$_lt_ns"; then
      var_ns="${_lt_ns} 1.1.1.1"
      break
    fi
  done
  unset _lt_ns
fi
unset -f _lt_dns_ok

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
