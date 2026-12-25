# Enesler Dil Akademisi – Android uygulaması

Siteyi (https://muhammed-44.github.io/Enesler-Akademi./) telefondaki Chrome motoruyla tam ekran açan Trusted Web Activity uygulaması.

- Derleme: bu klasör `main` dalında değişince GitHub Actions (`.github/workflows/android-apk.yml`) APK'yı derler ve Releases'a yükler.
- İmzalama: `ANDROID_KEYSTORE_BASE64` ve `ANDROID_KEYSTORE_PASSWORD` Actions gizli değerlerinden okunur. Anahtar değişirse kurulu uygulamalar güncellenemez ve adres çubuğu geri gelir.
- Adres çubuğunun gizlenmesi: https://muhammed-44.github.io/.well-known/assetlinks.json dosyası (Muhammed-44.github.io deposu) imzalama anahtarının SHA-256 parmak izini içerir.
- `FotoActivity`: başkasının profil fotoğrafını tam ekran gösterir, ekran görüntüsü siyah çıkar (`FLAG_SECURE`). Yalnız kendi Supabase sunucumuzdaki `profil` kovasından yükler.
