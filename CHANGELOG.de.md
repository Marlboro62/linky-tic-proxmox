# Änderungsprotokoll

🇫🇷 [Français](CHANGELOG.md) · 🇬🇧 [English](CHANGELOG.en.md) · 🇩🇪 **Deutsch** · 🇪🇸 [Español](CHANGELOG.es.md) · 🇷🇺 [Русский](CHANGELOG.ru.md) · 🇸🇦 [العربية](CHANGELOG.ar.md)

## 0.1.2

- **Sicherung auf ein NAS über NFS**: Das Paket `libnfs14` wird mit dem Container installiert und bei bestehenden Containern durch `update` ergänzt. Das README erklärt die Sicherung der Datenbank über CIFS oder NFS mit Linky TIC 0.9.11.

## 0.1.1

- **ARM64 geprüft** (Pimox, PVE 9.0, Debian 13 arm64): Das Skript fragt nicht mehr „This script has not been verified on arm64“. Das Fenster „ARM64 SUPPORT“ der Engine erscheint weiterhin.
- **Sprache der Meldungen**: Die Zeitzone des Hosts dient als letzter Hinweis (`Europe/Berlin` → Deutsch), wenn weder Proxmox noch Shell noch Tastatur eine Sprache angeben, etwa bei einem auf Debian installierten Pimox.

## 0.1.0

- **DNS des Containers in seiner Proxmox-Konfiguration festgelegt**: der erste Server, der `github.com` tatsächlich auflöst, unter dem DNS des Hosts (ein lokales AdGuard oder Pi-hole bleibt in Gebrauch) und dann Ihrem Router, mit `1.1.1.1` als Reserve. Ohne diese Einstellung übernahm der Container bei jedem Start das DNS des Hosts: Antwortete es aus dem Container nicht, wurde nach einem Neustart kein Name mehr aufgelöst, selbst wenn die Installation funktioniert hatte. `var_ns="…"` wählt ein anderes DNS, `var_ns=""` behält das des Hosts. Für einen bereits installierten Container: siehe „Fehlerbehebung“ im README.
- **Meldungen in der Sprache von Proxmox**: Französisch, Englisch, Deutsch, Spanisch, Russisch oder Arabisch, nach der Sprache der Proxmox-Oberfläche, sonst der Shell, sonst der Tastatur; standardmäßig Englisch, `LINKY_TIC_LANG=…` zum Erzwingen. Die Anmeldemeldung des Containers und der Befehl `update` behalten die bei der Installation gewählte Sprache. Die Meldungen der community-scripts-Engine bleiben auf Englisch.

## 0.1.0-beta4

- **Behoben**: Die Installation schlug mit „install/linkytic-install.sh is not in …“ fehl. Die community-scripts-Engine leitet die Dateinamen vom Namen der Anwendung ab („Linky TIC“ → `linkytic`): die Skripte heißen jetzt `ct/linkytic.sh`, `install/linkytic-install.sh` und `json/linkytic.json`. Neuer Installationsbefehl im README.

## 0.1.0-beta3

- **Installation ganz ohne Rückfragen.** Die ZLinky-Quelle (Zigbee2MQTT: Broker, Topic, Zugangsdaten; oder Home Assistant) und Home Assistant (optional) werden danach im Reiter **Configuration** der Oberfläche eingestellt, der automatisch geöffnet wird, solange nichts eingestellt ist, mit Schaltflächen zum Testen von Broker und Home Assistant (Linky TIC 0.7.0 oder neuer).

## 0.1.0-beta2

- **Der ZLinky wird direkt aus Zigbee2MQTT gelesen**: Das Skript fragt nach MQTT-Broker, Port, ZLinky-Topic (standardmäßig `zigbee2mqtt/Lixee`) und Zugangsdaten und stellt Linky TIC auf die Quelle `mqtt` (Linky TIC 0.6.0 oder neuer).
- **Home Assistant wird optional**: Adresse und Token dienen Sensor, Energie-Statistiken und Benachrichtigungen; ohne sie kommen die Entitäten über den MQTT-Export mit Discovery.
- Ohne Broker und ohne Home Assistant bricht die Installation mit einer Meldung ab (Linky TIC hätte keine Daten).

## 0.1.0-beta1

Erste Version des Proxmox-(LXC-)Installationsskripts für Linky TIC, nach dem Vorbild von myelectricaldata-proxmox:
- unprivilegierter **Debian-13**-Container (1 Kern, 1 GB RAM, 4 GB Festplatte), Engine der [community-scripts](https://community-scripts.org/);
- PostgreSQL 17, Python 3.12 (uv) und die **neueste Version** von [Linky TIC](https://github.com/Marlboro62/linky-tic-addon), systemd-Dienst `linky-tic`;
- Einstellungen: Adresse von Home Assistant und langlebiges Token (`/opt/linky-tic/.env`), Optionen von Linky TIC (`/data/options.json`);
- Befehl `update`: neue Linky-TIC-Version, Einstellungen und Datenbank bleiben erhalten; Version und verfügbares Update im Anmeldebanner.
