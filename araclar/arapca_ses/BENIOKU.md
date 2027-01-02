# Doğal Arapça sesler

Arapça diyalogların satırlarını ve kelimelerini bir kez okutup `ses/ar` klasörüne mp3 olarak koyar. Site kayıtları çalar; ses üretimi öğrencinin cihazında ya da sunucuda yapılmaz.

- Ses modeli: `oddadmix/tiny-voca-arabic-v2.1` (Hugging Face, sürüm 4f367b2eaa60e9c6670cbd808b931d793bbcc983, Apache-2.0). Depoda durmaz; `onnx/model.onnx` ve `onnx/model.json` çalışma klasöründe `tiny/onnx/` altına konur. Sesler yapaydır, uygulamada böyle yazılır.
- Çalışma klasörü: `ARSES` ortam değişkeni.
- Sıra: `hazir.py`, `kaydet.py`, `kodla.py <depo>/ses/ar`, `dinlet.py <depo>/ses/ar satir 0`, `sureler.py`.
- Ayet, hadis, dua ve Elif Ba kayıtları buraya girmez.
