#!/usr/bin/env bash

# Copyright (c) 2026 Marlboro62
# Engine: community-scripts ORG (https://github.com/community-scripts/core)
# License: MIT | https://github.com/Marlboro62/linky-tic-proxmox/raw/main/LICENSE
# Source: https://github.com/Marlboro62/linky-tic-addon

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt install -y git jq
msg_ok "Installed Dependencies"

PG_VERSION="17" setup_postgresql
PG_DB_NAME="linky_tic" PG_DB_USER="linky_tic" setup_postgresql_db
PYTHON_VERSION="3.12" setup_uv

fetch_and_deploy_gh_release "linky-tic" "Marlboro62/linky-tic-addon" "tarball"

msg_info "Installing Linky TIC"
cd /opt/linky-tic
$STD uv venv --python 3.12 /opt/linky-tic/.venv
$STD uv pip install --python /opt/linky-tic/.venv/bin/python /opt/linky-tic/linky_tic/app
msg_ok "Installed Linky TIC"

msg_info "Configuring Linky TIC"
HA_URL="${var_ha_url%/}"
cat <<EOF >/opt/linky-tic/.env
# Linky TIC : Home Assistant (facultatif) et base (systemctl restart linky-tic après modification)
HA_REST=${HA_URL}/api
HA_WS=${HA_URL/#http/ws}/api/websocket
HA_TOKEN=${var_ha_token:-}
DATABASE_URL=postgresql://${PG_DB_USER}:${PG_DB_PASS}@127.0.0.1:5432/${PG_DB_NAME}
PG_BIN=/usr/lib/postgresql/17/bin
PORT_WEB=8099
TZ=Europe/Paris
PYTHONUNBUFFERED=1
EOF
chmod 600 /opt/linky-tic/.env
# Données de l'application (options, catalogue des offres, sauvegardes) : /data, comme dans l'add-on
mkdir -p /data/sauvegardes
if [[ -n "${var_z2m_host:-}" ]]; then SOURCE=mqtt; else SOURCE=ha; fi
if [[ ! -f /data/options.json ]]; then
  cat <<'EOF' >/data/options.json
{
  "entite_easf01": "sensor.lixee_easf01",
  "entite_easf02": "sensor.lixee_easf02",
  "entite_easf03": "sensor.lixee_easf03",
  "entite_easf04": "sensor.lixee_easf04",
  "entite_easf05": "sensor.lixee_easf05",
  "entite_easf06": "sensor.lixee_easf06",
  "entite_east": "sensor.lixee_east",
  "entite_eait": "",
  "entite_ltarf": "sensor.lixee_current_price",
  "entite_ngtf": "sensor.lixee_current_tarif",
  "entite_stge": "sensor.lixee_status_register",
  "entite_smaxsn": "sensor.lixee_smaxsn",
  "entite_smaxsn_1": "sensor.lixee_smaxsn_1",
  "entite_sinsts": "sensor.lixee_sinsts",
  "entite_ccasn": "sensor.lixee_ccasn",
  "entite_pref": "sensor.lixee_pref",
  "entite_prm": "sensor.lixee_site_id",
  "nom_capteur": "",
  "nb_jours": 31,
  "publier_capteur": true,
  "publier_statistiques": true,
  "rte_tempo": true,
  "signaux": true,
  "rte_ecowatt_cle": "",
  "mode_demo": false,
  "debug": false
}
EOF
  # Source du ZLinky : Zigbee2MQTT (broker saisi à l'installation) ou Home Assistant
  jq --arg s "$SOURCE" --arg h "${var_z2m_host:-}" --argjson p "${var_z2m_port:-1883}" \
    --arg t "${var_z2m_topic:-zigbee2mqtt/Lixee}" --arg u "${var_z2m_user:-}" --arg m "${var_z2m_password:-}" \
    '. + {source: $s, zlinky_mqtt_hote: $h, zlinky_mqtt_port: $p, zlinky_mqtt_topic: $t,
          zlinky_mqtt_utilisateur: $u, zlinky_mqtt_mot_de_passe: $m, zlinky_mqtt_tls: false}' \
    /data/options.json >/data/options.json.new && mv /data/options.json.new /data/options.json
  chmod 600 /data/options.json
fi
msg_ok "Configured Linky TIC"

msg_info "Creating Linky TIC Service"
cat <<EOF >/etc/systemd/system/linky-tic.service
[Unit]
Description=Linky TIC (TIC du Linky, Tempo, coûts) pour Home Assistant
After=network-online.target postgresql.service
Wants=network-online.target

[Service]
Type=simple
User=root
WorkingDirectory=/data
EnvironmentFile=/opt/linky-tic/.env
ExecStart=/opt/linky-tic/.venv/bin/python -m linky_tic
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now linky-tic
msg_ok "Created Linky TIC Service"

msg_info "Adding Version Info to Login Banner"
cat <<'EOF' >/etc/profile.d/99-linky-tic.sh
if [[ -f /root/.linky-tic ]]; then
  _lt_cur=$(cat /root/.linky-tic)
  _lt_new=$(curl -fsSL --max-time 3 https://api.github.com/repos/Marlboro62/linky-tic-addon/releases/latest 2>/dev/null | grep -m1 '"tag_name"' | cut -d'"' -f4)
  echo -e "    ⚡ Linky TIC : ${_lt_cur#v}"
  if [[ -n "$_lt_new" && "${_lt_new#v}" != "${_lt_cur#v}" ]]; then
    echo -e "    ⬆️  Mise à jour disponible : ${_lt_new#v} (tapez : update)"
  else
    echo -e "    ✅ Linky TIC est à jour"
  fi
  echo -e "    🔧 Réglages : /opt/linky-tic/.env et /data/options.json (puis : systemctl restart linky-tic)"
  echo
  unset _lt_cur _lt_new
fi
EOF
msg_ok "Added Version Info to Login Banner"

motd_ssh
customize
cleanup_lxc
