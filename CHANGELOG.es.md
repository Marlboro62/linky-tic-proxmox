# Registro de cambios

🇫🇷 [Français](CHANGELOG.md) · 🇬🇧 [English](CHANGELOG.en.md) · 🇩🇪 [Deutsch](CHANGELOG.de.md) · 🇪🇸 **Español** · 🇷🇺 [Русский](CHANGELOG.ru.md) · 🇸🇦 [العربية](CHANGELOG.ar.md)

## 0.1.2

- **Copia en un NAS por NFS**: el paquete `libnfs14` se instala con el contenedor, y `update` lo añade en uno existente. El README explica cómo guardar la base por CIFS o NFS con Linky TIC 0.9.11.

## 0.1.1

- **ARM64 verificado** (Pimox, PVE 9.0, Debian 13 arm64): el script ya no pregunta «This script has not been verified on arm64». La ventana «ARM64 SUPPORT» del motor sigue apareciendo.
- **Idioma de los mensajes**: la zona horaria del host sirve de última pista (`Europe/Madrid` → español) cuando ni Proxmox, ni el shell, ni el teclado indican un idioma, como en un Pimox instalado sobre Debian.

## 0.1.0

- **DNS del contenedor fijado en su configuración de Proxmox**: el primer servidor que resuelve de verdad `github.com` entre el DNS del host (un AdGuard o Pi-hole local se sigue usando) y luego tu router, con `1.1.1.1` de respaldo. Sin este ajuste, el contenedor tomaba el DNS del host en cada arranque: si no respondía desde el contenedor, tras un reinicio ya no se resolvía ningún nombre, aunque la instalación hubiera funcionado. `var_ns="…"` elige otro DNS, `var_ns=""` conserva el del host. Para un contenedor ya instalado: ver «Solución de problemas» en el README.
- **Mensajes en el idioma de Proxmox**: francés, inglés, alemán, español, ruso o árabe, según el idioma de la interfaz de Proxmox, si no el del shell, si no el teclado; inglés por defecto, `LINKY_TIC_LANG=…` para forzarlo. El mensaje de inicio de sesión del contenedor y el comando `update` conservan el idioma elegido en la instalación. Los mensajes del motor community-scripts siguen en inglés.

## 0.1.0-beta4

- **Corregido**: la instalación fallaba con «install/linkytic-install.sh is not in …». El motor de community-scripts deriva el nombre de los ficheros del de la aplicación («Linky TIC» → `linkytic`): los scripts se llaman ahora `ct/linkytic.sh`, `install/linkytic-install.sh` y `json/linkytic.json`. Nuevo comando de instalación en el README.

## 0.1.0-beta3

- **Instalación sin ninguna pregunta.** La fuente del ZLinky (Zigbee2MQTT: bróker, topic, credenciales; o Home Assistant) y Home Assistant (opcional) se ajustan después en la pestaña **Configuration** de la interfaz, abierta automáticamente mientras no haya nada ajustado, con botones para probar el bróker y Home Assistant (Linky TIC 0.7.0 o posterior).

## 0.1.0-beta2

- **El ZLinky se lee directamente en Zigbee2MQTT**: el script pide el bróker MQTT, su puerto, el topic del ZLinky (`zigbee2mqtt/Lixee` por defecto) y sus credenciales, y ajusta Linky TIC a la fuente `mqtt` (Linky TIC 0.6.0 o posterior).
- **Home Assistant pasa a ser opcional**: la dirección y el token sirven para el sensor, las estadísticas de Energía y las notificaciones; sin ellos, las entidades llegan por la exportación MQTT con descubrimiento.
- Sin bróker ni Home Assistant, la instalación se detiene con un mensaje (Linky TIC no tendría datos).

## 0.1.0-beta1

Primera versión del script de instalación Proxmox (LXC) de Linky TIC, siguiendo el modelo de myelectricaldata-proxmox:
- contenedor **Debian 13** no privilegiado (1 núcleo, 1 GB de RAM, 4 GB de disco), motor [community-scripts](https://community-scripts.org/);
- PostgreSQL 17, Python 3.12 (uv) y la **última versión** de [Linky TIC](https://github.com/Marlboro62/linky-tic-addon), servicio systemd `linky-tic`;
- ajustes: dirección de Home Assistant y token de larga duración (`/opt/linky-tic/.env`), opciones de Linky TIC (`/data/options.json`);
- comando `update`: nueva versión de Linky TIC, ajustes y base conservados; versión y actualización disponible en el mensaje de inicio de sesión.
