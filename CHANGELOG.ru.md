# Журнал изменений

🇫🇷 [Français](CHANGELOG.md) · 🇬🇧 [English](CHANGELOG.en.md) · 🇩🇪 [Deutsch](CHANGELOG.de.md) · 🇪🇸 [Español](CHANGELOG.es.md) · 🇷🇺 **Русский** · 🇸🇦 [العربية](CHANGELOG.ar.md)

## 0.1.0-beta5

- **DNS контейнера задан в его конфигурации Proxmox**: ваш роутер (шлюз, если он отвечает как DNS), затем `1.1.1.1`. Без этой настройки контейнер при каждом запуске брал DNS хоста: если тот не отвечал из контейнера, после перезагрузки имена больше не разрешались, даже если установка прошла успешно. `var_ns="…"` выбирает другой DNS, `var_ns=""` оставляет DNS хоста. Для уже установленного контейнера: см. «Устранение неполадок» в README.

## 0.1.0-beta4

- **Исправлено**: установка завершалась ошибкой «install/linkytic-install.sh is not in …». Движок community-scripts выводит имена файлов из имени приложения («Linky TIC» → `linkytic`): скрипты теперь называются `ct/linkytic.sh`, `install/linkytic-install.sh` и `json/linkytic.json`. Новая команда установки в README.

## 0.1.0-beta3

- **Установка совсем без вопросов.** Источник ZLinky (Zigbee2MQTT: брокер, топик, учётные данные; или Home Assistant) и Home Assistant (необязательно) настраиваются затем на вкладке **Configuration** интерфейса, которая открывается автоматически, пока ничего не настроено, с кнопками проверки брокера и Home Assistant (Linky TIC 0.7.0 или новее).

## 0.1.0-beta2

- **ZLinky читается напрямую из Zigbee2MQTT**: скрипт запрашивает MQTT-брокер, его порт, топик ZLinky (по умолчанию `zigbee2mqtt/Lixee`) и учётные данные и переключает Linky TIC на источник `mqtt` (Linky TIC 0.6.0 или новее).
- **Home Assistant становится необязательным**: адрес и токен нужны для сенсора, статистики «Энергии» и уведомлений; без них сущности приходят через экспорт MQTT с обнаружением.
- Без брокера и без Home Assistant установка останавливается с сообщением (у Linky TIC не было бы данных).

## 0.1.0-beta1

Первая версия скрипта установки Linky TIC для Proxmox (LXC), по образцу myelectricaldata-proxmox:
- непривилегированный контейнер **Debian 13** (1 ядро, 1 ГБ ОЗУ, 4 ГБ диска), движок [community-scripts](https://community-scripts.org/);
- PostgreSQL 17, Python 3.12 (uv) и **последний релиз** [Linky TIC](https://github.com/Marlboro62/linky-tic-addon), служба systemd `linky-tic`;
- настройки: адрес Home Assistant и долгосрочный токен (`/opt/linky-tic/.env`), опции Linky TIC (`/data/options.json`);
- команда `update`: новый релиз Linky TIC, настройки и база сохраняются; версия и наличие обновления показываются в баннере при входе.
