<p align="center">
  🇫🇷 <a href="README.md">Français</a> · 🇬🇧 <strong>English</strong> · 🇩🇪 <a href="README.de.md">Deutsch</a> · 🇪🇸 <a href="README.es.md">Español</a> · 🇷🇺 <a href="README.ru.md">Русский</a> · 🇸🇦 <a href="README.ar.md">العربية</a>
</p>

<p>
  ☕ <strong>If this script is useful to you, you can support the project:</strong>
</p>

<div style="white-space: nowrap; line-height: 0;">
  <a
    href="https://www.buymeacoffee.com/Marlboro62"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://img.buymeacoffee.com/button-api/?text=Buy%20me%20a%20coffee&emoji=%E2%98%95&slug=Marlboro62&button_colour=FF5F5F&font_colour=ffffff&font_family=Cookie&outline_colour=000000&coffee_colour=FFDD00"
    alt="Buy me a coffee"
    height="45"
    style="display: block; border: 0;"
  ></a>&nbsp;&nbsp;<a
    href="https://ko-fi.com/M4M2QL45X"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://storage.ko-fi.com/cdn/kofi6.png?v=6"
    alt="Support the project on Ko-fi"
    height="45"
    style="display: block; border: 0;"
  ></a>
</div>

# Linky TIC — Proxmox (LXC) install script

[![Script version](https://img.shields.io/badge/script-0.1.2-brightgreen.svg)](CHANGELOG.en.md)
[![License](https://img.shields.io/badge/license-personal%20use-lightgrey.svg)](LICENSE)
[![Live demo](https://img.shields.io/badge/demo-online-4ade80.svg)](https://marlboro62.github.io/linky-tic-addon/demo/)

Installs **[Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.en.md)** in a Proxmox LXC container, in **a single command**, without Docker: for Home Assistant **Container** or **Core**, or to keep Linky TIC outside Home Assistant OS.

Linky TIC tracks your Tempo consumption **from the Linky meter's TIC alone** (LiXee ZLinky): daily consumption, off-peak and peak hours per colour, costs, instalments and adjustment, offer comparison, grid signals (Tempo, EJP, PP days, EcoWatt, carbon), notifications, MQTT export with Home Assistant discovery, InfluxDB, VictoriaMetrics and Grafana. [Try the live demo](https://marlboro62.github.io/linky-tic-addon/demo/).

> **About this translation.** Linky is the smart meter of the French grid operator Enedis, and Linky TIC targets French electricity offers. **The Linky TIC interface is in French**; tab and button names are given below in French, in bold.

> With **Home Assistant OS**, prefer the [add-on](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.en.md): it installs from the Add-on store and shows in the sidebar.

---

## Installation

The animated tutorial below shows the whole install, from the Proxmox shell to the first data (1 min, captions in French):

![Tutoriel : installation de Linky TIC sur Proxmox](docs/tuto-installation.gif)

In the **Proxmox host shell** (not inside a container):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/ct/linkytic.sh)"
```

The installation asks **no questions**. It creates an unprivileged **Debian 13** container (1 core, 1 GB RAM, 4 GB disk), then installs PostgreSQL 17, Python 3.12 (uv), the **latest published release of Linky TIC** and its service. The engine is the [community-scripts](https://community-scripts.org/) one: you get the usual *Default* / *Advanced* choice (ID, storage, network…).

When it finishes, open **`http://<container IP>:8099`**: the **⚙️ Configuration** tab opens and asks:
1. **where to read the ZLinky**: **Zigbee2MQTT** (the broker it publishes to, for example `192.168.1.9`, its port, the `zigbee2mqtt/Lixee` topic and, if needed, user and password), or **Home Assistant entities**;
2. **Home Assistant, optional** with Zigbee2MQTT: its address and a **long-lived access token** (profile › Security › Long-lived access tokens). They are used for the content-card-linky sensor, Energy statistics per colour and notifications.

The **Tester le broker** (waits for a ZLinky message) and **Tester Home Assistant** buttons check the settings; **Enregistrer et redémarrer** applies them. The tab stays available to change them later.

> ⚠️ The interface has **no password** (in Home Assistant OS, Home Assistant protects the panel): keep the container on your local network.

**Message language**: the script speaks French, English, German, Spanish, Russian or Arabic according to the Proxmox web UI language (Datacenter › Options › Language), otherwise the shell locale, otherwise the keyboard layout, otherwise the time zone (`Europe/Paris` → French); English by default. To force it: `LINKY_TIC_LANG=en` before the command (`fr`, `en`, `de`, `es`, `ru`, `ar`). The community-scripts engine's own messages stay in English.

## Configuration

The ZLinky source and Home Assistant are set in the interface's **Configuration** tab. The other Linky TIC options (entities with the Home Assistant source, `nb_jours`, `rte_tempo`, `signaux`, `rte_ecowatt_cle`…) are in **`/data/options.json`**, with the same names as in the add-on.

After a change:

```bash
systemctl restart linky-tic
```

Everything else is set in the interface, as in the add-on: offer and prices, instalments, exports, MQTT, notifications, backups. See the [Linky TIC documentation](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.en.md).

**Entities in Home Assistant**: enable the **MQTT export with discovery** (**Exports** tab). There is no Supervisor in a container: untick **Broker de Home Assistant** and enter your broker (often the same as Zigbee2MQTT's). Home Assistant then creates the "Linky TIC" device and its entities, even without a token.

## Differences from the add-on

| | Add-on (Home Assistant OS) | LXC (this script) |
|---|---|---|
| Interface | Sidebar panel (ingress), protected by Home Assistant | `http://<IP>:8099`, no password (local network). To get it in Home Assistant: **Settings › Dashboards › Add › Webpage** |
| Reading the ZLinky | Home Assistant entities (or Zigbee2MQTT with `source: mqtt`) | **Zigbee2MQTT**, directly (or Home Assistant entities) |
| Connection to Home Assistant | Automatic (Supervisor) | Optional: address and long-lived token, entered in the Configuration tab |
| MQTT broker | Home Assistant's Mosquitto, automatic credentials | Entered in the MQTT card (host, port, credentials) |
| Backups | Home Assistant backups, hot | Proxmox container backups (vzdump), plus the export and WebDAV upload of the **État** tab |
| Restart on failure | Supervisor watchdog | systemd service (`Restart=always`) |
| Updates | Home Assistant Add-on store | `update` command in the container (latest Linky TIC release) |

Calculations, database, exports and notifications are **the same**: it is the same application.

## Updating

In the container console:

```bash
update
```

The login banner shows the installed version and whether a new Linky TIC release is available. The database, `/opt/linky-tic/.env` and `/data` are kept.

## Troubleshooting: no name resolves any more

Symptom: `update` shows "cannot resolve api.github.com" or "Could not resolve host". The container has no DNS any more: without a setting it takes the Proxmox host's DNS at every start, and that one may not answer from the container.

Since version 0.1.0 the script sets the DNS in the container's configuration: the first server that actually resolves `github.com` among the host's DNS (a local AdGuard or Pi-hole stays in use) then your router, with `1.1.1.1` as a fallback. For a container installed before, in the **Proxmox host shell**:

```bash
pct set ID --nameserver "192.168.1.1 1.1.1.1"   # ID = container number, 192.168.1.1 = your router
pct reboot ID
```

Or in the Proxmox interface: container › **DNS** › **DNS server**. To choose the DNS yourself at install time: `var_ns="…"` before the command; `var_ns=""` keeps the host's.

## Back up the database to a NAS (CIFS or NFS)

Nothing has to be mounted on the host: Linky TIC (0.9.11 or later) connects directly. In the **État** tab, “Sauvegarder la base” card, add a destination and click **Tester**:

- **CIFS / SMB** : `\\192.168.1.22\Partage\linky_tic`, with a user and password
- **NFS** : `192.168.1.22:/volume1/Partage/linky_tic` (the server must allow the container's IP address to read and write)

NFS needs the `libnfs14` package: it is installed with the container, and added by `update` on an existing one.

## Useful commands

```bash
systemctl status linky-tic            # service status
journalctl -u linky-tic -f            # live log
```

## How it works

- [`ct/linkytic.sh`](ct/linkytic.sh): Proxmox host script (container creation, update).
- [`install/linkytic-install.sh`](install/linkytic-install.sh): installation inside the container (PostgreSQL 17, database, Python 3.12, Linky TIC, settings, systemd service).
- [`json/linkytic.json`](json/linkytic.json): script card in community-scripts format.
- The application is downloaded from the **releases** of the [linky-tic-addon](https://github.com/Marlboro62/linky-tic-addon) repository (the Python code, not the add-on): this repository only contains the scripts.

---

## Support and license

Feedback is welcome in the [issues](https://github.com/Marlboro62/linky-tic-proxmox/issues). If the script helps you, a [coffee](https://www.buymeacoffee.com/Marlboro62) or a [Ko-fi](https://ko-fi.com/M4M2QL45X) is always appreciated.

License: proprietary, all rights reserved. Personal, non-commercial use is allowed; any other use (modification, redistribution, reuse of the code, commercial use) requires the author's written permission. Details and history in [LICENSE](LICENSE) (in French). Unofficial project, not affiliated with Proxmox, Enedis, RTE, EDF or LiXee.
