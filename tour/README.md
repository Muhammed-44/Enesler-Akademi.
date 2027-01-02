# Bilge'nin site tanıtımı: ses dosyaları

Tanıtımı Bilge için seçilen ses okur (`index.html`, `bilgeOku`). İki klasör vardır, ikisinde de 15 dosya:

- `tour/emre/`: ilk ses olan doğal Emre'nin kayıtları (Deepgram Flux, yapay zekâ sesi). Emre seçiliyken bunlar çalar.
  Üretimi: `python3 araclar/tur_emre.py`; yazdığı sürüm eaTour içindeki `TE` değerine konur.
- `tour/fahrettin/`: yedek. Yalnız cihazda Türkçe ses ve internet olmadığında çalar.

Dosya adı, `<script id="eaTour">`
adımının `k` anahtarıdır:

merhaba · menu · panel (yalnız öğretmen) · masa · odev (yalnız öğrenci) · sohbet · okuma · kuran · ingilizce · ceviri · oyun · seri · bilge · ust · bitti

- Kayıtların metinleri `araclar/tur_ses.py` içindeki `METIN` sözlüğündedir; adımların yazısı değişirse orası da güncellenir.
- Yedek kayıtlar Piper ile üretilir (`tr_TR-fahrettin-medium`, CC0): `python3 araclar/tur_ses.py <model klasörü>` (piper-tts ve ffmpeg gerekir).
  Çıktı mp3, 22050 Hz mono, 48 kbps, -17 LUFS. Betiğin yazdığı sürüm, eaTour içindeki `TV` değerine konur.
