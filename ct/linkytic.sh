#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

# Copyright (c) 2026 Marlboro62
# Engine: community-scripts ORG (https://github.com/community-scripts/core)
# License: MIT | https://github.com/Marlboro62/linky-tic-proxmox/raw/main/LICENSE
# Source: https://github.com/Marlboro62/linky-tic-addon

APP="Linky TIC"
# ASCII title: the engine looks for it in its own repository (headers/ct/linkytic), where it does not exist yet, and
# curl printed two « 404 » lines before the screen was cleared. Writing it into the engine's cache first avoids the
# download and shows a real title instead of the generic « Community Scripts » one.
_lt_hdr="$(declare -f community_scripts_dir >/dev/null 2>&1 && community_scripts_dir || echo /usr/local/community-scripts)/headers/ct/linkytic"
if [[ ! -s "$_lt_hdr" ]] && mkdir -p "${_lt_hdr%/*}" 2>/dev/null; then
  cat <<'EOF' >"$_lt_hdr" 2>/dev/null || rm -f "$_lt_hdr"
    __    _       __            ________________
   / /   (_)___  / /____  __   /_  __/  _/ ____/
  / /   / / __ \/ //_/ / / /    / /  / // /
 / /___/ / / / / ,< / /_/ /    / / _/ // /___
/_____/_/_/ /_/_/|_|\__, /    /_/ /___/\____/
                   /____/
EOF
fi
unset _lt_hdr
var_tags="${var_tags:-energy;linky;tempo;home-automation}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-1024}"
var_disk="${var_disk:-4}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_unprivileged="${var_unprivileged:-1}"
var_arm64="${var_arm64:-yes}" # verified on Pimox (PVE 9.0, Debian 13 arm64)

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

# Language of this script's own messages (the engine's stay in English): fr, en, de, es, ru or ar.
# LINKY_TIC_LANG="…" overrides it; otherwise, in order: the language chosen at install (/root/.linky-tic-lang, inside
# the container for `update`), the Proxmox web UI language (/etc/pve/datacenter.cfg), the shell locale when it is not
# English, the Proxmox keyboard layout, the time zone (Europe/Paris → fr…). English when nothing matches. Exported:
# the install script reads it.
_lt_lang() {
  local l n=0
  for l in "${LINKY_TIC_LANG:-}" "$(cat /root/.linky-tic-lang 2>/dev/null)" \
    "$(awk -F': *' '$1 == "language" {print $2}' /etc/pve/datacenter.cfg 2>/dev/null)" \
    "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" \
    "$(awk -F': *' '$1 == "keyboard" {print $2}' /etc/pve/datacenter.cfg 2>/dev/null)"; do
    n=$((n + 1))
    case "${l,,}" in
    fr* | de* | es* | ru* | ar*) l="${l,,}" && echo "${l:0:2}" && return ;;
    en*) ((n <= 3)) && echo en && return ;; # an English locale or keyboard is often only the default
    esac
  done
  case "$( (timedatectl show -p Timezone --value || cat /etc/timezone || readlink /etc/localtime) 2>/dev/null | head -n 1)" in
  *Europe/Paris | *Europe/Monaco | *Europe/Brussels | *Europe/Luxembourg | *Indian/Reunion | *Indian/Mayotte | \
    *America/Martinique | *America/Guadeloupe | *America/Cayenne | *America/Miquelon | *Pacific/Noumea | *Pacific/Tahiti) echo fr ;;
  *Europe/Berlin | *Europe/Vienna | *Europe/Zurich | *Europe/Busingen | *Europe/Vaduz) echo de ;;
  *Europe/Madrid | *Atlantic/Canary | *Africa/Ceuta | *America/Mexico_City | *America/Bogota | *America/Lima | \
    *America/Santiago | *America/Caracas | *America/Montevideo | *America/Argentina/*) echo es ;;
  *Europe/Moscow | *Europe/Kaliningrad | *Europe/Samara | *Europe/Volgograd | *Europe/Minsk | *Asia/Yekaterinburg | \
    *Asia/Omsk | *Asia/Novosibirsk | *Asia/Krasnoyarsk | *Asia/Irkutsk | *Asia/Yakutsk | *Asia/Vladivostok) echo ru ;;
  *Asia/Riyadh | *Asia/Dubai | *Asia/Qatar | *Asia/Kuwait | *Asia/Bahrain | *Asia/Muscat | *Asia/Aden | *Asia/Baghdad | \
    *Asia/Amman | *Asia/Beirut | *Asia/Damascus | *Africa/Cairo | *Africa/Algiers | *Africa/Casablanca | *Africa/Tunis | \
    *Africa/Tripoli | *Africa/Khartoum) echo ar ;;
  *) echo en ;;
  esac
}
LINKY_TIC_LANG="$(_lt_lang)"
export LINKY_TIC_LANG
unset -f _lt_lang
case "$LINKY_TIC_LANG" in fr) _lt_i=1 ;; de) _lt_i=2 ;; es) _lt_i=3 ;; ru) _lt_i=4 ;; ar) _lt_i=5 ;; *) _lt_i=0 ;; esac
# _lt_t "English" "Français" "Deutsch" "Español" "Русский" "العربية"
_lt_t() {
  local m=("$@")
  printf '%s' "${m[_lt_i]:-$1}"
}

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -d /opt/linky-tic ]]; then
    msg_error "$(_lt_t "No ${APP} Installation Found!" "Aucune installation de ${APP} trouvée !" "Keine ${APP}-Installation gefunden!" "¡No se encontró ninguna instalación de ${APP}!" "Установка ${APP} не найдена!" "لم يُعثر على أي تثبيت لـ ${APP}!")"
    exit
  fi

  # Message de connexion : repris du script d'installation, pour que les conteneurs existants suivent ses évolutions
  _lt_ban=$(curl -fsSL --max-time 10 https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/install/linkytic-install.sh 2>/dev/null |
    sed -n "/^cat <<'EOF' >\/etc\/profile.d\/99-linky-tic.sh$/,/^EOF$/p" | sed '1d;$d')
  if [[ "$_lt_ban" == *"Linky TIC"* ]]; then printf '%s\n' "$_lt_ban" >/etc/profile.d/99-linky-tic.sh; fi
  unset _lt_ban

  if check_for_gh_release "linky-tic" "Marlboro62/linky-tic-addon"; then
    msg_info "$(_lt_t "Stopping Linky TIC" "Arrêt de Linky TIC" "Linky TIC wird gestoppt" "Deteniendo Linky TIC" "Остановка Linky TIC" "إيقاف Linky TIC")"
    systemctl stop linky-tic
    msg_ok "$(_lt_t "Stopped Linky TIC" "Linky TIC arrêté" "Linky TIC gestoppt" "Linky TIC detenido" "Linky TIC остановлен" "تم إيقاف Linky TIC")"

    create_backup /opt/linky-tic/.env

    CLEAN_INSTALL=1 fetch_and_deploy_gh_release "linky-tic" "Marlboro62/linky-tic-addon" "tarball"

    restore_backup

    msg_info "$(_lt_t "Updating Linky TIC" "Mise à jour de Linky TIC" "Linky TIC wird aktualisiert" "Actualizando Linky TIC" "Обновление Linky TIC" "تحديث Linky TIC")"
    # Copie de la base sur un partage NFS (Linky TIC 0.9.11) : facultatif, la mise à jour continue sans
    dpkg -s libnfs14 &>/dev/null || { apt-get update && apt-get install -y libnfs14; } &>/dev/null || true
    cd /opt/linky-tic
    $STD uv venv --python 3.12 /opt/linky-tic/.venv
    $STD uv pip install --python /opt/linky-tic/.venv/bin/python /opt/linky-tic/linky_tic/app
    msg_ok "$(_lt_t "Updated Linky TIC" "Linky TIC mis à jour" "Linky TIC aktualisiert" "Linky TIC actualizado" "Linky TIC обновлён" "تم تحديث Linky TIC")"

    msg_info "$(_lt_t "Starting Linky TIC" "Démarrage de Linky TIC" "Linky TIC wird gestartet" "Iniciando Linky TIC" "Запуск Linky TIC" "تشغيل Linky TIC")"
    systemctl start linky-tic
    msg_ok "$(_lt_t "Started Linky TIC" "Linky TIC démarré" "Linky TIC gestartet" "Linky TIC iniciado" "Linky TIC запущен" "تم تشغيل Linky TIC")"
    msg_ok "$(_lt_t "Updated successfully!" "Mise à jour réussie !" "Erfolgreich aktualisiert!" "¡Actualización completada!" "Обновление успешно завершено!" "تم التحديث بنجاح!")"
  fi
  exit
}

start
build_container
description

msg_ok "$(_lt_t "Completed Successfully!" "Terminé avec succès !" "Erfolgreich abgeschlossen!" "¡Completado con éxito!" "Успешно завершено!" "اكتمل بنجاح!")\n"
echo -e "${CREATING}${GN}$(_lt_t "${APP} setup has been successfully initialized!" "L'installation de ${APP} a réussi !" "Die Einrichtung von ${APP} war erfolgreich!" "¡La instalación de ${APP} se ha completado!" "Установка ${APP} успешно выполнена!" "تمت تهيئة ${APP} بنجاح!")${CL}"
echo -e "${INFO}${YW}$(_lt_t "Open the URL below: the Configuration tab asks where to read the ZLinky (Zigbee2MQTT or Home Assistant)" "Ouvrez l'adresse ci-dessous : l'onglet Configuration demande où lire le ZLinky (Zigbee2MQTT ou Home Assistant)" "Öffnen Sie die Adresse unten: Der Tab Configuration fragt, wo der ZLinky gelesen wird (Zigbee2MQTT oder Home Assistant)" "Abre la dirección de abajo: la pestaña Configuration pregunta dónde leer el ZLinky (Zigbee2MQTT o Home Assistant)" "Откройте адрес ниже: вкладка Configuration спросит, откуда читать ZLinky (Zigbee2MQTT или Home Assistant)" "افتح العنوان أدناه: يسأل تبويب Configuration من أين يُقرأ ZLinky (Zigbee2MQTT أو Home Assistant)")${CL}"
echo -e "${INFO}${YW}$(_lt_t "Access it using the following URL:" "Accès par l'adresse suivante :" "Erreichbar unter folgender Adresse:" "Accede con la siguiente dirección:" "Доступ по следующему адресу:" "يمكن الوصول إليه عبر العنوان التالي:")${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:8099${CL}"
