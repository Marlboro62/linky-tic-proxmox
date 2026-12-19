# Journal des modifications

🇫🇷 **Français** · 🇬🇧 [English](CHANGELOG.en.md) · 🇩🇪 [Deutsch](CHANGELOG.de.md) · 🇪🇸 [Español](CHANGELOG.es.md) · 🇷🇺 [Русский](CHANGELOG.ru.md) · 🇸🇦 [العربية](CHANGELOG.ar.md)

## 0.1.2

- **Sauvegarde sur un NAS en NFS** : le paquet `libnfs14` est installé avec le conteneur, et ajouté par `update` sur un conteneur existant. Le README explique comment sauvegarder la base en CIFS ou en NFS avec Linky TIC 0.9.11.

## 0.1.1

- **ARM64 vérifié** (Pimox, PVE 9.0, Debian 13 arm64) : le script ne demande plus « This script has not been verified on arm64 ». La fenêtre « ARM64 SUPPORT » du moteur s'affiche toujours.
- **Langue des messages** : le fuseau horaire de l'hôte sert de dernier indice (`Europe/Paris` → français) quand ni Proxmox, ni le shell, ni le clavier n'indiquent de langue, comme sur un Pimox installé par-dessus Debian.

## 0.1.0

- **DNS du conteneur fixé dans sa configuration Proxmox** : le premier serveur qui résout vraiment `github.com` parmi le DNS de l'hôte (un AdGuard ou un Pi-hole local reste utilisé) puis votre box, avec `1.1.1.1` en secours. Sans ce réglage, le conteneur reprenait le DNS de l'hôte à chaque démarrage : si celui-ci ne répondait pas depuis le conteneur, plus aucun nom ne se résolvait après un redémarrage, même quand l'installation avait marché. `var_ns="…"` choisit un autre DNS, `var_ns=""` garde celui de l'hôte. Pour un conteneur déjà installé : voir « Dépannage » dans le README.
- **Messages dans la langue de Proxmox** : français, anglais, allemand, espagnol, russe ou arabe, d'après la langue de l'interface Proxmox, sinon celle du shell, sinon le clavier ; anglais par défaut, `LINKY_TIC_LANG=…` pour l'imposer. Le message de connexion du conteneur et la commande `update` gardent la langue choisie à l'installation. Les messages du moteur community-scripts restent en anglais.

## 0.1.0-beta4

- **Corrigé** : l'installation échouait avec « install/linkytic-install.sh is not in … ». Le moteur des community-scripts dérive le nom des fichiers de celui de l'application (« Linky TIC » → `linkytic`) : les scripts s'appellent maintenant `ct/linkytic.sh`, `install/linkytic-install.sh` et `json/linkytic.json`. Nouvelle commande d'installation dans le README.

## 0.1.0-beta3

- **Installation sans aucune question.** La source du ZLinky (Zigbee2MQTT : broker, topic, identifiants ; ou Home Assistant) et Home Assistant (facultatif) se règlent ensuite dans l'onglet **Configuration** de l'interface, ouvert d'office tant que rien n'est réglé, avec des boutons pour tester le broker et Home Assistant (Linky TIC 0.7.0 ou plus).

## 0.1.0-beta2

- **Le ZLinky est lu directement dans Zigbee2MQTT** : le script demande le broker MQTT, son port, le topic du ZLinky (`zigbee2mqtt/Lixee` par défaut) et ses identifiants, et règle Linky TIC sur la source `mqtt` (Linky TIC 0.6.0 ou plus).
- **Home Assistant devient facultatif** : adresse et jeton servent au capteur, aux statistiques Énergie et aux notifications ; sans eux, les entités arrivent par l'export MQTT avec découverte.
- Sans broker ni Home Assistant, l'installation s'arrête avec un message (Linky TIC n'aurait aucune donnée).

## 0.1.0-beta1

Première version du script d'installation Proxmox (LXC) de Linky TIC, sur le modèle de myelectricaldata-proxmox :
- conteneur **Debian 13** non privilégié (1 cœur, 1 Go de RAM, 4 Go de disque), moteur [community-scripts](https://community-scripts.org/) ;
- PostgreSQL 17, Python 3.12 (uv) et la **dernière release** de [Linky TIC](https://github.com/Marlboro62/linky-tic-addon), service systemd `linky-tic` ;
- réglages : adresse de Home Assistant et jeton longue durée (`/opt/linky-tic/.env`), options de Linky TIC (`/data/options.json`) ;
- commande `update` : nouvelle release de Linky TIC, réglages et base gardés ; version et mise à jour disponible dans la bannière de connexion.
