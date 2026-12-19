<p align="center">
  🇫🇷 <strong>Français</strong> · 🇬🇧 <a href="README.en.md">English</a> · 🇩🇪 <a href="README.de.md">Deutsch</a> · 🇪🇸 <a href="README.es.md">Español</a> · 🇷🇺 <a href="README.ru.md">Русский</a> · 🇸🇦 <a href="README.ar.md">العربية</a>
</p>

<p>
  ☕ <strong>Si ce script vous est utile, vous pouvez soutenir le projet :</strong>
</p>

<div style="white-space: nowrap; line-height: 0;">
  <a
    href="https://www.buymeacoffee.com/Marlboro62"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://img.buymeacoffee.com/button-api/?text=Offrir%20un%20caf%C3%A9&emoji=%E2%98%95&slug=Marlboro62&button_colour=FF5F5F&font_colour=ffffff&font_family=Cookie&outline_colour=000000&coffee_colour=FFDD00"
    alt="Offrir un café sur Buy Me a Coffee"
    height="45"
    style="display: block; border: 0;"
  ></a>&nbsp;&nbsp;<a
    href="https://ko-fi.com/M4M2QL45X"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://storage.ko-fi.com/cdn/kofi6.png?v=6"
    alt="Soutenir le projet sur Ko-fi"
    height="45"
    style="display: block; border: 0;"
  ></a>
</div>

# Linky TIC — Script d'installation Proxmox (LXC)

[![Version du script](https://img.shields.io/badge/script-0.1.2-brightgreen.svg)](CHANGELOG.md)
[![Licence](https://img.shields.io/badge/licence-usage%20personnel-lightgrey.svg)](LICENSE)
[![Démo en ligne](https://img.shields.io/badge/d%C3%A9mo-en%20ligne-4ade80.svg)](https://marlboro62.github.io/linky-tic-addon/demo/)

Installe **[Linky TIC](https://github.com/Marlboro62/linky-tic-addon)** dans un conteneur LXC Proxmox, en **une seule commande**, sans Docker : pour Home Assistant **Container** ou **Core**, ou pour garder Linky TIC hors de Home Assistant OS.

Linky TIC suit votre consommation Tempo **à partir de la seule TIC du Linky** (LiXee ZLinky) : consommation par jour, heures creuses et pleines par couleur, coûts, mensualités et régularisation, comparatif des offres, signaux du réseau (Tempo, EJP, jours PP, EcoWatt, carbone), notifications, export MQTT avec découverte Home Assistant, InfluxDB, VictoriaMetrics et Grafana. [Essayez la démo en ligne](https://marlboro62.github.io/linky-tic-addon/demo/).

> Avec **Home Assistant OS**, préférez l'[add-on](https://github.com/Marlboro62/linky-tic-addon) : il s'installe depuis la Boutique et s'affiche dans la barre latérale.

---

## Installation

Le tutoriel animé ci-dessous montre toute l'installation, du shell Proxmox jusqu'aux premières données (1 min) :

![Tutoriel : installation de Linky TIC sur Proxmox](docs/tuto-installation.gif)

Dans le **shell de l'hôte Proxmox** (pas dans un conteneur) :

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/ct/linkytic.sh)"
```

L'installation ne pose **aucune question**, sur un Proxmox classique (amd64) comme sur un Proxmox ARM64 (Pimox, Raspberry Pi…). Il crée un conteneur **Debian 13** non privilégié (1 cœur, 1 Go de RAM, 4 Go de disque), puis y installe PostgreSQL 17, Python 3.12 (uv), la **dernière version publiée de Linky TIC** et son service. Le moteur est celui des [community-scripts](https://community-scripts.org/) : vous retrouvez le choix *Default* / *Advanced* (identifiant, stockage, réseau…).

À la fin, ouvrez **`http://<IP du conteneur>:8099`** : l'onglet **⚙️ Configuration** s'ouvre et demande :
1. **où lire le ZLinky** : **Zigbee2MQTT** (le broker où il publie, par exemple `192.168.1.9`, son port, le topic `zigbee2mqtt/Lixee` et, s'il en faut, l'utilisateur et le mot de passe), ou les **entités de Home Assistant** ;
2. **Home Assistant, facultatif** avec Zigbee2MQTT : son adresse et un **jeton d'accès longue durée** (profil › Sécurité › Jetons d'accès longue durée). Ils servent au capteur de la carte content-card-linky, aux statistiques Énergie par couleur et aux notifications.

Les boutons **Tester le broker** (attend un message du ZLinky) et **Tester Home Assistant** vérifient les réglages ; **Enregistrer et redémarrer** les applique. L'onglet reste disponible pour les modifier ensuite.

> ⚠️ L'interface n'a **pas de mot de passe** (dans Home Assistant OS, c'est Home Assistant qui protège le panneau) : gardez le conteneur sur votre réseau local.

**Langue des messages** : le script parle français, anglais, allemand, espagnol, russe ou arabe selon la langue de l'interface Proxmox (Datacenter › Options › Langue), sinon la langue du shell, sinon la disposition du clavier, sinon le fuseau horaire (`Europe/Paris` → français) ; anglais par défaut. Pour l'imposer : `LINKY_TIC_LANG=fr` devant la commande (`fr`, `en`, `de`, `es`, `ru`, `ar`). Les messages du moteur community-scripts restent en anglais.

## Configuration

La source du ZLinky et Home Assistant se règlent dans l'onglet **Configuration** de l'interface. Les autres options de Linky TIC (entités en source Home Assistant, `nb_jours`, `rte_tempo`, `signaux`, `rte_ecowatt_cle`…) sont dans **`/data/options.json`**, avec les mêmes noms que dans l'add-on.

Après une modification :

```bash
systemctl restart linky-tic
```

Le reste se règle dans l'interface, comme dans l'add-on : offre et prix, mensualités, exports, MQTT, notifications, sauvegardes. Voir la [documentation de Linky TIC](https://github.com/Marlboro62/linky-tic-addon#readme).

**Entités dans Home Assistant** : activez l'**export MQTT avec découverte** (onglet Exports). Il n'y a pas de Supervisor dans un conteneur : décochez **Broker de Home Assistant** et saisissez votre broker (souvent le même que celui de Zigbee2MQTT). Home Assistant crée alors l'appareil « Linky TIC » et ses entités, même sans jeton.

## Différences avec l'add-on

| | Add-on (Home Assistant OS) | LXC (ce script) |
|---|---|---|
| Interface | Panneau de la barre latérale (ingress), protégé par Home Assistant | `http://<IP>:8099`, sans mot de passe (réseau local). Pour l'avoir dans Home Assistant : **Paramètres › Tableaux de bord › Ajouter › Page web** |
| Lecture du ZLinky | Entités de Home Assistant (ou Zigbee2MQTT avec `source: mqtt`) | **Zigbee2MQTT**, directement (ou entités de Home Assistant) |
| Connexion à Home Assistant | Automatique (Supervisor) | Facultative : adresse et jeton longue durée, saisis dans l'onglet Configuration |
| Broker MQTT | Mosquitto de Home Assistant, identifiants automatiques | Saisi dans la carte MQTT (hôte, port, identifiants) |
| Sauvegardes | Sauvegardes de Home Assistant, à chaud | Sauvegardes Proxmox du conteneur (vzdump), plus l'export et l'envoi WebDAV de l'onglet État |
| Redémarrage en cas de panne | Watchdog du Supervisor | Service systemd (`Restart=always`) |
| Mises à jour | Boutique de Home Assistant | Commande `update` dans le conteneur (dernière release de Linky TIC) |

Les calculs, la base, les exports et les notifications sont **les mêmes** : c'est la même application.

## Mise à jour

Dans la console du conteneur :

```bash
update
```

La bannière de connexion indique la version installée et si une nouvelle release de Linky TIC est disponible. La base, `/opt/linky-tic/.env` et `/data` sont gardés.

## Dépannage : plus aucun nom ne se résout

Symptôme : `update` affiche « cannot resolve api.github.com » ou « Could not resolve host ». Le conteneur n'a plus de DNS : sans réglage, il reprend celui de l'hôte Proxmox à chaque démarrage, et celui-ci peut ne pas répondre depuis le conteneur.

Depuis la version 0.1.0, le script fixe le DNS dans la configuration du conteneur : le premier serveur qui résout vraiment `github.com` parmi le DNS de l'hôte (un AdGuard ou un Pi-hole local reste utilisé) puis votre box, avec `1.1.1.1` en secours. Pour un conteneur installé avant, dans le **shell de l'hôte Proxmox** :

```bash
pct set ID --nameserver "192.168.1.1 1.1.1.1"   # ID = numéro du conteneur, 192.168.1.1 = votre box
pct reboot ID
```

Ou dans l'interface Proxmox : conteneur › **DNS** › **Serveur DNS**. Pour choisir vous-même le DNS à l'installation : `var_ns="…"` devant la commande ; `var_ns=""` garde celui de l'hôte.

## Sauvegarder la base sur un NAS (CIFS ou NFS)

Aucun montage sur l'hôte n'est nécessaire : Linky TIC (0.9.11 ou plus récent) se connecte directement. Onglet **État**, carte « Sauvegarder la base », ajoutez une destination puis cliquez sur **Tester** :

- **CIFS / SMB** : `\\192.168.1.22\Partage\linky_tic`, avec un utilisateur et un mot de passe
- **NFS** : `192.168.1.22:/volume1/Partage/linky_tic` (le serveur doit autoriser l'adresse IP du conteneur en lecture et écriture)

Le NFS demande le paquet `libnfs14` : il est installé avec le conteneur, et ajouté par `update` sur un conteneur existant.

## Commandes utiles

```bash
systemctl status linky-tic            # état du service
journalctl -u linky-tic -f            # journal en direct
```

## Fonctionnement

- [`ct/linkytic.sh`](ct/linkytic.sh) : script de l'hôte Proxmox (création du conteneur, mise à jour).
- [`install/linkytic-install.sh`](install/linkytic-install.sh) : installation dans le conteneur (PostgreSQL 17, base, Python 3.12, Linky TIC, réglages, service systemd).
- [`json/linkytic.json`](json/linkytic.json) : fiche du script au format community-scripts.
- L'application est téléchargée depuis les **releases** du dépôt [linky-tic-addon](https://github.com/Marlboro62/linky-tic-addon) (le code Python, pas l'add-on) : ce dépôt-ci ne contient que les scripts.

---

## Soutien et licence

Les retours sont les bienvenus dans les [issues](https://github.com/Marlboro62/linky-tic-proxmox/issues). Si le script vous rend service, un [café](https://www.buymeacoffee.com/Marlboro62) ou un [Ko-fi](https://ko-fi.com/M4M2QL45X) fait toujours plaisir.

Licence : propriétaire, tous droits réservés. Usage personnel et non commercial autorisé ; toute autre utilisation (modification, redistribution, reprise du code, usage commercial) demande l'accord écrit de l'auteur. Détails et historique dans [LICENSE](LICENSE). Projet non officiel, sans lien avec Proxmox, Enedis, RTE, EDF ou LiXee.
