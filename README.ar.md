<p align="center">
  🇫🇷 <a href="README.md">Français</a> · 🇬🇧 <a href="README.en.md">English</a> · 🇩🇪 <a href="README.de.md">Deutsch</a> · 🇪🇸 <a href="README.es.md">Español</a> · 🇷🇺 <a href="README.ru.md">Русский</a> · 🇸🇦 <strong>العربية</strong>
</p>

<div dir="rtl">

<p>
  ☕ <strong>إذا كان هذا السكربت مفيدًا لك، يمكنك دعم المشروع:</strong>
</p>

</div>

<div style="white-space: nowrap; line-height: 0;">
  <a
    href="https://www.buymeacoffee.com/Marlboro62"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://img.buymeacoffee.com/button-api/?text=Buy%20me%20a%20coffee&emoji=%E2%98%95&slug=Marlboro62&button_colour=FF5F5F&font_colour=ffffff&font_family=Cookie&outline_colour=000000&coffee_colour=FFDD00"
    alt="ادعمني بفنجان قهوة"
    height="45"
    style="display: block; border: 0;"
  ></a>&nbsp;&nbsp;<a
    href="https://ko-fi.com/M4M2QL45X"
    target="_blank"
    rel="noopener noreferrer"
    style="display: inline-block; text-decoration: none; vertical-align: middle;"
  ><img
    src="https://storage.ko-fi.com/cdn/kofi6.png?v=6"
    alt="ادعم المشروع على Ko-fi"
    height="45"
    style="display: block; border: 0;"
  ></a>
</div>

# Linky TIC — سكربت التثبيت على Proxmox (LXC)

[![إصدار السكربت](https://img.shields.io/badge/%D8%A7%D9%84%D8%B3%D9%83%D8%B1%D8%A8%D8%AA-0.1.2-brightgreen.svg)](CHANGELOG.ar.md)
[![الترخيص](https://img.shields.io/badge/%D8%A7%D9%84%D8%AA%D8%B1%D8%AE%D9%8A%D8%B5-%D8%A7%D8%B3%D8%AA%D8%AE%D8%AF%D8%A7%D9%85%20%D8%B4%D8%AE%D8%B5%D9%8A-lightgrey.svg)](LICENSE)
[![عرض تجريبي](https://img.shields.io/badge/%D8%B9%D8%B1%D8%B6-%D8%AA%D8%AC%D8%B1%D9%8A%D8%A8%D9%8A-4ade80.svg)](https://marlboro62.github.io/linky-tic-addon/demo/)

<div dir="rtl">

يثبّت **[Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.ar.md)** في حاوية LXC على Proxmox، **بأمر واحد**، دون Docker: لـ Home Assistant **Container** أو **Core**، أو لإبقاء Linky TIC خارج Home Assistant OS.

يتابع Linky TIC استهلاكك بتعرفة Tempo **انطلاقًا من واجهة TIC لعدّاد Linky وحدها** (LiXee ZLinky): الاستهلاك اليومي، وساعات الذروة وخارجها لكل لون، والتكاليف، والأقساط والتسوية، ومقارنة العروض، وإشارات الشبكة (Tempo وEJP وأيام PP وEcoWatt والكربون)، والإشعارات، وتصدير MQTT مع الاكتشاف في Home Assistant، وInfluxDB وVictoriaMetrics وGrafana. [جرّب العرض التجريبي](https://marlboro62.github.io/linky-tic-addon/demo/).

> **حول هذه الترجمة.** Linky هو العدّاد الذكي لمشغّل الشبكة الفرنسي Enedis، وLinky TIC موجّه لعروض الكهرباء الفرنسية. **واجهة Linky TIC باللغة الفرنسية**؛ تبقى أسماء التبويبات والأزرار أدناه بالفرنسية وبخط عريض.

> مع **Home Assistant OS**، الأفضل استخدام [الإضافة](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.ar.md): تُثبَّت من متجر الإضافات وتظهر في الشريط الجانبي.

---

## التثبيت

يعرض الدليل المتحرك أدناه التثبيت كاملًا، من صدفة Proxmox حتى أولى البيانات (دقيقة واحدة، التعليقات بالفرنسية):

![Tutoriel : installation de Linky TIC sur Proxmox](docs/tuto-installation.gif)

في **صدفة (shell) مضيف Proxmox** (وليس داخل حاوية):

</div>

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Marlboro62/linky-tic-proxmox/main/ct/linkytic.sh)"
```

<div dir="rtl">

لا يطرح التثبيت **أي سؤال**. ينشئ حاوية **Debian 13** غير مميّزة (نواة واحدة، 1 غيغابايت ذاكرة، 4 غيغابايت قرص)، ثم يثبّت فيها PostgreSQL 17 وPython 3.12 (uv) و**أحدث إصدار منشور من Linky TIC** وخدمته. المحرّك هو محرّك [community-scripts](https://community-scripts.org/): تجد الاختيار المعتاد *Default* / *Advanced* (المعرّف، والتخزين، والشبكة…).

في النهاية، افتح **`http://<عنوان IP للحاوية>:8099`**: يُفتح تبويب **⚙️ Configuration** ويسأل:
1. **من أين يُقرأ ZLinky**: **Zigbee2MQTT** (الوسيط الذي ينشر عليه، مثلًا `192.168.1.9`، ومنفذه، والموضوع `zigbee2mqtt/Lixee`، والمستخدم وكلمة المرور عند الحاجة)، أو **كيانات Home Assistant**؛
2. **Home Assistant، اختياري** مع Zigbee2MQTT: عنوانه و**رمز وصول طويل الأمد** (الملف الشخصي › الأمان › رموز الوصول طويلة الأمد). يُستخدمان لمستشعر بطاقة content-card-linky، وإحصاءات الطاقة حسب اللون، والإشعارات.

يتحقق الزرّان **Tester le broker** (ينتظر رسالة من ZLinky) و**Tester Home Assistant** من الإعدادات؛ و**Enregistrer et redémarrer** يطبّقها. يبقى التبويب متاحًا لتعديلها لاحقًا.

> ⚠️ الواجهة **دون كلمة مرور** (في Home Assistant OS، يحمي Home Assistant اللوحة): أبقِ الحاوية على شبكتك المحلية.

**لغة الرسائل**: يتحدث السكربت الفرنسية أو الإنجليزية أو الألمانية أو الإسبانية أو الروسية أو العربية حسب لغة واجهة Proxmox (Datacenter › Options › Language)، وإلا فحسب لغة الصدفة، وإلا فحسب تخطيط لوحة المفاتيح، وإلا فحسب المنطقة الزمنية (`Asia/Riyadh` ← العربية)؛ والإنجليزية افتراضيًا. لفرضها: `LINKY_TIC_LANG=ar` قبل الأمر (`fr`، `en`، `de`، `es`، `ru`، `ar`). تبقى رسائل محرّك community-scripts بالإنجليزية.

## الإعداد

يُضبط مصدر ZLinky وHome Assistant في تبويب **Configuration** في الواجهة. أما خيارات Linky TIC الأخرى (الكيانات مع مصدر Home Assistant، و`nb_jours` و`rte_tempo` و`signaux` و`rte_ecowatt_cle`…) ففي **`/data/options.json`**، بالأسماء نفسها كما في الإضافة.

بعد أي تعديل:

</div>

```bash
systemctl restart linky-tic
```

<div dir="rtl">

كل ما تبقّى يُضبط في الواجهة، كما في الإضافة: العرض والأسعار، والأقساط، والتصدير، وMQTT، والإشعارات، والنسخ الاحتياطية. انظر [توثيق Linky TIC](https://github.com/Marlboro62/linky-tic-addon/blob/main/README.ar.md).

**الكيانات في Home Assistant**: فعّل **تصدير MQTT مع الاكتشاف** (تبويب **Exports**). لا يوجد Supervisor داخل حاوية: ألغِ تفعيل **Broker de Home Assistant** وأدخل وسيطك (غالبًا هو نفسه وسيط Zigbee2MQTT). عندئذ ينشئ Home Assistant الجهاز «Linky TIC» وكياناته، حتى دون رمز وصول.

## الفروق مع الإضافة

| | الإضافة (Home Assistant OS) | LXC (هذا السكربت) |
|---|---|---|
| الواجهة | لوحة في الشريط الجانبي (ingress)، يحميها Home Assistant | `http://<IP>:8099`، دون كلمة مرور (شبكة محلية). لعرضها داخل Home Assistant: **الإعدادات › اللوحات › إضافة › صفحة ويب** |
| قراءة ZLinky | كيانات Home Assistant (أو Zigbee2MQTT مع `source: mqtt`) | **Zigbee2MQTT** مباشرةً (أو كيانات Home Assistant) |
| الاتصال بـ Home Assistant | تلقائي (Supervisor) | اختياري: العنوان ورمز وصول طويل الأمد، يُدخلان في تبويب Configuration |
| وسيط MQTT | Mosquitto الخاص بـ Home Assistant، وبيانات دخول تلقائية | يُدخل في بطاقة MQTT (المضيف، والمنفذ، وبيانات الدخول) |
| النسخ الاحتياطية | نسخ Home Assistant الاحتياطية، أثناء التشغيل | نسخ Proxmox الاحتياطية للحاوية (vzdump)، إضافةً إلى التصدير والإرسال عبر WebDAV في تبويب **État** |
| إعادة التشغيل عند العطل | مراقب Supervisor | خدمة systemd (`Restart=always`) |
| التحديثات | متجر إضافات Home Assistant | الأمر `update` داخل الحاوية (أحدث إصدار من Linky TIC) |

الحسابات، والقاعدة، والتصدير، والإشعارات **هي نفسها**: إنه التطبيق ذاته.

## التحديث

في وحدة تحكم الحاوية:

</div>

```bash
update
```

<div dir="rtl">

يعرض شريط تسجيل الدخول الإصدار المثبّت وما إذا كان هناك إصدار جديد من Linky TIC. تُحفظ القاعدة و`/opt/linky-tic/.env` و`/data`.

## استكشاف الأخطاء: لم يعد أي اسم يُحَلّ

العَرَض: يعرض `update` الرسالة «cannot resolve api.github.com» أو «Could not resolve host». لم يعد للحاوية DNS: من دون إعداد، تأخذ DNS مضيف Proxmox عند كل تشغيل، وقد لا يستجيب من داخل الحاوية.

منذ الإصدار 0.1.0 يثبّت السكربت DNS في إعدادات الحاوية: أول خادم يحلّ `github.com` فعلًا من بين DNS المضيف (يبقى AdGuard أو Pi-hole المحلي مستخدمًا) ثم الراوتر، مع `1.1.1.1` احتياطًا. لحاوية مثبّتة قبل ذلك، في **صدفة مضيف Proxmox**:

</div>

```bash
pct set ID --nameserver "192.168.1.1 1.1.1.1"   # ID = container number, 192.168.1.1 = your router
pct reboot ID
```

<div dir="rtl">

أو في واجهة Proxmox: الحاوية › **DNS** › **خادم DNS**. لاختيار DNS بنفسك عند التثبيت: `var_ns="…"` قبل الأمر؛ و`var_ns=""` يُبقي DNS المضيف.

## نسخ قاعدة البيانات إلى NAS (CIFS أو NFS)

لا يلزم توصيل أي شيء على المضيف: يتصل Linky TIC ‏(0.9.11 أو أحدث) مباشرة. في علامة التبويب **État**، بطاقة «Sauvegarder la base»، أضف وجهة ثم اضغط **Tester**:

- **CIFS / SMB** : `\\192.168.1.22\Partage\linky_tic`, مع مستخدم وكلمة مرور
- **NFS** : `192.168.1.22:/volume1/Partage/linky_tic` (يجب أن يسمح الخادم لعنوان IP الخاص بالحاوية بالقراءة والكتابة)

يتطلب NFS الحزمة `libnfs14`: تُثبَّت مع الحاوية، ويضيفها الأمر `update` إلى حاوية موجودة.

## أوامر مفيدة

</div>

```bash
systemctl status linky-tic            # service status
journalctl -u linky-tic -f            # live log
```

<div dir="rtl">

## طريقة العمل

- [`ct/linkytic.sh`](ct/linkytic.sh): سكربت مضيف Proxmox (إنشاء الحاوية، والتحديث).
- [`install/linkytic-install.sh`](install/linkytic-install.sh): التثبيت داخل الحاوية (PostgreSQL 17، والقاعدة، وPython 3.12، وLinky TIC، والإعدادات، وخدمة systemd).
- [`json/linkytic.json`](json/linkytic.json): بطاقة السكربت بصيغة community-scripts.
- يُنزَّل التطبيق من **الإصدارات (releases)** في مستودع [linky-tic-addon](https://github.com/Marlboro62/linky-tic-addon) (شيفرة Python، وليس الإضافة): هذا المستودع لا يحتوي إلا على السكربتات.

---

## الدعم والترخيص

الملاحظات مرحّب بها في [المسائل (issues)](https://github.com/Marlboro62/linky-tic-proxmox/issues). إذا كان السكربت مفيدًا لك، فإن [فنجان قهوة](https://www.buymeacoffee.com/Marlboro62) أو [Ko-fi](https://ko-fi.com/M4M2QL45X) يُسعد دائمًا.

الترخيص: خاص (احتكاري)، جميع الحقوق محفوظة. يُسمح بالاستخدام الشخصي غير التجاري؛ وأي استخدام آخر (التعديل، أو إعادة التوزيع، أو إعادة استخدام الشيفرة، أو الاستخدام التجاري) يتطلب إذنًا كتابيًا من المؤلف. التفاصيل والسجل في [LICENSE](LICENSE) (بالفرنسية). مشروع غير رسمي، لا يرتبط بـ Proxmox ولا Enedis ولا RTE ولا EDF ولا LiXee.

</div>
