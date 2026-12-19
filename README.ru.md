<p align="center">
  🇫🇷 <a href="README.md">Français</a> · 🇬🇧 <a href="README.en.md">English</a> · 🇩🇪 <a href="README.de.md">Deutsch</a> · 🇪🇸 <a href="README.es.md">Español</a> · 🇷🇺 <strong>Русский</strong> · 🇸🇦 <a href="README.ar.md">العربية</a>
</p>

<p>
  ☕ <strong>Если этот скрипт вам полезен, вы можете поддержать проект:</strong>
</p>

<div style="white-space: nowrap; line-height: 0;">
  <a
    href="https://www.buymeacoffee.com/Marlboro62"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://img.buymeacoffee.com/button-api/?text=Buy%20me%20a%20coffee&emoji=%E2%98%95&slug=Marlboro62&button_colour=FF5F5F&font_colour=ffffff&font_family=Cookie&outline_colour=000000&coffee_colour=FFDD00"
    alt="Угостить кофе"
    height="45"
    style="display: block; border: 0;"
  ></a>&nbsp;&nbsp;<a
    href="https://ko-fi.com/M4M2QL45X"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://storage.ko-fi.com/cdn/kofi6.png?v=6"
    alt="Поддержать проект на Ko-fi"
    height="45"
    style="display: block; border: 0;"
  ></a>
</div>

# Linky TIC — скрипт установки для Proxmox (LXC)

[![Версия скрипта](https://img.shields.io/badge/%D1%81%D0%BA%D1%80%D0%B8%D0%BF%D1%82-0.1.2-brightgreen.svg)](CHANGELOG.ru.md)
[![Лицензия](https://img.shields.io/badge/%D0%BB%D0%B8%D1%86%D0%B5%D0%BD%D0%B7%D0%B8%D1%8F-%D0%BB%D0%B8%D1%87%D0%BD%D0%BE%D0%B5%20%D0%B8%D1%81%D0%BF%D0%BE%D0%BB%D1%8C%D0%B7%D0%BE%D0%B2%D0%B0%D0%BD%D0%B8%D0%B5-lightgrey.svg)](LICENSE)
[![Онлайн-демо](https://img.shields.io/badge/%D0%B4%D0%B5%D0%BC%D0%BE-%D0%BE%D0%BD%D0%BB%D0%B0%D0%B9%D0%BD-4ade80.svg)](https://marlboro62.github.io/linky-tic-addon/demo/)

Устанавливает **[Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.ru.md)** в LXC-контейнер Proxmox **одной командой**, без Docker: для Home Assistant **Container** или **Core**, или чтобы держать Linky TIC вне Home Assistant OS.

Linky TIC отслеживает ваше потребление по тарифу Tempo **только по TIC счётчика Linky** (LiXee ZLinky): суточное потребление, ночные и дневные часы по цветам, расходы, ежемесячные платежи и перерасчёт, сравнение тарифов, сигналы сети (Tempo, EJP, дни PP, EcoWatt, углерод), уведомления, экспорт MQTT с обнаружением Home Assistant, InfluxDB, VictoriaMetrics и Grafana. [Попробуйте онлайн-демо](https://marlboro62.github.io/linky-tic-addon/demo/).

> **Об этом переводе.** Linky — умный счётчик французского сетевого оператора Enedis, и Linky TIC рассчитан на французские тарифы. **Интерфейс Linky TIC на французском языке**; названия вкладок и кнопок ниже приведены по-французски жирным шрифтом.

> С **Home Assistant OS** лучше использовать [дополнение](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.ru.md): оно устанавливается из магазина дополнений и отображается в боковом меню.

---

## Установка

Анимированное руководство ниже показывает всю установку, от оболочки Proxmox до первых данных (1 мин, подписи на французском):

![Tutoriel : installation de Linky TIC sur Proxmox](docs/tuto-installation.gif)

В **оболочке хоста Proxmox** (не внутри контейнера):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/ct/linkytic.sh)"
```

Установка **не задаёт вопросов**. Она создаёт непривилегированный контейнер **Debian 13** (1 ядро, 1 ГБ ОЗУ, 4 ГБ диска) и устанавливает в него PostgreSQL 17, Python 3.12 (uv), **последнюю опубликованную версию Linky TIC** и её службу. Движок — от [community-scripts](https://community-scripts.org/): привычный выбор *Default* / *Advanced* (ID, хранилище, сеть…) на месте.

По окончании откройте **`http://<IP контейнера>:8099`**: откроется вкладка **⚙️ Configuration** и спросит:
1. **откуда читать ZLinky**: **Zigbee2MQTT** (брокер, на который он публикует, например `192.168.1.9`, его порт, топик `zigbee2mqtt/Lixee` и при необходимости пользователь и пароль) или **сущности Home Assistant**;
2. **Home Assistant, необязательно** при Zigbee2MQTT: его адрес и **долгосрочный токен доступа** (профиль › Безопасность › Долгосрочные токены доступа). Они нужны для сенсора карточки content-card-linky, статистики «Энергии» по цветам и уведомлений.

Кнопки **Tester le broker** (ждёт сообщение от ZLinky) и **Tester Home Assistant** проверяют настройки; **Enregistrer et redémarrer** применяет их. Вкладка остаётся доступной, чтобы изменить их позже.

> ⚠️ У интерфейса **нет пароля** (в Home Assistant OS панель защищает Home Assistant): держите контейнер в локальной сети.

**Язык сообщений**: скрипт говорит по-французски, по-английски, по-немецки, по-испански, по-русски или по-арабски в зависимости от языка интерфейса Proxmox (Datacenter › Параметры › Язык), иначе — от локали оболочки, иначе — от раскладки клавиатуры, иначе — от часового пояса (`Europe/Moscow` → русский); по умолчанию английский. Чтобы задать язык: `LINKY_TIC_LANG=ru` перед командой (`fr`, `en`, `de`, `es`, `ru`, `ar`). Сообщения движка community-scripts остаются на английском.

## Настройка

Источник ZLinky и Home Assistant настраиваются на вкладке **Configuration** интерфейса. Остальные опции Linky TIC (сущности при источнике Home Assistant, `nb_jours`, `rte_tempo`, `signaux`, `rte_ecowatt_cle`…) находятся в **`/data/options.json`**, с теми же именами, что и в дополнении.

После изменения:

```bash
systemctl restart linky-tic
```

Всё остальное настраивается в интерфейсе, как в дополнении: тариф и цены, платежи, экспорт, MQTT, уведомления, резервные копии. См. [документацию Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.ru.md).

**Сущности в Home Assistant**: включите **экспорт MQTT с обнаружением** (вкладка **Exports**). В контейнере нет Supervisor: снимите флажок **Broker de Home Assistant** и введите свой брокер (часто тот же, что у Zigbee2MQTT). Home Assistant создаст устройство «Linky TIC» и его сущности, даже без токена.

## Отличия от дополнения

| | Дополнение (Home Assistant OS) | LXC (этот скрипт) |
|---|---|---|
| Интерфейс | Панель в боковом меню (ingress), защищена Home Assistant | `http://<IP>:8099`, без пароля (локальная сеть). Чтобы видеть его в Home Assistant: **Настройки › Панели › Добавить › Веб-страница** |
| Чтение ZLinky | Сущности Home Assistant (или Zigbee2MQTT с `source: mqtt`) | **Zigbee2MQTT** напрямую (или сущности Home Assistant) |
| Подключение к Home Assistant | Автоматически (Supervisor) | Необязательно: адрес и долгосрочный токен, вводятся на вкладке Configuration |
| MQTT-брокер | Mosquitto Home Assistant, учётные данные автоматически | Вводится в карточке MQTT (хост, порт, учётные данные) |
| Резервные копии | Резервные копии Home Assistant, на ходу | Резервные копии контейнера в Proxmox (vzdump), плюс экспорт и выгрузка по WebDAV на вкладке **État** |
| Перезапуск при сбое | Watchdog Supervisor | Служба systemd (`Restart=always`) |
| Обновления | Магазин дополнений Home Assistant | Команда `update` в контейнере (последний релиз Linky TIC) |

Расчёты, база, экспорт и уведомления **одинаковые**: это одно и то же приложение.

## Обновление

В консоли контейнера:

```bash
update
```

Баннер при входе показывает установленную версию и наличие нового релиза Linky TIC. База, `/opt/linky-tic/.env` и `/data` сохраняются.

## Устранение неполадок: имена больше не разрешаются

Симптом: `update` показывает «cannot resolve api.github.com» или «Could not resolve host». У контейнера больше нет DNS: без настройки он при каждом запуске берёт DNS хоста Proxmox, а тот может не отвечать из контейнера.

Начиная с версии 0.1.0 скрипт задаёт DNS в конфигурации контейнера: первый сервер, который действительно разрешает `github.com`, среди DNS хоста (локальный AdGuard или Pi-hole продолжает использоваться), затем ваш роутер, с `1.1.1.1` в качестве резерва. Для контейнера, установленного раньше, в **оболочке хоста Proxmox**:

```bash
pct set ID --nameserver "192.168.1.1 1.1.1.1"   # ID = номер контейнера, 192.168.1.1 = ваш роутер
pct reboot ID
```

Или в интерфейсе Proxmox: контейнер › **DNS** › **DNS-сервер**. Чтобы выбрать DNS самому при установке: `var_ns="…"` перед командой; `var_ns=""` оставляет DNS хоста.

## Резервная копия базы на NAS (CIFS или NFS)

На хосте ничего подключать не нужно: Linky TIC (0.9.11 или новее) подключается напрямую. На вкладке **État**, карточка «Sauvegarder la base», добавьте назначение и нажмите **Tester**:

- **CIFS / SMB** : `\\192.168.1.22\Partage\linky_tic`, с пользователем и паролем
- **NFS** : `192.168.1.22:/volume1/Partage/linky_tic` (сервер должен разрешать чтение и запись IP-адресу контейнера)

Для NFS нужен пакет `libnfs14`: он устанавливается вместе с контейнером, а в существующий его добавляет `update`.

## Полезные команды

```bash
systemctl status linky-tic            # состояние службы
journalctl -u linky-tic -f            # журнал в реальном времени
```

## Как это устроено

- [`ct/linkytic.sh`](ct/linkytic.sh): скрипт хоста Proxmox (создание контейнера, обновление).
- [`install/linkytic-install.sh`](install/linkytic-install.sh): установка внутри контейнера (PostgreSQL 17, база, Python 3.12, Linky TIC, настройки, служба systemd).
- [`json/linkytic.json`](json/linkytic.json): описание скрипта в формате community-scripts.
- Приложение скачивается из **релизов** репозитория [linky-tic-addon](https://github.com/Marlboro62/linky-tic-addon) (код на Python, а не дополнение): этот репозиторий содержит только скрипты.

---

## Поддержка и лицензия

Отзывы приветствуются в [issues](https://github.com/Marlboro62/linky-tic-proxmox/issues). Если скрипт вам помогает, [кофе](https://www.buymeacoffee.com/Marlboro62) или [Ko-fi](https://ko-fi.com/M4M2QL45X) всегда приятны.

Лицензия: проприетарная, все права защищены. Разрешено личное некоммерческое использование; любое другое использование (изменение, распространение, повторное использование кода, коммерческое использование) требует письменного согласия автора. Подробности и история — в [LICENSE](LICENSE) (на французском). Неофициальный проект, не связан с Proxmox, Enedis, RTE, EDF или LiXee.
