# Widget-Weather-kde

Weather widget for **KDE Plasma 6** that looks and works like the weather widget in **Windows 11**.

วิดเจ็ตสภาพอากาศสำหรับ **KDE Plasma 6** หน้าตาและการทำงานแบบเดียวกับ Weather Widget ของ **Windows 11**

| Dark board, daytime | Light board, night | ภาษาไทย |
|---|---|---|
| ![](docs/preview-dark.png) | ![](docs/preview-light-night.png) | ![](docs/preview-thai.png) |

## ภาษาไทย

### มีอะไรบ้าง
- **บนพาเนล:** เหมือนปุ่มสภาพอากาศบน Taskbar ของ Windows 11 คือไอคอน 3D อุณหภูมิอยู่บรรทัดบน สภาพอากาศอยู่บรรทัดล่าง และมีกรอบโค้งเมื่อเอาเมาส์ชี้ ถ้าพาเนลเป็นแนวตั้งจะแสดงแค่ไอคอนกับอุณหภูมิ
  - คลิกซ้ายเพื่อเปิดวิดเจ็ต คลิกกลางเพื่อรีเฟรช
- **เมื่อกดเปิด:** เป็นบอร์ดวิดเจ็ตแบบ Windows 11 พื้นหลังเป็นอะคริลิกโปร่งแสงที่มี tint, luminosity และ noise มีนาฬิกาอยู่ด้านบน และมีการ์ดสภาพอากาศขนาดใหญ่ ซึ่งมี
  - พื้นหลังไล่สีตามสภาพอากาศและช่วงกลางวัน/กลางคืน เหมือนการ์ด MSN Weather
  - อุณหภูมิตัวใหญ่ สลับ °C | °F ได้ในการ์ด พร้อมค่ารู้สึกเหมือน และค่าสูงสุด/ต่ำสุด
  - ประโยคสรุปสั้น ๆ เช่น "มีโอกาสฝนตกประมาณ 17:00"
  - คุณภาพอากาศ (US AQI), ลม, ความชื้น, ทัศนวิสัย, ความกดอากาศ และดัชนี UV
  - แท็บพยากรณ์รายชั่วโมง/รายวัน และลิงก์ "ดูการพยากรณ์ทั้งหมด"
  - เมนู `⋯` และแอนิเมชันเลื่อนขึ้นตอนเปิด
- **ไอคอนจาก Microsoft (โอเพนซอร์ส, MIT):**
  - ไอคอนสภาพอากาศ 3D จาก [microsoft/fluentui-emoji](https://github.com/microsoft/fluentui-emoji)
  - ไอคอนเส้นจาก [microsoft/fluentui-system-icons](https://github.com/microsoft/fluentui-system-icons) ซึ่งเป็นชุดที่ Windows 11 ใช้
- **ข้อมูล:** จาก [Open-Meteo](https://open-meteo.com) ฟรี ไม่ต้องใช้ API key หาตำแหน่งอัตโนมัติจาก IP หรือค้นหาเมืองเองในหน้าตั้งค่าก็ได้
- **ภาษา:** ไทยและอังกฤษ (ใช้ตามภาษาของระบบ)

### ติดตั้ง
```bash
git clone https://github.com/patchon-t/Widget-Weather-kde.git
```
```bash
cd Widget-Weather-kde && ./install.sh
```
จากนั้นคลิกขวาที่พาเนล → **Add or Manage Widgets…** → ค้นหา **"Windows Weather"** แล้วลากไปวางบนพาเนล ถ้าอยากให้เหมือน Windows ให้วางไว้ซ้ายสุด

ถ้าจะอัปเดตเป็นเวอร์ชันใหม่ ให้รัน `./install.sh` อีกครั้ง แล้วรีสตาร์ต Plasma:
```bash
systemctl --user restart plasma-plasmashell
```

### ทำให้เหมือน Windows มากที่สุด
1. **การเบลอ (Acrylic):** KWin เป็นตัววาดการเบลอ ปลั๊กอินวาดเองไม่ได้ ให้ทำดังนี้
   - เปิด *System Settings → Window Management → Desktop Effects → Blur*
   - ใช้ธีม Plasma ที่ป๊อปอัปโปร่งแสง
   - ปรับ "ความทึบของอะคริลิก" ในหน้าตั้งค่าของวิดเจ็ต ค่ายิ่งน้อยยิ่งเห็นเบลอ
2. **ฟอนต์:** ถ้าเครื่องมีฟอนต์ **Segoe UI Variable** วิดเจ็ตจะใช้ให้อัตโนมัติ ฟอนต์นี้เป็นของ Microsoft และไม่ใช่โอเพนซอร์ส จึงใส่มาในโปรเจกต์ไม่ได้ ถ้าไม่มีจะใช้ฟอนต์ของ Plasma แทน

## English

### Install
```bash
./install.sh
```
Then go to panel → *Add or Manage Widgets…* → **Windows Weather**. To uninstall, run `./uninstall.sh`.

### Notes
- Requires Plasma 6.0 or later.
- Data comes from Open-Meteo (forecast and air quality). Automatic location uses ipapi.co, with ip-api.com as fallback. You can turn this off and pick a city in the settings instead.
- The blur behind the popup comes from KWin's Blur effect and your Plasma style. The widget draws the acrylic tint, luminosity and noise layers on top.
- The widget uses Segoe UI Variable only if it is installed. It is proprietary and not bundled.

### Layout
```
package/                      ← the plasmoid (install with kpackagetool6)
  metadata.json
  contents/config/            ← settings schema and settings page list
  contents/ui/main.qml        ← applet root
  contents/ui/WeatherModel.qml← Open-Meteo fetching and parsing
  contents/ui/CompactRepresentation.qml ← the panel button
  contents/ui/FullRepresentation.qml    ← the acrylic Widgets board
  contents/ui/WeatherCard.qml ← the weather card
  contents/images/            ← Fluent 3D weather icons + Fluent system icons
  contents/locale/th/         ← Thai translation (compiled)
po/                           ← translation template and Thai .po
```

To update the translation after changing strings:
```bash
xgettext --from-code=UTF-8 -C --kde -ci18n -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 --language=JavaScript -o po/template.pot package/contents/ui/*.qml package/contents/config/*.qml
```
```bash
msgmerge -U po/th.po po/template.pot && msgfmt -o package/contents/locale/th/LC_MESSAGES/plasma_applet_com.github.patchont.winweather.mo po/th.po
```

## Credits and licenses
- Code: MIT
- Weather and UI icons: © Microsoft Corporation, MIT. See `LICENSES/`. The night "moon behind cloud" icons are composed from the Fluent emoji *Crescent moon* and *Cloud*.
- Weather data: [Open-Meteo](https://open-meteo.com), CC BY 4.0

This project is not affiliated with or endorsed by Microsoft.
