# Bilge'nin site tanıtımı: ses dosyaları

`tour/fahrettin/` (Ses 1) ve `tour/fettah/` (Ses 2) klasörlerinde aynı 15 dosya bulunur. Dosya adı, `index.html` içindeki
`<script id="eaTour">` adımının `k` anahtarıdır:

merhaba · menu · panel (yalnız öğretmen) · masa · odev (yalnız öğrenci) · sohbet · okuma · kuran · ingilizce · ceviri · oyun · seri · bilge · ust · bitti

- Okunan metinler `araclar/tur_ses.py` içindeki `METIN` sözlüğündedir. Ekrandaki yazı değişirse önce orası güncellenir.
- Sesler Piper ile üretilir: Ses 1 = `tr_TR-fahrettin-medium`, Ses 2 = `tr_TR-fettah-medium` (ikisi de CC0).
- Üretmek için: `python3 araclar/tur_ses.py <model klasörü>` (piper-tts ve ffmpeg gerekir). Çıktı mp3, 22050 Hz mono, 48 kbps, -17 LUFS.
- Betiğin sonunda yazdığı sürüm, eaTour içindeki `TV` değerine konur; böylece cihazlar yeni sesi indirir.
