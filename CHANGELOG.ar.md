# سجل التغييرات

🇫🇷 [Français](CHANGELOG.md) · 🇬🇧 [English](CHANGELOG.en.md) · 🇩🇪 [Deutsch](CHANGELOG.de.md) · 🇪🇸 [Español](CHANGELOG.es.md) · 🇷🇺 [Русский](CHANGELOG.ru.md) · 🇸🇦 **العربية**

<div dir="rtl">

## 0.1.2

- **نسخ إلى NAS عبر NFS**: تُثبَّت الحزمة `libnfs14` مع الحاوية، ويضيفها الأمر `update` إلى حاوية موجودة. يشرح README كيفية نسخ قاعدة البيانات عبر CIFS أو NFS مع Linky TIC 0.9.11.

## 0.1.1

- **تم التحقق من ARM64** (Pimox، PVE 9.0، Debian 13 arm64): لم يعد السكربت يسأل «This script has not been verified on arm64». تبقى نافذة «ARM64 SUPPORT» الخاصة بالمحرّك ظاهرة.
- **لغة الرسائل**: تُستخدم المنطقة الزمنية للمضيف كآخر مؤشر (`Asia/Riyadh` ← العربية) عندما لا يحدد Proxmox ولا الصدفة ولا لوحة المفاتيح أي لغة، كما في Pimox المثبّت فوق Debian.

## 0.1.0

- **تثبيت DNS الحاوية في إعدادات Proxmox الخاصة بها**: أول خادم يحلّ `github.com` فعلًا من بين DNS المضيف (يبقى AdGuard أو Pi-hole المحلي مستخدمًا) ثم الراوتر، مع `1.1.1.1` احتياطًا. من دون هذا الإعداد كانت الحاوية تأخذ DNS المضيف عند كل تشغيل: فإذا لم يستجب من داخل الحاوية، لم يعد أي اسم يُحَلّ بعد إعادة التشغيل، حتى لو نجح التثبيت. `var_ns="…"` يختار DNS آخر، و`var_ns=""` يُبقي DNS المضيف. لحاوية مثبّتة مسبقًا: راجع «استكشاف الأخطاء» في README.
- **الرسائل بلغة Proxmox**: الفرنسية أو الإنجليزية أو الألمانية أو الإسبانية أو الروسية أو العربية، حسب لغة واجهة Proxmox، وإلا فلغة الصدفة، وإلا فلوحة المفاتيح؛ والإنجليزية افتراضيًا، و`LINKY_TIC_LANG=…` لفرضها. تحتفظ رسالة تسجيل الدخول إلى الحاوية والأمر `update` باللغة المختارة عند التثبيت. تبقى رسائل محرّك community-scripts بالإنجليزية.

## 0.1.0-beta4

- **تصحيح**: كان التثبيت يفشل برسالة «install/linkytic-install.sh is not in …». يستمد محرّك community-scripts أسماء الملفات من اسم التطبيق («Linky TIC» ← `linkytic`): أصبحت السكربتات تُسمّى `ct/linkytic.sh` و`install/linkytic-install.sh` و`json/linkytic.json`. أمر تثبيت جديد في README.

## 0.1.0-beta3

- **تثبيت دون أي سؤال.** يُضبط مصدر ZLinky (Zigbee2MQTT: الوسيط والموضوع وبيانات الدخول؛ أو Home Assistant) وHome Assistant (اختياري) لاحقًا في تبويب **Configuration** في الواجهة، الذي يُفتح تلقائيًا ما دام لم يُضبط شيء، مع أزرار لاختبار الوسيط وHome Assistant (Linky TIC 0.7.0 أو أحدث).

## 0.1.0-beta2

- **يُقرأ ZLinky مباشرةً من Zigbee2MQTT**: يطلب السكربت وسيط MQTT ومنفذه وموضوع ZLinky (افتراضيًا `zigbee2mqtt/Lixee`) وبيانات الدخول، ويضبط Linky TIC على المصدر `mqtt` (Linky TIC 0.6.0 أو أحدث).
- **يصبح Home Assistant اختياريًا**: يُستخدم العنوان ورمز الوصول للمستشعر وإحصاءات الطاقة والإشعارات؛ ودونهما تصل الكيانات عبر تصدير MQTT مع الاكتشاف.
- دون وسيط ودون Home Assistant، يتوقف التثبيت برسالة (لن تكون لدى Linky TIC أي بيانات).

## 0.1.0-beta1

الإصدار الأول من سكربت تثبيت Linky TIC على Proxmox (LXC)، على غرار myelectricaldata-proxmox:
- حاوية **Debian 13** غير مميّزة (نواة واحدة، 1 غيغابايت ذاكرة، 4 غيغابايت قرص)، بمحرّك [community-scripts](https://community-scripts.org/)؛
- PostgreSQL 17 وPython 3.12 (uv) و**أحدث إصدار** من [Linky TIC](https://github.com/Marlboro62/linky-tic-addon)، وخدمة systemd باسم `linky-tic`؛
- الإعدادات: عنوان Home Assistant ورمز وصول طويل الأمد (`/opt/linky-tic/.env`)، وخيارات Linky TIC (`/data/options.json`)؛
- الأمر `update`: إصدار جديد من Linky TIC مع حفظ الإعدادات والقاعدة؛ ويظهر الإصدار والتحديث المتاح في شريط تسجيل الدخول.

</div>
