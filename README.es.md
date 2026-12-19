<p align="center">
  🇫🇷 <a href="README.md">Français</a> · 🇬🇧 <a href="README.en.md">English</a> · 🇩🇪 <a href="README.de.md">Deutsch</a> · 🇪🇸 <strong>Español</strong> · 🇷🇺 <a href="README.ru.md">Русский</a> · 🇸🇦 <a href="README.ar.md">العربية</a>
</p>

<p>
  ☕ <strong>Si este script te resulta útil, puedes apoyar el proyecto:</strong>
</p>

<div style="white-space: nowrap; line-height: 0;">
  <a
    href="https://www.buymeacoffee.com/Marlboro62"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://img.buymeacoffee.com/button-api/?text=Buy%20me%20a%20coffee&emoji=%E2%98%95&slug=Marlboro62&button_colour=FF5F5F&font_colour=ffffff&font_family=Cookie&outline_colour=000000&coffee_colour=FFDD00"
    alt="Invítame a un café"
    height="45"
    style="display: block; border: 0;"
  ></a>&nbsp;&nbsp;<a
    href="https://ko-fi.com/M4M2QL45X"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://storage.ko-fi.com/cdn/kofi6.png?v=6"
    alt="Apoyar el proyecto en Ko-fi"
    height="45"
    style="display: block; border: 0;"
  ></a>
</div>

# Linky TIC — Script de instalación para Proxmox (LXC)

[![Versión del script](https://img.shields.io/badge/script-0.1.2-brightgreen.svg)](CHANGELOG.es.md)
[![Licencia](https://img.shields.io/badge/licencia-uso%20personal-lightgrey.svg)](LICENSE)
[![Demo en línea](https://img.shields.io/badge/demo-en%20l%C3%ADnea-4ade80.svg)](https://marlboro62.github.io/linky-tic-addon/demo/)

Instala **[Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.es.md)** en un contenedor LXC de Proxmox, con **un solo comando**, sin Docker: para Home Assistant **Container** o **Core**, o para mantener Linky TIC fuera de Home Assistant OS.

Linky TIC sigue tu consumo Tempo **a partir únicamente de la TIC del Linky** (LiXee ZLinky): consumo diario, horas valle y punta por color, costes, cuotas y regularización, comparativa de ofertas, señales de la red (Tempo, EJP, días PP, EcoWatt, carbono), notificaciones, exportación MQTT con descubrimiento de Home Assistant, InfluxDB, VictoriaMetrics y Grafana. [Prueba la demo en línea](https://marlboro62.github.io/linky-tic-addon/demo/).

> **Sobre esta traducción.** Linky es el contador inteligente del gestor de red francés Enedis, y Linky TIC está pensado para las tarifas eléctricas francesas. **La interfaz de Linky TIC está en francés**; los nombres de pestañas y botones se indican abajo en francés y en negrita.

> Con **Home Assistant OS**, mejor el [complemento](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.es.md): se instala desde la Tienda de complementos y aparece en la barra lateral.

---

## Instalación

El tutorial animado de abajo muestra toda la instalación, del shell de Proxmox a los primeros datos (1 min, textos en francés):

![Tutoriel : installation de Linky TIC sur Proxmox](docs/tuto-installation.gif)

En el **shell del host Proxmox** (no dentro de un contenedor):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/ct/linkytic.sh)"
```

La instalación **no hace ninguna pregunta**. Crea un contenedor **Debian 13** no privilegiado (1 núcleo, 1 GB de RAM, 4 GB de disco) e instala en él PostgreSQL 17, Python 3.12 (uv), la **última versión publicada de Linky TIC** y su servicio. El motor es el de los [community-scripts](https://community-scripts.org/): encontrarás la elección habitual *Default* / *Advanced* (ID, almacenamiento, red…).

Al terminar, abre **`http://<IP del contenedor>:8099`**: se abre la pestaña **⚙️ Configuration** y pregunta:
1. **dónde leer el ZLinky**: **Zigbee2MQTT** (el bróker donde publica, por ejemplo `192.168.1.9`, su puerto, el topic `zigbee2mqtt/Lixee` y, si hace falta, usuario y contraseña), o las **entidades de Home Assistant**;
2. **Home Assistant, opcional** con Zigbee2MQTT: su dirección y un **token de acceso de larga duración** (perfil › Seguridad › Tokens de acceso de larga duración). Sirven para el sensor de la tarjeta content-card-linky, las estadísticas de Energía por color y las notificaciones.

Los botones **Tester le broker** (espera un mensaje del ZLinky) y **Tester Home Assistant** comprueban los ajustes; **Enregistrer et redémarrer** los aplica. La pestaña sigue disponible para cambiarlos después.

> ⚠️ La interfaz **no tiene contraseña** (en Home Assistant OS, es Home Assistant quien protege el panel): mantén el contenedor en tu red local.

**Idioma de los mensajes**: el script habla francés, inglés, alemán, español, ruso o árabe según el idioma de la interfaz de Proxmox (Datacenter › Opciones › Idioma), si no el locale del shell, si no la distribución del teclado, si no la zona horaria (`Europe/Madrid` → español); inglés por defecto. Para forzarlo: `LINKY_TIC_LANG=es` delante del comando (`fr`, `en`, `de`, `es`, `ru`, `ar`). Los mensajes del motor community-scripts siguen en inglés.

## Configuración

La fuente del ZLinky y Home Assistant se ajustan en la pestaña **Configuration** de la interfaz. Las demás opciones de Linky TIC (entidades con la fuente Home Assistant, `nb_jours`, `rte_tempo`, `signaux`, `rte_ecowatt_cle`…) están en **`/data/options.json`**, con los mismos nombres que en el complemento.

Tras un cambio:

```bash
systemctl restart linky-tic
```

Todo lo demás se ajusta en la interfaz, como en el complemento: oferta y precios, cuotas, exportaciones, MQTT, notificaciones, copias de seguridad. Consulta la [documentación de Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.es.md).

**Entidades en Home Assistant**: activa la **exportación MQTT con descubrimiento** (pestaña **Exports**). En un contenedor no hay Supervisor: desmarca **Broker de Home Assistant** e introduce tu bróker (a menudo el mismo que el de Zigbee2MQTT). Home Assistant crea entonces el dispositivo «Linky TIC» y sus entidades, incluso sin token.

## Diferencias con el complemento

| | Complemento (Home Assistant OS) | LXC (este script) |
|---|---|---|
| Interfaz | Panel de la barra lateral (ingress), protegido por Home Assistant | `http://<IP>:8099`, sin contraseña (red local). Para tenerla en Home Assistant: **Ajustes › Paneles › Añadir › Página web** |
| Lectura del ZLinky | Entidades de Home Assistant (o Zigbee2MQTT con `source: mqtt`) | **Zigbee2MQTT**, directamente (o entidades de Home Assistant) |
| Conexión a Home Assistant | Automática (Supervisor) | Opcional: dirección y token de larga duración, introducidos en la pestaña Configuration |
| Bróker MQTT | Mosquitto de Home Assistant, credenciales automáticas | Introducido en la tarjeta MQTT (host, puerto, credenciales) |
| Copias de seguridad | Copias de Home Assistant, en caliente | Copias de Proxmox del contenedor (vzdump), más la exportación y el envío WebDAV de la pestaña **État** |
| Reinicio en caso de fallo | Watchdog del Supervisor | Servicio systemd (`Restart=always`) |
| Actualizaciones | Tienda de complementos de Home Assistant | Comando `update` en el contenedor (última versión de Linky TIC) |

Los cálculos, la base, las exportaciones y las notificaciones son **los mismos**: es la misma aplicación.

## Actualización

En la consola del contenedor:

```bash
update
```

El mensaje de inicio de sesión indica la versión instalada y si hay una nueva versión de Linky TIC. La base, `/opt/linky-tic/.env` y `/data` se conservan.

## Solución de problemas: ya no se resuelve ningún nombre

Síntoma: `update` muestra «cannot resolve api.github.com» o «Could not resolve host». El contenedor ya no tiene DNS: sin ajuste, toma el del host Proxmox en cada arranque, y este puede no responder desde el contenedor.

Desde la versión 0.1.0 el script fija el DNS en la configuración del contenedor: el primer servidor que resuelve de verdad `github.com` entre el DNS del host (un AdGuard o Pi-hole local se sigue usando) y luego tu router, con `1.1.1.1` de respaldo. Para un contenedor instalado antes, en el **shell del host Proxmox**:

```bash
pct set ID --nameserver "192.168.1.1 1.1.1.1"   # ID = número del contenedor, 192.168.1.1 = tu router
pct reboot ID
```

O en la interfaz de Proxmox: contenedor › **DNS** › **Servidor DNS**. Para elegir tú el DNS al instalar: `var_ns="…"` delante del comando; `var_ns=""` conserva el del host.

## Guardar la base en un NAS (CIFS o NFS)

No hay que montar nada en el host: Linky TIC (0.9.11 o posterior) se conecta directamente. En la pestaña **État**, tarjeta «Sauvegarder la base», añade un destino y pulsa **Tester**:

- **CIFS / SMB** : `\\192.168.1.22\Partage\linky_tic`, con usuario y contraseña
- **NFS** : `192.168.1.22:/volume1/Partage/linky_tic` (el servidor debe autorizar la dirección IP del contenedor en lectura y escritura)

NFS necesita el paquete `libnfs14`: se instala con el contenedor, y `update` lo añade en uno existente.

## Comandos útiles

```bash
systemctl status linky-tic            # estado del servicio
journalctl -u linky-tic -f            # registro en directo
```

## Funcionamiento

- [`ct/linkytic.sh`](ct/linkytic.sh): script del host Proxmox (creación del contenedor, actualización).
- [`install/linkytic-install.sh`](install/linkytic-install.sh): instalación dentro del contenedor (PostgreSQL 17, base, Python 3.12, Linky TIC, ajustes, servicio systemd).
- [`json/linkytic.json`](json/linkytic.json): ficha del script en formato community-scripts.
- La aplicación se descarga de las **releases** del repositorio [linky-tic-addon](https://github.com/Marlboro62/linky-tic-addon) (el código Python, no el complemento): este repositorio solo contiene los scripts.

---

## Apoyo y licencia

Los comentarios son bienvenidos en las [issues](https://github.com/Marlboro62/linky-tic-proxmox/issues). Si el script te resulta útil, un [café](https://www.buymeacoffee.com/Marlboro62) o un [Ko-fi](https://ko-fi.com/M4M2QL45X) siempre se agradecen.

Licencia: propietaria, todos los derechos reservados. Se permite el uso personal y no comercial; cualquier otro uso (modificación, redistribución, reutilización del código, uso comercial) requiere el permiso por escrito del autor. Detalles e historial en [LICENSE](LICENSE) (en francés). Proyecto no oficial, sin relación con Proxmox, Enedis, RTE, EDF ni LiXee.
