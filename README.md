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

[![Version du script](https://img.shields.io/badge/script-0.1.0--beta1-orange.svg)](CHANGELOG.md)
[![Licence](https://img.shields.io/github/license/Marlboro62/linky-tic-proxmox)](LICENSE)
[![Démo en ligne](https://img.shields.io/badge/d%C3%A9mo-en%20ligne-4ade80.svg)](https://marlboro62.github.io/linky-tic-addon/demo/)

Installe **[Linky TIC](https://github.com/Marlboro62/linky-tic-addon)** dans un conteneur LXC Proxmox, en **une seule commande**, sans Docker : pour Home Assistant **Container** ou **Core**, ou pour garder Linky TIC hors de Home Assistant OS.

Linky TIC suit votre consommation Tempo **à partir de la seule TIC du Linky** (LiXee ZLinky) : consommation par jour, heures creuses et pleines par couleur, coûts, mensualités et régularisation, comparatif des offres, signaux du réseau (Tempo, EJP, jours PP, EcoWatt, carbone), notifications, export MQTT avec découverte Home Assistant, InfluxDB, VictoriaMetrics et Grafana. [Essayez la démo en ligne](https://marlboro62.github.io/linky-tic-addon/demo/).

> Avec **Home Assistant OS**, préférez l'[add-on](https://github.com/Marlboro62/linky-tic-addon) : il s'installe depuis la Boutique et s'affiche dans la barre latérale.

---

## Installation

Dans le **shell de l'hôte Proxmox** (pas dans un conteneur) :

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/ct/linky-tic.sh)"
```

Le script demande :
1. **l'adresse de Home Assistant**, par exemple `http://192.168.1.10:8123` ;
2. un **jeton d'accès longue durée** : dans Home Assistant, **profil › Sécurité › Jetons d'accès longue durée › Créer un jeton** (compte administrateur, pour publier les statistiques du tableau de bord Énergie).

Il crée un conteneur **Debian 13** non privilégié (1 cœur, 1 Go de RAM, 4 Go de disque), puis y installe PostgreSQL 17, Python 3.12 (uv), la **dernière version publiée de Linky TIC** et son service. Le moteur est celui des [community-scripts](https://community-scripts.org/) : vous retrouvez le choix *Default* / *Advanced* (identifiant, stockage, réseau…).

À la fin, l'interface est sur **`http://<IP du conteneur>:8099`**.

> ⚠️ L'interface n'a **pas de mot de passe** (dans Home Assistant OS, c'est Home Assistant qui protège le panneau) : gardez le conteneur sur votre réseau local.

## Configuration

| Fichier (dans le conteneur) | Contenu |
|---|---|
| `/opt/linky-tic/.env` | Adresse de Home Assistant (`HA_REST`, `HA_WS`), jeton (`HA_TOKEN`), base PostgreSQL |
| `/data/options.json` | Options de Linky TIC, avec les mêmes noms que dans l'add-on : entités du ZLinky (`entite_*`, par défaut `sensor.lixee_…` de Zigbee2MQTT), `nb_jours`, `rte_tempo`, `signaux`, `rte_ecowatt_cle`… |

Après une modification :

```bash
systemctl restart linky-tic
```

Le reste se règle dans l'interface, comme dans l'add-on : offre et prix, mensualités, exports, MQTT, notifications, sauvegardes. Voir la [documentation de Linky TIC](https://github.com/Marlboro62/linky-tic-addon#readme).

**Export MQTT** : il n'y a pas de Supervisor dans un conteneur, donc pas de broker fourni automatiquement. Dans la carte MQTT, décochez **Broker de Home Assistant** et saisissez votre broker (hôte, port, identifiants).

## Différences avec l'add-on

| | Add-on (Home Assistant OS) | LXC (ce script) |
|---|---|---|
| Interface | Panneau de la barre latérale (ingress), protégé par Home Assistant | `http://<IP>:8099`, sans mot de passe (réseau local). Pour l'avoir dans Home Assistant : **Paramètres › Tableaux de bord › Ajouter › Page web** |
| Connexion à Home Assistant | Automatique (Supervisor) | Adresse et jeton longue durée |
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

## Commandes utiles

```bash
systemctl status linky-tic            # état du service
journalctl -u linky-tic -f            # journal en direct
```

## Fonctionnement

- [`ct/linky-tic.sh`](ct/linky-tic.sh) : script de l'hôte Proxmox (création du conteneur, mise à jour).
- [`install/linky-tic-install.sh`](install/linky-tic-install.sh) : installation dans le conteneur (PostgreSQL 17, base, Python 3.12, Linky TIC, réglages, service systemd).
- [`json/linky-tic.json`](json/linky-tic.json) : fiche du script au format community-scripts.
- L'application est téléchargée depuis les **releases** du dépôt [linky-tic-addon](https://github.com/Marlboro62/linky-tic-addon) (le code Python, pas l'add-on) : ce dépôt-ci ne contient que les scripts.

---

## Soutien et licence

Les retours sont les bienvenus dans les [issues](https://github.com/Marlboro62/linky-tic-proxmox/issues). Si le script vous rend service, un [café](https://www.buymeacoffee.com/Marlboro62) ou un [Ko-fi](https://ko-fi.com/M4M2QL45X) fait toujours plaisir.

Licence [MIT](LICENSE). Projet non officiel, sans lien avec Proxmox, Enedis, RTE, EDF ou LiXee.
