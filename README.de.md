<p align="center">
  🇫🇷 <a href="README.md">Français</a> · 🇬🇧 <a href="README.en.md">English</a> · 🇩🇪 <strong>Deutsch</strong> · 🇪🇸 <a href="README.es.md">Español</a> · 🇷🇺 <a href="README.ru.md">Русский</a> · 🇸🇦 <a href="README.ar.md">العربية</a>
</p>

<p>
  ☕ <strong>Wenn dir dieses Skript nützt, kannst du das Projekt unterstützen:</strong>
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
    alt="Das Projekt auf Ko-fi unterstützen"
    height="45"
    style="display: block; border: 0;"
  ></a>
</div>

# Linky TIC — Installationsskript für Proxmox (LXC)

[![Skriptversion](https://img.shields.io/badge/Skript-0.1.2-brightgreen.svg)](CHANGELOG.de.md)
[![Lizenz](https://img.shields.io/badge/Lizenz-private%20Nutzung-lightgrey.svg)](LICENSE)
[![Online-Demo](https://img.shields.io/badge/Demo-online-4ade80.svg)](https://marlboro62.github.io/linky-tic-addon/demo/)

Installiert **[Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.de.md)** in einem Proxmox-LXC-Container, mit **einem einzigen Befehl**, ohne Docker: für Home Assistant **Container** oder **Core**, oder um Linky TIC außerhalb von Home Assistant OS zu betreiben.

Linky TIC erfasst deinen Tempo-Verbrauch **allein über die TIC des Linky** (LiXee ZLinky): Tagesverbrauch, Neben- und Hauptzeit je Farbe, Kosten, Abschläge und Nachzahlung, Tarifvergleich, Netzsignale (Tempo, EJP, PP-Tage, EcoWatt, CO₂), Benachrichtigungen, MQTT-Export mit Home-Assistant-Discovery, InfluxDB, VictoriaMetrics und Grafana. [Probiere die Online-Demo](https://marlboro62.github.io/linky-tic-addon/demo/).

> **Zu dieser Übersetzung.** Linky ist der intelligente Zähler des französischen Netzbetreibers Enedis, und Linky TIC richtet sich an französische Stromtarife. **Die Oberfläche von Linky TIC ist auf Französisch**; Reiter- und Schaltflächennamen stehen unten fett auf Französisch.

> Mit **Home Assistant OS** besser das [Add-on](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.de.md) nehmen: es wird aus dem Add-on Store installiert und erscheint in der Seitenleiste.

---

## Installation

Das animierte Tutorial unten zeigt die gesamte Installation, von der Proxmox-Shell bis zu den ersten Daten (1 Min., Beschriftung auf Französisch):

![Tutoriel : installation de Linky TIC sur Proxmox](docs/tuto-installation.gif)

In der **Shell des Proxmox-Hosts** (nicht in einem Container):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/ct/linkytic.sh)"
```

Die Installation stellt **keine Fragen**. Sie erstellt einen unprivilegierten **Debian-13**-Container (1 Kern, 1 GB RAM, 4 GB Festplatte) und installiert darin PostgreSQL 17, Python 3.12 (uv), die **neueste veröffentlichte Version von Linky TIC** und den zugehörigen Dienst. Die Engine ist die der [community-scripts](https://community-scripts.org/): du findest die gewohnte Wahl *Default* / *Advanced* (ID, Speicher, Netzwerk…).

Am Ende **`http://<IP des Containers>:8099`** öffnen: der Reiter **⚙️ Configuration** öffnet sich und fragt:
1. **wo der ZLinky gelesen wird**: **Zigbee2MQTT** (der Broker, an den er sendet, zum Beispiel `192.168.1.9`, sein Port, das Topic `zigbee2mqtt/Lixee` und ggf. Benutzer und Passwort) oder die **Entitäten von Home Assistant**;
2. **Home Assistant, optional** mit Zigbee2MQTT: Adresse und ein **langlebiges Zugriffstoken** (Profil › Sicherheit › Langlebige Zugriffstoken). Sie dienen dem Sensor der Karte content-card-linky, den Energie-Statistiken je Farbe und den Benachrichtigungen.

Die Schaltflächen **Tester le broker** (wartet auf eine ZLinky-Nachricht) und **Tester Home Assistant** prüfen die Einstellungen; **Enregistrer et redémarrer** wendet sie an. Der Reiter bleibt verfügbar, um sie später zu ändern.

> ⚠️ Die Oberfläche hat **kein Passwort** (in Home Assistant OS schützt Home Assistant das Panel): den Container im lokalen Netz belassen.

**Sprache der Meldungen**: Das Skript spricht Französisch, Englisch, Deutsch, Spanisch, Russisch oder Arabisch, je nach Sprache der Proxmox-Oberfläche (Datacenter › Optionen › Sprache), sonst nach der Shell-Locale, sonst nach dem Tastaturlayout, sonst nach der Zeitzone (`Europe/Berlin` → Deutsch); standardmäßig Englisch. Erzwingen: `LINKY_TIC_LANG=de` vor dem Befehl (`fr`, `en`, `de`, `es`, `ru`, `ar`). Die Meldungen der community-scripts-Engine bleiben auf Englisch.

## Konfiguration

ZLinky-Quelle und Home Assistant werden im Reiter **Configuration** der Oberfläche eingestellt. Die übrigen Optionen von Linky TIC (Entitäten bei Home-Assistant-Quelle, `nb_jours`, `rte_tempo`, `signaux`, `rte_ecowatt_cle`…) stehen in **`/data/options.json`**, mit denselben Namen wie im Add-on.

Nach einer Änderung:

```bash
systemctl restart linky-tic
```

Alles andere wird in der Oberfläche eingestellt, wie im Add-on: Tarif und Preise, Abschläge, Exporte, MQTT, Benachrichtigungen, Sicherungen. Siehe die [Dokumentation von Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.de.md).

**Entitäten in Home Assistant**: den **MQTT-Export mit Discovery** aktivieren (Reiter **Exports**). In einem Container gibt es keinen Supervisor: **Broker de Home Assistant** deaktivieren und deinen Broker eintragen (oft derselbe wie für Zigbee2MQTT). Home Assistant legt dann das Gerät „Linky TIC“ mit seinen Entitäten an, auch ohne Token.

## Unterschiede zum Add-on

| | Add-on (Home Assistant OS) | LXC (dieses Skript) |
|---|---|---|
| Oberfläche | Panel in der Seitenleiste (Ingress), durch Home Assistant geschützt | `http://<IP>:8099`, ohne Passwort (lokales Netz). Um sie in Home Assistant zu haben: **Einstellungen › Dashboards › Hinzufügen › Webseite** |
| Lesen des ZLinky | Home-Assistant-Entitäten (oder Zigbee2MQTT mit `source: mqtt`) | **Zigbee2MQTT**, direkt (oder Home-Assistant-Entitäten) |
| Verbindung zu Home Assistant | Automatisch (Supervisor) | Optional: Adresse und langlebiges Token, im Reiter Configuration eingetragen |
| MQTT-Broker | Mosquitto von Home Assistant, Zugangsdaten automatisch | In der MQTT-Karte eingetragen (Host, Port, Zugangsdaten) |
| Sicherungen | Home-Assistant-Sicherungen, im laufenden Betrieb | Proxmox-Sicherungen des Containers (vzdump), dazu Export und WebDAV-Upload im Reiter **État** |
| Neustart bei Ausfall | Watchdog des Supervisors | systemd-Dienst (`Restart=always`) |
| Updates | Add-on Store von Home Assistant | Befehl `update` im Container (neueste Linky-TIC-Version) |

Berechnungen, Datenbank, Exporte und Benachrichtigungen sind **identisch**: es ist dieselbe Anwendung.

## Aktualisierung

In der Konsole des Containers:

```bash
update
```

Das Anmeldebanner zeigt die installierte Version und ob eine neue Linky-TIC-Version verfügbar ist. Datenbank, `/opt/linky-tic/.env` und `/data` bleiben erhalten.

## Fehlerbehebung: Kein Name wird mehr aufgelöst

Symptom: `update` zeigt „cannot resolve api.github.com“ oder „Could not resolve host“. Der Container hat kein DNS mehr: Ohne Einstellung übernimmt er bei jedem Start das DNS des Proxmox-Hosts, das aus dem Container eventuell nicht antwortet.

Seit Version 0.1.0 legt das Skript das DNS in der Container-Konfiguration fest: der erste Server, der `github.com` tatsächlich auflöst, unter dem DNS des Hosts (ein lokales AdGuard oder Pi-hole bleibt in Gebrauch) und dann Ihrem Router, mit `1.1.1.1` als Reserve. Für einen vorher installierten Container in der **Shell des Proxmox-Hosts**:

```bash
pct set ID --nameserver "192.168.1.1 1.1.1.1"   # ID = Container-Nummer, 192.168.1.1 = Ihr Router
pct reboot ID
```

Oder in der Proxmox-Oberfläche: Container › **DNS** › **DNS-Server**. Um das DNS bei der Installation selbst zu wählen: `var_ns="…"` vor dem Befehl; `var_ns=""` behält das des Hosts.

## Datenbank auf ein NAS sichern (CIFS oder NFS)

Auf dem Host muss nichts eingebunden werden: Linky TIC (0.9.11 oder neuer) verbindet sich direkt. Im Tab **État**, Karte „Sauvegarder la base“, ein Ziel hinzufügen und auf **Tester** klicken:

- **CIFS / SMB** : `\\192.168.1.22\Partage\linky_tic`, mit Benutzer und Passwort
- **NFS** : `192.168.1.22:/volume1/Partage/linky_tic` (der Server muss der IP-Adresse des Containers Lesen und Schreiben erlauben)

NFS benötigt das Paket `libnfs14`: Es wird mit dem Container installiert und bei bestehenden Containern durch `update` ergänzt.

## Nützliche Befehle

```bash
systemctl status linky-tic            # Status des Dienstes
journalctl -u linky-tic -f            # Live-Protokoll
```

## Funktionsweise

- [`ct/linkytic.sh`](ct/linkytic.sh): Skript für den Proxmox-Host (Erstellung des Containers, Aktualisierung).
- [`install/linkytic-install.sh`](install/linkytic-install.sh): Installation im Container (PostgreSQL 17, Datenbank, Python 3.12, Linky TIC, Einstellungen, systemd-Dienst).
- [`json/linkytic.json`](json/linkytic.json): Beschreibung des Skripts im community-scripts-Format.
- Die Anwendung wird aus den **Releases** des Repositorys [linky-tic-addon](https://github.com/Marlboro62/linky-tic-addon) heruntergeladen (der Python-Code, nicht das Add-on): dieses Repository enthält nur die Skripte.

---

## Unterstützung und Lizenz

Rückmeldungen sind in den [Issues](https://github.com/Marlboro62/linky-tic-proxmox/issues) willkommen. Wenn dir das Skript hilft, freut sich der Autor über einen [Kaffee](https://www.buymeacoffee.com/Marlboro62) oder ein [Ko-fi](https://ko-fi.com/M4M2QL45X).

Lizenz: proprietär, alle Rechte vorbehalten. Private, nicht kommerzielle Nutzung ist erlaubt; jede andere Nutzung (Änderung, Weitergabe, Übernahme des Codes, kommerzielle Nutzung) erfordert die schriftliche Zustimmung des Autors. Details und Historie in [LICENSE](LICENSE) (auf Französisch). Inoffizielles Projekt, nicht verbunden mit Proxmox, Enedis, RTE, EDF oder LiXee.
