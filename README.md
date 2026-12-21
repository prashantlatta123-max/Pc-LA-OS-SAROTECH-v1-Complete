# LA OS — SAROTECH Universal Lite (Debian 13)

एक हल्का, आधुनिक और बिना ब्लोटवेयर वाला PC/Laptop ऑपरेटिंग सिस्टम जो **2GB DDR3 RAM + HDD** वाले पुराने लैपटॉप से लेकर **DDR5 + NVMe SSD** तक स्मूद चलता है।

## शामिल मुख्य फ़ीचर्स
- **सिर्फ़ 2 थीम:** `Normal Color` और `Teal Mint Green` (राउंडेड एजेस, ज़ीरो-ब्लर, तेज़ रिस्पॉन्स)।
- **ऑटो हार्डवेयर ट्यूनिंग:** ZRAM (60% `zstd`), `BFQ` HDD शेड्यूलर, `vm.swappiness=15` और `Safe Graphics` GRUB फ़ॉलबैक।
- **पहले से मौजूद ज़रूरी टूल्स:** LibreOffice (Writer/Calc/Impress), PCManFM, Browser (`Firefox ESR` या `Brave`), VLC, PDF व्यूअर, हिंदी फ़ॉन्ट्स, Wi-Fi/Bluetooth/Audio/NTFS/MTP ड्राइवर्स, AdGuard DNS, UFW फ़ायरवॉल और हल्के डेवलपर CLI (`git`, `python3`, `geany`)।
- **ऑन-डिमांड हॉरिज़ॉन्टल ब्रिज:** `.apk` (Waydroid + `cage`), `.exe`/`.msi` (Wine + Auto-Stop), `.deb` और `.AppImage` — साथ में **Maximize / Wide / Portrait** विंडो कंट्रोल।

## GitHub Actions से ISO कैसे बनाएँ
1. इस पूरे फ़ोल्डर की फ़ाइलें अपने GitHub रिपॉज़िटरी में अपलोड/पुश करें।
2. GitHub में **Actions** टैब → **Build LA OS Universal ISO** → **Run workflow** चुनें।
3. `release_tag` (जैसे `v1.0.0`) और ब्राउज़र (`firefox-esr` या `brave`) चुनकर चलाएँ।
4. 20–25 मिनट में **Releases** सेक्शन से `.iso` और `.sha256` डाउनलोड करें।
