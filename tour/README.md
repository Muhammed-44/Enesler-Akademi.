# Bilge'nin site tanıtımı: yedek ses dosyaları

Tanıtımı Bilge için seçilen ses okur (`index.html`, `bilgeOku`): cihazın Türkçe sesi ya da doğal ses. Buradaki kayıtlar yalnız cihazda Türkçe ses ve
internet olmadığında çalar. Kullanılan klasör `tour/fahrettin/`; içinde 15 dosya vardır. Dosya adı, `<script id="eaTour">`
adımının `k` anahtarıdır:

merhaba · menu · panel (yalnız öğretmen) · masa · odev (yalnız öğrenci) · sohbet · okuma · kuran · ingilizce · ceviri · oyun · seri · bilge · ust · bitti

- Kayıtların metinleri `araclar/tur_ses.py` içindeki `METIN` sözlüğündedir; adımların yazısı değişirse orası da güncellenir.
- Kayıtlar Piper ile üretilir (`tr_TR-fahrettin-medium`, CC0): `python3 araclar/tur_ses.py <model klasörü>` (piper-tts ve ffmpeg gerekir).
  Çıktı mp3, 22050 Hz mono, 48 kbps, -17 LUFS. Betiğin yazdığı sürüm, eaTour içindeki `TV` değerine konur.
