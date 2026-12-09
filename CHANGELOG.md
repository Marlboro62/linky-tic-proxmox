# Journal des modifications

## 0.1.0-beta1

Première version du script d'installation Proxmox (LXC) de Linky TIC, sur le modèle de myelectricaldata-proxmox :
- conteneur **Debian 13** non privilégié (1 cœur, 1 Go de RAM, 4 Go de disque), moteur [community-scripts](https://community-scripts.org/) ;
- PostgreSQL 17, Python 3.12 (uv) et la **dernière release** de [Linky TIC](https://github.com/Marlboro62/linky-tic-addon), service systemd `linky-tic` ;
- réglages : adresse de Home Assistant et jeton longue durée (`/opt/linky-tic/.env`), options de Linky TIC (`/data/options.json`) ;
- commande `update` : nouvelle release de Linky TIC, réglages et base gardés ; version et mise à jour disponible dans la bannière de connexion.
