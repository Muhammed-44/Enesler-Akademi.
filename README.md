# Enesler Dil Akademisi

ENESLER Fen ve Teknoloji Proje AİHL için Arapça ve Kur'an öğrenme platformu.

- 92 seviyeli diyalog (A0–C1): Türkiye ve Türk cumhuriyetleri/özerk bölgeleri temalı, tam harekeli metinler ve Türkçe tercümeleri
- Her metin için kitapla uyumlu alıştırmalar: Eşleştirme, Soru–Cevap, Doğru/Yanlış, Boşluk Doldurma ve 9 soruluk Dinleme Çalışması
- Kelime Bankası, kelime testi, dinleme alıştırması, Kur'an okuma alanı, ilerleme takibi

## Çalıştırma

Tek dosyalık bir sitedir: `index.html` dosyasını tarayıcıda açmanız yeterlidir.

## GitHub Pages ile yayınlama

Settings → Pages → Source: **Deploy from a branch** → Branch: **main** / **(root)** → Save.
Birkaç dakika sonra site `https://muhammed-44.github.io/Enesler-Akademi./` adresinde açılır.

## Android uygulaması (APK)

`android/` klasörü, siteyi telefondaki Chrome motoruyla tam ekran açan bir Android uygulamasıdır (Trusted Web Activity). Uygulama sitenin canlı adresini açtığı için site güncellenince APK'yı yeniden derlemek gerekmez.

- `android/` klasöründe bir değişiklik `main` dalına gönderildiğinde GitHub Actions APK'yı otomatik derler ve **Releases** bölümünde yeni bir sürüm olarak yayınlar. Elle başlatmak için: **Actions → Android APK → Run workflow**.
- Her zaman en son sürümü veren indirme bağlantısı: https://github.com/Muhammed-44/Enesler-Akademi./releases/latest/download/EneslerAkademi.apk
- Sitede menüdeki **Mobil Uygulama (APK)** bölümünden indirilip paylaşılabilir.
- İmzalama anahtarı depoda tutulmaz. Kalıcı bir anahtar için **Settings → Secrets and variables → Actions** bölümüne `ANDROID_KEYSTORE_BASE64` (anahtar dosyasının base64 hâli) ve `ANDROID_KEYSTORE_PASSWORD` eklenmelidir. Bunlar yoksa her derleme geçici bir anahtarla imzalanır ve yeni bir sürümü kurmadan önce eski uygulamanın kaldırılması gerekir.
