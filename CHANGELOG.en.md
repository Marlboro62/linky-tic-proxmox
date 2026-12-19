# Changelog

🇫🇷 [Français](CHANGELOG.md) · 🇬🇧 **English** · 🇩🇪 [Deutsch](CHANGELOG.de.md) · 🇪🇸 [Español](CHANGELOG.es.md) · 🇷🇺 [Русский](CHANGELOG.ru.md) · 🇸🇦 [العربية](CHANGELOG.ar.md)

## 0.1.2

- **Backup to a NAS over NFS**: the `libnfs14` package is installed with the container, and added by `update` on an existing one. The README explains how to back up the database over CIFS or NFS with Linky TIC 0.9.11.

## 0.1.1

- **ARM64 verified** (Pimox, PVE 9.0, Debian 13 arm64): the script no longer asks "This script has not been verified on arm64". The engine's "ARM64 SUPPORT" window still shows.
- **Message language**: the host's time zone is the last hint (`Europe/Paris` → French) when neither Proxmox, the shell nor the keyboard gives a language, as on a Pimox installed on top of Debian.

## 0.1.0

- **Container DNS set in its Proxmox configuration**: the first server that actually resolves `github.com` among the host's DNS (a local AdGuard or Pi-hole stays in use) then your router, with `1.1.1.1` as a fallback. Without it the container took the host's DNS at every start: if that one did not answer from the container, no name resolved any more after a reboot, even when the install had worked. `var_ns="…"` picks another DNS, `var_ns=""` keeps the host's. For a container already installed: see "Troubleshooting" in the README.
- **Messages in the Proxmox language**: French, English, German, Spanish, Russian or Arabic, from the Proxmox web UI language, otherwise the shell locale, otherwise the keyboard; English by default, `LINKY_TIC_LANG=…` to force it. The container's login banner and the `update` command keep the language chosen at install. The community-scripts engine's own messages stay in English.

## 0.1.0-beta4

- **Fixed**: installation failed with "install/linkytic-install.sh is not in …". The community-scripts engine derives file names from the application name ("Linky TIC" → `linkytic`): the scripts are now called `ct/linkytic.sh`, `install/linkytic-install.sh` and `json/linkytic.json`. New install command in the README.

## 0.1.0-beta3

- **Installation with no questions at all.** The ZLinky source (Zigbee2MQTT: broker, topic, credentials; or Home Assistant) and Home Assistant (optional) are then set in the interface's **Configuration** tab, opened automatically as long as nothing is set, with buttons to test the broker and Home Assistant (Linky TIC 0.7.0 or later).

## 0.1.0-beta2

- **The ZLinky is read directly from Zigbee2MQTT**: the script asks for the MQTT broker, its port, the ZLinky topic (`zigbee2mqtt/Lixee` by default) and its credentials, and sets Linky TIC to the `mqtt` source (Linky TIC 0.6.0 or later).
- **Home Assistant becomes optional**: address and token are used for the sensor, Energy statistics and notifications; without them, entities arrive through the MQTT export with discovery.
- With neither broker nor Home Assistant, installation stops with a message (Linky TIC would have no data).

## 0.1.0-beta1

First version of the Proxmox (LXC) install script for Linky TIC, modelled on myelectricaldata-proxmox:
- unprivileged **Debian 13** container (1 core, 1 GB RAM, 4 GB disk), [community-scripts](https://community-scripts.org/) engine;
- PostgreSQL 17, Python 3.12 (uv) and the **latest release** of [Linky TIC](https://github.com/Marlboro62/linky-tic-addon), systemd service `linky-tic`;
- settings: Home Assistant address and long-lived token (`/opt/linky-tic/.env`), Linky TIC options (`/data/options.json`);
- `update` command: new Linky TIC release, settings and database kept; version and available update shown in the login banner.
