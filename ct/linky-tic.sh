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
  # Le ZLinky est lu dans Zigbee2MQTT ; Home Assistant est facultatif (capteur, statistiques Énergie, notifications)
  if [[ -z "${var_z2m_host:-}" ]]; then
    read -rp "Broker MQTT de Zigbee2MQTT (ex. 192.168.1.9, vide : lecture par Home Assistant) : " var_z2m_host
  fi
  if [[ -n "${var_z2m_host:-}" ]]; then
    [[ -n "${var_z2m_port:-}" ]] || read -rp "Port du broker [1883] : " var_z2m_port
    [[ -n "${var_z2m_topic:-}" ]] || read -rp "Topic du ZLinky [zigbee2mqtt/Lixee] : " var_z2m_topic
    [[ -n "${var_z2m_user:-}" ]] || read -rp "Utilisateur du broker (vide : aucun) : " var_z2m_user
    if [[ -n "${var_z2m_user:-}" && -z "${var_z2m_password:-}" ]]; then
      read -rsp "Mot de passe du broker : " var_z2m_password
      echo
    fi
    echo "Home Assistant est facultatif : laissez l'adresse vide pour ne pas le relier."
  fi
  if [[ -z "${var_ha_url:-}" ]]; then
    read -rp "Adresse de Home Assistant (ex. http://192.168.1.10:8123) : " var_ha_url
  fi
  if [[ -n "${var_ha_url:-}" && -z "${var_ha_token:-}" ]]; then
    read -rsp "Jeton d'accès longue durée de Home Assistant : " var_ha_token
    echo
  fi
  if [[ -z "${var_z2m_host:-}" && -z "${var_ha_url:-}" ]]; then
    echo "Indiquez au moins le broker de Zigbee2MQTT ou l'adresse de Home Assistant : Linky TIC n'aurait aucune donnée." >&2
    exit 1
  fi
  export var_z2m_host var_z2m_port var_z2m_topic var_z2m_user var_z2m_password var_ha_url var_ha_token
fi

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Settings: /data/options.json (Zigbee2MQTT broker and topic, options) and /opt/linky-tic/.env (Home Assistant URL and token); restart after editing: systemctl restart linky-tic${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:8099${CL}"
