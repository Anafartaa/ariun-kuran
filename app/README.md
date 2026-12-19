# Куран Судар — mobil uygulama (Flutter)

Sitenin (kuransudar.com) Android/iOS uygulaması.

```bash
node tool/export.js      # src/ ve data/'dan assets/data + assets/img üretir
flutter build apk --release --split-per-abi
```

- Mushaf sayfa resimleri, QCF fontları (`mushaf/ttf`), kitap sayfaları ve namaz vakitleri siteden indirilir (`BASE`, varsayılan https://kuransudar.com/).
- İmza: `android/key.properties` + `android/upload.jks` (depoda yok). Yoksa hata ayıklama anahtarıyla imzalanır.
