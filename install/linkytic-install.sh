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

# Language of this script's messages, chosen on the Proxmox host by ct/linkytic.sh (LINKY_TIC_LANG); kept in
# /root/.linky-tic-lang for `update` and the login banner.
case "${LINKY_TIC_LANG:-en}" in fr | en | de | es | ru | ar) LT_LANG="${LINKY_TIC_LANG:-en}" ;; *) LT_LANG=en ;; esac
echo "$LT_LANG" >/root/.linky-tic-lang
case "$LT_LANG" in fr) _lt_i=1 ;; de) _lt_i=2 ;; es) _lt_i=3 ;; ru) _lt_i=4 ;; ar) _lt_i=5 ;; *) _lt_i=0 ;; esac
# _lt_t "English" "Français" "Deutsch" "Español" "Русский" "العربية"
_lt_t() {
  local m=("$@")
  printf '%s' "${m[_lt_i]:-$1}"
}

msg_info "$(_lt_t "Installing Dependencies" "Installation des dépendances" "Abhängigkeiten werden installiert" "Instalando dependencias" "Установка зависимостей" "تثبيت الاعتماديات")"
$STD apt install -y git libnfs14 # libnfs14 : copie de la base sur un partage NFS
msg_ok "$(_lt_t "Installed Dependencies" "Dépendances installées" "Abhängigkeiten installiert" "Dependencias instaladas" "Зависимости установлены" "تم تثبيت الاعتماديات")"

PG_VERSION="17" setup_postgresql
PG_DB_NAME="linky_tic" PG_DB_USER="linky_tic" setup_postgresql_db
PYTHON_VERSION="3.12" setup_uv

fetch_and_deploy_gh_release "linky-tic" "Marlboro62/linky-tic-addon" "tarball"

msg_info "$(_lt_t "Installing Linky TIC" "Installation de Linky TIC" "Linky TIC wird installiert" "Instalando Linky TIC" "Установка Linky TIC" "تثبيت Linky TIC")"
cd /opt/linky-tic
$STD uv venv --python 3.12 /opt/linky-tic/.venv
$STD uv pip install --python /opt/linky-tic/.venv/bin/python /opt/linky-tic/linky_tic/app
msg_ok "$(_lt_t "Installed Linky TIC" "Linky TIC installé" "Linky TIC installiert" "Linky TIC instalado" "Linky TIC установлен" "تم تثبيت Linky TIC")"

msg_info "$(_lt_t "Configuring Linky TIC" "Configuration de Linky TIC" "Linky TIC wird konfiguriert" "Configurando Linky TIC" "Настройка Linky TIC" "إعداد Linky TIC")"
cat <<EOF >/opt/linky-tic/.env
# Linky TIC : base et environnement. La source du ZLinky et Home Assistant se règlent dans l'interface (onglet
# Configuration) : ils sont enregistrés dans /data/options.json.
DATABASE_URL=postgresql://${PG_DB_USER}:${PG_DB_PASS}@127.0.0.1:5432/${PG_DB_NAME}
PG_BIN=/usr/lib/postgresql/17/bin
PORT_WEB=8099
TZ=Europe/Paris
PYTHONUNBUFFERED=1
EOF
chmod 600 /opt/linky-tic/.env
# Données de l'application (options, catalogue des offres, sauvegardes) : /data, comme dans l'add-on
mkdir -p /data/sauvegardes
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
  chmod 600 /data/options.json
fi
msg_ok "$(_lt_t "Configured Linky TIC" "Linky TIC configuré" "Linky TIC konfiguriert" "Linky TIC configurado" "Linky TIC настроен" "تم إعداد Linky TIC")"

msg_info "$(_lt_t "Creating Linky TIC Service" "Création du service Linky TIC" "Linky-TIC-Dienst wird erstellt" "Creando el servicio Linky TIC" "Создание службы Linky TIC" "إنشاء خدمة Linky TIC")"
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
msg_ok "$(_lt_t "Created Linky TIC Service" "Service Linky TIC créé" "Linky-TIC-Dienst erstellt" "Servicio Linky TIC creado" "Служба Linky TIC создана" "تم إنشاء خدمة Linky TIC")"

msg_info "$(_lt_t "Adding Version Info to Login Banner" "Ajout de la version au message de connexion" "Versionsinfo wird zur Anmeldemeldung hinzugefügt" "Añadiendo la versión al mensaje de inicio de sesión" "Добавление версии в приветствие при входе" "إضافة معلومات الإصدار إلى رسالة تسجيل الدخول")"
cat <<'EOF' >/etc/profile.d/99-linky-tic.sh
if [[ -f /root/.linky-tic ]]; then
  # Même présentation que les lignes OS, Hostname et IP Address du moteur : 2 espaces, emoji, 2 espaces, libellé jaune, valeur verte
  _lt_y='\033[33m' _lt_g='\033[1;92m' _lt_c='\033[m'
  case "$(cat /root/.linky-tic-lang 2>/dev/null)" in
  fr) _lt_m=("Mise à jour disponible :" "tapez :" "Linky TIC est à jour" "Réglages :" "onglet Configuration de l'interface") ;;
  de) _lt_m=("Update verfügbar:" "eingeben:" "Linky TIC ist aktuell" "Einstellungen:" "Tab Configuration der Oberfläche") ;;
  es) _lt_m=("Actualización disponible:" "escribe:" "Linky TIC está actualizado" "Ajustes:" "pestaña Configuration de la interfaz") ;;
  ru) _lt_m=("Доступно обновление:" "введите:" "Linky TIC: последняя версия" "Настройки:" "вкладка Configuration интерфейса") ;;
  ar) _lt_m=("يتوفر تحديث:" "اكتب:" "Linky TIC محدَّث" "الإعدادات:" "تبويب Configuration في الواجهة") ;;
  *) _lt_m=("Update available:" "type:" "Linky TIC is up to date" "Settings:" "Configuration tab of the interface") ;;
  esac
  _lt_cur=$(cat /root/.linky-tic)
  _lt_new=$(curl -fsSL --max-time 3 https://api.github.com/repos/Marlboro62/linky-tic-addon/releases/latest 2>/dev/null | grep -m1 '"tag_name"' | cut -d'"' -f4)
  echo -e "  ⚡  ${_lt_y}Linky TIC: ${_lt_g}${_lt_cur#v}${_lt_c}"
  if [[ -n "$_lt_new" && "${_lt_new#v}" != "${_lt_cur#v}" ]]; then
    echo -e "  ⬆️  ${_lt_y}${_lt_m[0]} ${_lt_g}${_lt_new#v} ${_lt_y}(${_lt_m[1]} ${_lt_g}update${_lt_y})${_lt_c}"
  else
    echo -e "  ✅  ${_lt_g}${_lt_m[2]}${_lt_c}"
  fi
  echo -e "  🔧  ${_lt_y}${_lt_m[3]} ${_lt_g}${_lt_m[4]} (http://$(hostname -I | awk '{print $1}'):8099)${_lt_c}"
  echo
  unset _lt_cur _lt_new _lt_m _lt_y _lt_g _lt_c
fi
EOF
msg_ok "$(_lt_t "Added Version Info to Login Banner" "Version ajoutée au message de connexion" "Versionsinfo zur Anmeldemeldung hinzugefügt" "Versión añadida al mensaje de inicio de sesión" "Версия добавлена в приветствие при входе" "تمت إضافة معلومات الإصدار إلى رسالة تسجيل الدخول")"

motd_ssh
customize
cleanup_lxc
