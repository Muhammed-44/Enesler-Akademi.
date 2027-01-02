# Enesler Akademi – notes for Claude

The user writes in Turkish; answer in Turkish.

## Bekleyen iş: "1,2,3,4,5" = Pro üyelik sistemi

When the user writes **"1,2,3,4,5"** (or "1 2 3 4 5"), they mean: start the
**Pro membership system** that was planned on 14.12.2026 and put on hold.
Do not ask what it means; confirm in one line and start.

What the user asked for:

1. **Plan screen on first login**, shown before the start screen: two cards,
   "Ücretsiz Plan – 0 TL" with a "Free planda kal" button, and "Pro Plan –
   29,99 TL / ay" (badge "Yıllık 299,99 TL (%16,6 Tasarruf)", "En Popüler")
   with a "Pro plana geç" button. The same choice must also be in
   **Profil ve Ayarlar** (membership card with status and end date).
2. **Free plan is really locked** (server-checked status, not just hidden):
   - Dialogs: only the first dialog of each level (A0, A1, A2, B1, B2, C1),
     6 in total; the other 86 are Pro.
   - Word games: only "Kaydır: Doğru mu, Yanlış mı?" and "Hafıza Kartları"
     are free; "Puan Çarkı" and "Tabu" are Pro.
   - Themes: only "varsayilan" and "beyaz" are free; all others are Pro.
   - Basic word bank stays free. Elif Ba, Kur'an, Tecvid stay free.
   - Pro extras from the design: all dialogs, all games, all themes,
     daily +30 bonus points (once per day, UTC+3, enforced in the database),
     smart word review (not built yet).
3. **Admins ("Yönetici") and the super admin ("Admin") are exempt** and get
   everything. Teachers are not exempt unless the user says otherwise.
4. **No payment yet**: "Pro plana geç" asks for a code ("Size verilen kodu
   girin"). A valid code turns the account Pro. Create **10 codes**, give
   them to the user **only in chat**, store only their SHA-256 hashes in the
   SQL file (the repo is public). One use per code; limit wrong attempts.
   Ask or state how long a code gives Pro (proposal: 1 year).

Reference: the user's PDF "Enesler Akademi — Pro Üyelik Sistemi" (13 pages,
not in the repo) and a mockup of the two plan cards.

Findings from the code (for the implementation):
- Themes: `ENT.apply(name)` / `ENT.cur()`; picker `#thPop .thdot[data-th]`.
- Games page `#page-oyunlar`, buttons `[data-g=cark]`, `[data-g=tabu]`;
  pages `kaydir`, `hafiza`, `cark`, `tabu`; navigation via `showPage(id)`.
- Dialogs live in the academy app inside `#akFrame` (gzip+base64 srcdoc):
  `const D=[{id,lv,...}]`, views object `V={hm,lib,rd,...}`, `go(v,a)`,
  list renderer `ls()` (items `.dc[data-go=rd][data-a=id]`). It can be
  patched at runtime from the parent with `contentWindow.eval(...)`
  (wrap `V.rd` and `ls`).
- Points are saved with `rpc('set_points',{p})` (supabase/v3.sql).
- Hash helper pattern: `encode(extensions.digest(x,'sha256'),'hex')`.

### Status (20.12.2026): BUILT, then PAUSED at the user's request

The Pro system was built (v25, v26, v27 server; eaPro module in index.html)
and is now switched OFF until the user says "1,2,3,4,5" again. On that
command, first ask what to change (the user wants to review in detail which
parts are Pro and which are free), then turn it back on:
- index.html: `<script type="text/plain" id="eaPro">` -> `<script id="eaPro">`;
  delete `<script id="eaProPaused">` and `<style id="eaProPausedCss">`.
- Restore texts removed in the pause commit: chat quota line ("Pro · "),
  profile meta (plan label), intro tour last step, academy iframe
  `const locked=a=>!window.__PRO&&!FREE.has(+a);` (now `a=>false;window.__PRO=1;`).
- Server: new vNN.sql restoring `ea_is_pro_id` from v25.sql (v34 made it
  `select true` for everyone; pro_until data is untouched).
- Guide: restore section 3 "Ücretsiz ve Pro Plan" and the PRO tags from git
  history (commit 8f7b24b..ed03dae era, file kilavuz/kilavuz.html).
- 20 codes (v25 + v26) were already given to the user in chat; never write them
  in the repo.
- Roles stay as they are: Öğrenci, Öğretmen, Yönetici, Admin.

## Working rules for this project

- Before every commit that changes index.html run `./surum.sh` (sets
  `window.EA_BUILD` in index.html and `surum.txt` to the same UTC stamp; the
  site reloads itself once when surum.txt is newer).

- Site: single `index.html`, GitHub Pages
  (https://muhammed-44.github.io/Enesler-Akademi./). The Android app loads
  the live site. Backend: Supabase project `obmaexhbhkcvcndxbmzt`.
- Server changes go in a new `supabase/vNN.sql` (last one: v22.sql). The
  user pastes it into the Supabase SQL editor: keep it ASCII only, no
  comments, no leading indentation, small files.
- Never put the super admin's e-mail address, passwords, keys or Pro codes
  in the repo.
- Commit on `claude/amazing-galileo-xcccot` and push it to `main` as well.

## Kullanım kılavuzu (her değişiklikte güncelle)

The user asked (16.12.2026): every new feature or change must also update the
user guide text in `kilavuz/kilavuz.html` (Turkish, A4 print CSS).
Update (19.12.2026): do NOT rebuild the PDF on every change. Edit the HTML
each time and add 1 to the number in `kilavuz/bekleyen.txt`; when it reaches
10, run the rebuild below, reset the file to 0 and tell the user the PDF was
refreshed. Rebuild: run `node kilavuz/olustur.js`: it rebuilds
`kilavuz/Enesler_Akademi_Kullanim_Kilavuzu.pdf`, the page images
`kilavuz/sNN.webp` and `kilavuz/sayfalar.json` (page count; the in-app viewer
reads it). Commit them together with the feature.

## Kur'an Akademisi yol haritası (20.12.2026, kullanıcı başlattı)

The user is now improving the Kur'an Akademisi section step by step:
1. **Fihrist** (topic index): a reference tool listing sure/ayet/topics
   alphabetically or thematically (not part of the mushaf). Model:
   https://www.kuranmeali.com/Fihrist.php ; add helpful extras (search,
   tap reference -> open that ayet in the reader).
2. Remove the sub-menu under the Kur'an items in the sidebar (Başlangıç:
   Besmele, Kur'an öğrenme basamakları, Okuma hedefi, Okuma kontrol
   listesi, Öğretmenle kontrol).
3. **Kur'an Okuma**: make it like https://quran.com/tr and
   https://acikkuran.com/ (surah list, meal, kelime kelime anlam,
   audio, etc.).
Sidebar Kur'an Akademisi section: "Kur'an Okuma" and "Fihrist" buttons;
keep Elif Ba, Kelime Kelime İnceleme and Tecvid (to be improved later).
Data today: academy iframe loads all 114 surahs from alquran.cloud
(quran-uthmani + tr.diyanet, cached as localStorage eaQ_<n>), audio from
everyayah.com.
Standing rule (20.12.2026): everything built in Kur'an Akademisi must follow
"pro tema yap" (refined, sober, academic look on phone, PC and APK) without
the user having to repeat it. Reference videos showed quran.com (word tap
popup, Ayet Ayet / Okuma modes, surah sidebar) and acikkuran.com (word popup
with root, Kelimeler table, many meals, Kökler index by Arabic letter).
Standing rule (20.12.2026): avoid duplicate features. If something already
exists elsewhere in the app (e.g. surah/cüz lists in Kur'an Okuma), do not
add it again in another section. Keep the app light: less code running, less
battery, less storage.

## Durum notu (20.12.2026, yeni konuşma için)

- Last server file: supabase/v34.sql (next is v35). kilavuz/bekleyen.txt = 0:
  the NEXT guide edit makes it 10 -> rebuild the PDF, set VV page count
  (`var N=..,VV=''` in index.html from kilavuz/sayfalar.json), reset to 0,
  send the PDF to the user.
- Style overrides are appended as `<style id="...">` blocks before `</body>`
  in index.html (e.g. eaNavPro2, eaNavIcons, eaTopSolid, eaHeadPro). Use
  `html body ...` selectors with !important; check `assert s.count(a)==1`
  when replacing text with Python.
- Sidebar: hidden items are hidden with `display:none!important` rules.
  NEVER set `display` on `#sidebar .nav a` (it unhides them). Do not add
  buttons, sub-menus or arrows when the user asks only for a visual polish.
- Page headers: `.page-head .sub` descriptions are hidden everywhere except
  #page-masa and #page-dashboard (dynamic greetings).
- Kur'an module sources live outside the repo (were in the old scratchpad);
  edit the built blocks in index.html directly (`eaQuranCss`/`eaQuran`,
  `eaEbxCss`/`eaEbx`). Data: kuran/k/NNN.json, kuran/kok/*.json.
- Test locally: `python3 -m http.server 8765` in the repo + Playwright
  (Chromium preinstalled); check phone 412px and PC 1366px, turquoise theme.
- The user wants short answers and fewer tokens; work efficiently.
- 20.12.2026 later: Elif Ba "Alıştırmalar" now has 6 games inside the eaEbx
  module (Hafıza, Quiz, Klavye, Kelime Kurma, Benzer Sesler, Harf Şekilleri;
  code under `/* alıştırmalar / oyunlar */`, styles `eaEbxGames`). Audio uses
  window.eaSayAr. Odak ambient sounds removed. Kalın harf = orange, peltek =
  blue (`eaEbxLg`). Page/lesson descriptions removed (Elif Ba, Tecvid units,
  Çalışma Masası, Odak, word bank, academy Kelime Bankası/Diyalog Testi);
  keep only texts needed to understand a screen (game rules, calendar legend,
  Dinleme instructions). kilavuz/bekleyen.txt = 0.
- Elif Ba lessons (except sk, nd) use the player in eaEbx `/* ders oynatıcı */`
  (PL state, lesson(), pnHTML, prun; real word audio audio.qurancdn.com/wbw for
  ASW/ZLW words). eaSayAr(t,rate,cb) has an end callback.

## Elif Ba gerçek ses kayıtları (Noorani Qaida)
- ses/eb/ altında 82 klip (hr harf adları + hr29 Lamelif: Arabic-Alphabet-master 29_laaa, hk hareke özeti, tn tenvin özeti, md med özeti). Eşleştirme: ses/eb/ESLESTIRME.md.
- eaEbx: CL tablosu + clip(); say() klip yoksa hecede SESSİZ kalır (TTS'e dönme yok, kullanıcı kuralı). Kelimeler (kk/kv) ve 4 dua hâlâ TTS.
- Kaynak repo (noorani-master) lisanssız; kullanıcıya izin uyarısı yapıldı.

- Elif Ba sesleri v2: hr = Arabic-Alphabet harf adlari (dogal uzunluk), hr29 Lamelif = laam+alif. tn_XX/md_XX/cz_XX/sd_XX (XX = L dizini+1). SYN listesi benzetilmis sesleri isaretler (panel: 'Benzetilmis ses'). Uretim betigi: kayitlardan hece bolme + birlestirme (ffmpeg rubberband).

## Dua ve Sureler (eaDuaSure)
- page-dualar, nav 'Dua ve Sureler' (tecvid sonrasi). Sesler ses/ds/{k,n,d}_<id>.m4a (k=kisa sureler derlemesi, n=NAMAZ_DUALARI_539, d=sureler dualar klasoru). Hafiz = everyayah ayet ayet. Metin: alquran.cloud (uthmani, tr.diyanet, tr.transliteration), localStorage eaDS_t_*.
- Elif Ba'dan Namaz Dualari dersi kaldirildi. Tecvid ornekleri exAy() ile kelime kelime (wbw). Fihrist ayet linki VIEW.one -> oneMode (tek ayet, onceki/sonraki).
- Elif Ba tn/md eksik harfler alnawrania n5/n8 gercek kayitlari (SYN listeleri bos). Cezm: b..zı (16 harf) alnawrania n10 gercek kayit (her harfin 5. ifadesi = "ab ib ub" tekrari); elif ve ayn..ye benzetilmis (n10 zi ile bitiyor, n11 icerigi dogrulanamadi). Sedde tamamen benzetilmis: n12 hece listesi degil, kesintisiz anlatim. ElevenLabs STT kotasi bitti.

- Elif Ba ses v6: cz_18 (ayn) noorani ch10 Page20-21 sonu; sd_02/03/05 (b,t,c) noorani ch12 son kelimeler (ث icin Page26-7 ses dosyasi yok); tn_01 elif n5 286.1-287.6. Kalan benzetilmis: cz elif+gayn..ye, sd elif+se+ha..ye. n11 = 11. ders (cezm devami degil). ElevenLabs STT kotasi bitti.
- Elif Ba ses v7: benzetilmis sedde yeniden (scratch syn/build3.py): elif unlusu + harfin unlu oncesi kismi (sizici harfler uzatildi; m n l v icin harf adinin son sessizi) + hece, arada unlu yok. Patlayicilarda 130 ms kapanma.
- Elif Ba ses v8: sedde tamamen tek hoca (alnawrania): se..zi = n10 cezm "aX" + n4 r3 "Xa" (scratch sd4.py); elif,gayin..ye = n4 hemze unlusu + harfin unlu oncesi kismi + n4 hece (sd5.py). n4 hizli bolum sirasi: t d t s(ص) s(س) z zi(ظ) zel se fe be mim vav (seslilik ile dogrulandi).
- Elif Ba ses v9: 15 sedde harfi (elif dal ra sin dad ti ayn gayn fe lam mim nun vav he ye) scratch sd6.py: unlu -> tek uzun sessiz (atempo) -> unlu, capraz gecisli; patlayicilarda 130 ms kapanma. Heceler sessizligin basindan bolunur.

## Performans turu (2026-12-21)
- Akademi iframe içeriği (eski `const B64`) artık `ak.bin` (gzip) dosyasında; `load()` onu `fetch('ak.bin?v=<md5>')` ile ister. İçerik değişirse ak.bin'i yeniden yaz ve v= değerini güncelle.
- Çift gömülü logolar `logo.jpg` ve `logo_s.jpg` dosyalarına taşındı. index.html 6,05 MB → 3,4 MB.
- `<script id="eaIvGov">` (head başı): 250–3000 ms arası "düzeltici" setInterval'ları sekme gizliyken durdurur; kullanıcı/DOM boştayken en çok 6 sn'de bir çalıştırır. Sayaç/oyun/ses/ağ zamanlayıcıları (kaynakta `--`, Date.now, poll, audio… geçenler) dokunulmadan çalışır. Yeni bir zamanlayıcı her saniye doğru çalışmalıysa bu kelimelerden birini içermeli.
- Çökme kaydı 700 ms yerine 5 sn'de bir yazıyor; iki belge çapında MutationObserver gecikmeli (150/200 ms); bkBtn label() artık aynı yazıyı tekrar yazmıyor.
- `eaRedMo`: cihazda "animasyonları azalt" açıksa tüm animasyonlar kapanır.

## Eski tarayıcı uyumu (Pardus akıllı tahta, 2026-12-22)
- ES2018'den yeni sözdizimi içeren iki script (ana uygulama scripti ve supabase-js) esbuild ile es2017'ye indirildi. Yeni kod yazarken `?.`, `??`, `??=`, `||=`, `#özel` alan KULLANMA; kontrol: acorn ile ecmaVersion 2018 parse.
- Akademi içeriği artık düz `ak.html` (GitHub Pages zaten gzip'li gönderir); DecompressionStream kaldırıldı. İçerik değişirse `fetch('ak.html?v=<md5>')` değerini güncelle.
- `<script id="eaCompat">`: globalThis ve structuredClone yedeği; çok eski tarayıcıda kırmızı uyarı şeridi.
- `:has()` içeren karışık seçici listeleri ikiye bölündü (eski Firefox tüm kuralı atmasın diye).

## Kısa komut: "A B C D" = alan adına taşıma rehberi
Kullanıcı "A B C D" yazınca: kendi alan adına (domain) geçişi adım adım, çok detaylı ve sade Türkçe anlat. Sıra:
A) Alan adı almak ve GitHub Pages'e bağlamak (custom domain, DNS kayıtları, HTTPS).
B) Supabase: Authentication → URL Configuration → Site URL + Redirect URLs'e yeni adres. Anahtarlar yeniden girilmez.
C) Google ile giriş: Google Cloud Console OAuth istemcisinde yeni adresi "Authorized JavaScript origins"e ekleme.
D) Kod ve APK: index.html'deki 2 eski adres, android/app/build.gradle launchUrl ve assetlinks, assetlinks.json'ın yeni alan adında /.well-known/ altına konması, APK'nın yeniden derlenmesi. Kullanıcılar bir kez yeniden giriş yapar; cihazdaki tema/anahtar/bildirim izni yeniden ayarlanır.
Kodla ilgili kısmı (D) Claude yapar; panel adımlarında yol gösterir.

## Tahta modu (2026-12-22)
- `html.ea-board`: body zoom 1.3, backdrop-filter kapalı, animasyonlar tek tur (pause DEĞİL; pause giriş animasyonlu içeriği görünmez bırakıyordu). Anahtar: tema penceresinde #fxBoard, Alt+T; localStorage `ea_board`. Erken uygulama eaCompat içinde.
- Eski `#toast` öğesi ve CSS'i silindi; bildirimler `eaTs` (window.toast) ile gösteriliyor.
- Uzun oturum ölçümü (sahte girişle, 5 dk): bellek/öğe/zamanlayıcı birikmesi yok; boşta işlemci ~%2,5.

## Ad değişikliği (2026-12-22)
- Uygulamanın adı artık **Enesler Dil Akademisi** (büyük harf: ENESLER DİL AKADEMİSİ). Ek alırken: Akademisi'ne, Akademisi'nin, Akademisi'ni, Akademisi'nde. Depo/URL yolu (Enesler-Akademi.) ve localStorage anahtarları (enesler_*) DEĞİŞMEDİ.
- logo.jpg artık yalnız amblem (yazısı kesildi; orijinali git geçmişinde). Ad, HTML yazısı olarak altında: açılışta .fx-ad, girişte h1. logo_s.jpg ve icon-192.png zaten yazısız. Kapak stili: `eaKapak`; tanıtım listesi gerçek menüyle aynı olmalı.
- Kullanıcı kuralı (2026-12-22): uygulamada öncelik ARAPÇA. Her yerde Arapça önce, Kur'an sonra yazılır. Bölüm adları: **Arapça Dil Akademisi** ve **Kur'an Akademisi**. Menü kodu başlığı `indexOf('ARAPÇA')` ile buluyor (Oyunlar düğmesini oraya taşır); başlık adını değiştirirken kontrol et.
- Giriş ekranında hiçbir alan doldurulmamışsa yeni sürüm hemen yüklenir (surum.txt denetimi, `ilk`); giriş yapmış kullanıcıda eskisi gibi arka planda.
- Giriş kapağında İngilizce Dil Akademisi öbür akademilerle aynı yazılır ("Yakında" 2026-12-26'da kullanıcı isteğiyle kalktı); bölüm herkese açık (`eaIngilizceKur` → `HERKES=1`).

## Kısa komutlar: 1, 2, 3 (2026-12-22, kullanıcı tanımladı)
- **1** = yapılan işi PC, Android, iPhone, Pardus (akıllı tahta, eski tarayıcı) ve APK'nın hepsi için yap ve kontrol et. Kullanıcı bunun HER işte geçerli olmasını istedi; "1" yazmasa da uygula. (iPhone: Safari/WebKit; `-webkit-` önekleri, güvenli alan boşlukları, 16px'ten küçük input'ta yakınlaşma, sesin dokunuşla başlaması. Pardus: ES2018'den yeni sözdizimi yok.)
- **2** = "pro tema yap" (sade, ağırbaşlı, akademik görünüm).
- **3** = arka planda gereksiz kod, kasılma, fazlalık, tekrar eden şeyleri bul ve kaldır.
- Birlikte yazılabilir ("1 2 3" veya "2 3"). "1,2,3,4,5" AYRI bir komuttur: Pro üyelik sistemi. "A B C D" = alan adı rehberi.
- Karışmasın diye kullanıcıya seçenek sunarken 1/2/3 veya A/B/C/D ile numaralama; seçenekleri adıyla yaz.

## İngilizce Dil Akademisi (planlandı, yapılmadı)
Kullanıcı (2026-12-22): "Arapça Akademisi gibi olacak": çeviri, okuma kütüphanesi (seviyeli diyaloglar), kelime bankası, oyunlar. Menüde sıra: Arapça Dil Akademisi, Kur'an Akademisi, sonra İngilizce. Kodu ayrı dosyada tut, yalnız açılınca yüklensin.
- İsim çerçeveleri 2026-12-22'de kullanıcı isteğiyle TAMAMEN kaldırıldı (kod, stil, 360 KB resim). Geri ekleme. Yalnız avatar çerçeveleri (.fr, yeniCerceve) var. Sunucudaki nframe sütunu boş duruyor; set_my_look nf:null ile çağrılır.
- Giriş/kayıt/silme kodu e-postaya **8 haneli** gelir (Supabase ayarı). Giriş sekmeleri: "E-posta ile" / "Şifre ile".
- Okul PROJE okuludur: adı "Fen ve Teknoloji Proje Anadolu İmam Hatip Lisesi", kısası "Fen ve Teknoloji Proje AİHL". "Proje" sözcüğünü atlama.
- **Temalar (2026-12-23):** seçilebilen 6 tema: varsayilan (Koyu), beyaz (Açık), zumrut (Yeşil), gunbatimi, turkuaz, seker (Pembe). Renkler ENT içinde (vivid=renkli, blk=Koyu, lt=Açık). Yan panel, üst çubuk ve sayfa zemini AYNI renk: var(--c0), `eaTemaZemin`; panele ayrı degrade koyma (kullanıcı göz yorduğunu söyledi). Parlaklık vivid'de l*1.2, blk'de l*58; Açık tema hariç tutuldu. Test: ENT.apply('turkuaz').
- **Hafifletme (2026-12-23, "3"):** index.html 3,3 MB -> 1,65 MB. Ayrı dosyalar: `js/supabase.js` (kütüphane), `js/tabu.js` (Tabu verisi+kodu), `cerceve/*.webp` (13 avatar çerçevesi, adları ve yerleşimi `araclar/cerceve.py` içinde; `yildiz` = "Taş Yıldız", kare, özgün çizim `araclar/cerceve_yildiz.js`). Bunlardan birini değiştirirsen index.html'deki `?v=` değerini md5'in ilk 8 hanesiyle güncelle. mavi/mor/ates/elektrik temaları, sesleri, efektleri ve korkutma modülü TAMAMEN silindi . Efekt döngüsü kapalıyken durur (`kick()` başlatır).
- Zamanlayıcı uyutucu: DOM'a childList değişikliği yazan kod bütün zamanlayıcıları 3 sn uyandırır; periyodik kodda innerHTML/textContent'i yalnız değer değişince yaz (ör. ptsInfo `__h`).
- Gün Batımı teması turuncu (ton 17, vurgu 38).
- **Açık tema:** `eaBeyazCizgi` stili --line'ı görünür yapar (#d0d9d5), kartlar düz beyaz, ana düğmeler yeşil #2a7d57 + beyaz yazı. Eskiden --line zeminle aynıydı. Tabu'nun ana düğmesi Koyu ve Açık'ta aynı stildeki ayrı kuralla kırmızı; o kural silinirse düğme saydam kalır.
- `seker` temasının adı artık **Mor** (ton 276); kimlik `seker` kaldı ki kayıtlı seçimler bozulmasın.
- index.html/ak.html üzerinde `[^{}]*...[^{}]*` türü regex çalıştırma (dakikalarca takılır); str.find kullan.
- **Kur'an mealleri:** ana kaynak api.alquran.cloud, yedek jsDelivr `fawazahmed0/quran-api` (YED eşlemesi). Mealsiz gelen sure asla kalıcı kaydedilmez; meal ayarı kapalıysa sure başlığında "Türkçe meali göster" düğmesi çıkar.
- Üst çubuktaki palet düğmesinin rengi yalnız CSS'te (`eaPaletMeal`); JS ile satır içi renk yazma (tema değişince eski renkte kalıyordu).
- **Yan panel (`eaPanel`, 2026-12-23):** panel ve üst çubuk zemini `--pz` (sayfadan koyu; Açık'ta hafif yeşil-gri), ESKİ "hepsi aynı renk" kuralının yerine geçti (kullanıcı ayrışmasını istedi). Satırlar sırayla iki ton: `data-ton` 0/1 (eaNavReorg atar, gizli satırları saymaz), renkler `--ta/--tb`. Üçüncü renk ekleme. Logo yazısı altın serif, ana başlıklar 12px/800.
- Geniş ekranda sayfalar ortada: en çok 1400px, panel kapalıyken (`body.sbhide`) 1520px.
- **Kur'an Okuma görünümü (`esle()`, `eaOkumaEs`):** Arapça (`.qr-mar`) ve meal (`.qr-mtr`) en çok bir ekran boyunda iki pencere; kaydırma orana göre değil AYETE göre eşlenir (iki yönlü). Ses takibi ve ayete gitme pencere içinde `paneTo()` ile kayar. Kısa sureler içeriği kadar yer kaplar.
- Panel satırlarının çerçevesi bilerek çok silik (dolgu %6, çerçeve %5: 8/7 koyu, 4/0 fazla açık bulundu, bu ara değer): kullanıcı "hayalet" istedi, koyulaştırma.
- **Okuma'da işaretleme:** ayete/meale dokununca ikisi de `.sec` olur ve karşı pencere oraya gelir (ses çalarken `.play`). Kelime penceresi yalnız İŞARETLİ ayette ikinci dokunuşta açılır (meali kapatmasın diye); meal kapalıysa ilk dokunuşta. Ayet numarası `.qr-end>i`, 3 haneli için `data-n="3"`.
- **Sure başlığı (`eaOkumaBas`):** üstte çerçevesiz "‹ Sureler" (`.qr-geri`), altında tek kart: `.qr-info` + `.qr-bar` (Dinle, Ayet ayet/Okuma, A−/A+, Ayarlar). Ayarlar `#qrSet` açılır pencere (`setAc()`). Besmele `besmele.svg` (Scheherazade New U+FDFD, OFL) maskesi; değişirse `?v=` güncelle.
- Testte: ilk girişteki tanıtım (`#eaIntro`) açıkken html/body overflow:hidden olur, yapışkan öğeler kaybolur; hata değildir.
- Panel ana başlık rengi `--hb` (temaya göre); `#streak` üstünde ayırma çizgisi, kutu altın tonlu.
- `.qr-kart` (≥900px): çerçevesiz üç sütun: sure adı | besmele | düğmeler (kullanıcı isteği; "Meal: …" açıklama satırı da kaldırıldı, geri koyma). `#qrAys` eni >1040 `.genis`, <720 `.dar` (Tahta modu; `display:contents`, telefon gibi alt alta). Başlık kartı için `stk()`, üst pay için `ustY()` kullan. Ayar penceresi 300px, kaydırma çubuğu gizli.
- Kaydırma çubukları: tek kural `*{scrollbar-color}` `--ink` %22 (silik); açılış ekranı (`#fxSplash`) varken sayfa kaydırması kapalı.
- Sol sure listesinde arama: `#qrSq` + `sqAra()` (Türkçe harf farkı yok sayılır, numara ve `2:255` çalışır, takma adlar `SQA`). Dar ekranda bu liste yok; "‹ Sureler" sayfasındaki `#qrQ` kullanılır.
- Okuma Kütüphanesi konuşma kartları (ak.html `.ln`): renkler `akRenk` (`--k1..--k6`, tek/çift = iki yakın ton) ve `eaKart`. Koyu temada kartlar koyu kalır (fildişi kart kullanıcı isteğiyle kaldırıldı); Gün Batımı'nda mor/bordo yok, yalnız kiremit + kehribar.
- Mor (seker) temanın vurgu rengi lila (TH hue 268; `vivid` içinde seker için ayrı parlaklık). Camgöbeği/pembe geri gelmesin. Yeşil ve Turkuaz'da da vurgu artık temanın kendi açık tonu (neon sarı kaldırıldı). Metin başlığında (`.rh`) kalın sol şerit ve başlık çubuğu yok.
- Hafifletme (23 Aralık 2026): Okuma Kütüphanesi kapakları `kapak/<no>.webp` (ak.html içine resim gömme). `js/tabu.js` yalnız Tabu/Puan Çarkı açılınca `eaOyun(cb)` ile iner; açılışta yükleme (yüklenince `refill()` Bilge'ye istek atıp günlük hak harcıyordu). 3B çerçeve döngüsü (`wake/loop/bak`) yalnız hareket varken döner. Periyodik kodda aynı değeri yeniden yazma: `childList` değişimi bütün kısılmış zamanlayıcıları uyandırır.
- Okuma metinleri (`#tx .ln`): konuşma kartları (`eaKart`). Çerçevesiz satır denendi, kullanıcı beğenmedi ve kartlar geri geldi; tekrar kaldırma. Kelimeye dokununca ÖNCE asıl (sözlük) anlam: `soz.json` (`l`: asıl hâl|anlam|tür|yalın biçimler, `h`: harekeyle ayrılanlar), ak.html `wSoz` okuma sayfası açılınca indirir. Anlamlar elle yazıldı; düzeltme doğrudan soz.json'da yapılır, sonra ak.html içindeki `soz.json?v=` ve index.html içindeki `ak.html?v=` (md5 ilk 8) yenilenir. Yeni metin eklenirse kelimeleri buraya da ekle; bulunmayan kelime eski `look()`/otomatik çeviriye düşer. Cümle içi tek anlam (`a`/`m`, commit 0685d4b) denendi, kullanıcı "yanlış olmuş" dedi ve geri alındı; tekrar yapma.
- Okuma metinlerinde otomatik çeviri yalnız soz.json inemezse çıkar (ör. قَرِيب için "kapalı" gibi yanlış veriyordu); bankadaki eski `tp:'kelime'` kayıtları `dz()` ile asıl anlama çevrilir. ak.html kendi kaydırma çubuğu kuralını taşır (index.html'deki iframe'e geçmez).
- Kur'an ayet durakları (`.qr-end`): `durak(n)` SVG çizer, rakamlar `RKM` içindeki yollar (naskh-ar.woff2'den). Yazı tipine bağlı metne geri dönme; telefon/tahtada kayıyordu. Vakıf işaretleri (ۖ ۚ ۛ) `wordsHTML` içinde `.qr-bg/.qr-vk` ile kelimesine bağlı, satır yayılınca kaymaz.
- Kur'an Okuma görünümü ("Ayet ayet" / "Okuma") cihazda hatırlanan seçimdir. Herkesi "Ayet ayet"e geçirme denendi, kullanıcı geri aldırdı; `ST.v2` işaretli geniş ekranlar bir kez "Okuma"ya döner.
- Panel satır renkleri (`eaPanel`) TAM DOLU olmalı: `color-mix(..., var(--pz))`, `transparent` değil; `#sidebar`a `will-change` ve satırlara geçiş animasyonu ekleme. Android Chrome yarı saydam zemini parça parça iki kez boyayıp satırı ortadan iki renge bölüyordu.
- Kelime penceresinde (`sheet`) okunan metnin kendi cümlesi GÖSTERİLMEZ (kullanıcı isteği, "her yerden kaldır"); yalnız başka metinden "Örnek cümle". `moreEx` ilk dokunuşta kurulan `MX` dizinini kullanır, her dokunuşta bütün metinleri taramaz. Yalın hâl kutusu denendi, kullanıcı durdurdu.
- Okuma ekranı üst çubuğu (ak.html `#rdU`, stil/betik `rdUst`): sekmeler + oynatıcı + ayarlar tek küçük kartta, sayfayla birlikte kayar. Etiketler bilerek kısa: Dinle/Durdur, Hareke, Anlam. Metin sekmesine dönünce kaldığı yer hatırlanır.
- Telefonda (≤700px) kelime penceresi `#sh` küçük alt kart: kelime solda, anlam yanında, en çok %46 yükseklik; dokunulan satır kartın üstüne kayar. Açıkken üst sayfada `body.ak-sh` ile Bilge düğmesi gizlenir. PC/tahtada sağ sütun aynen durur.
- `ea-jf` (iki yana yaslama) kapsayıcıya verilince `text-align-last:left` Arapçaya da miras kalıyordu; `.ea-jf [dir=rtl]{text-align-last:auto}` ile Arapçanın son satırı sağdan başlar. Kaldırma.
- Seri hatırlatması (v35.sql, pg_cron UTC): hafta içi 14:00+20:00, hafta sonu 09:00+19:00 (TR). push işlevindeki slot (h<16) bu saatlere uyar, değişmedi. O gün seriye basana gitmez. Kullanıcı v35.sql'i Supabase SQL Editor'da çalıştırmalı.

## ENESLER VERSE (canlı yarışma, `verse.html`)
- Ad her yerde ENESLER VERSE (QUIZVERSE değil), yalnız Oyunlar bölümünde. Oyunlar kartı `#eaVs` ancak `qv_ping` çalışırsa çıkar; kullanıcı `supabase/v36a.sql`, `v36b.sql`, `v36c.sql` dosyalarını sırayla çalıştırmalı.
- `js/verse.js` bütün ekranlar (ES5), `js/verse-tema.js` 8 sahne (SVG; hareket soru sırasında durur), `verse/*.json` kaynak. Bu dosyalar değişince `python3 araclar/verse_surum.py`; diyalog/sözlük değişince `python3 araclar/verse_havuz.py` ve `havuz()` içindeki `?v=` artır.
- Arapça sorular tarayıcıda `kurucu()` ile seçilen 3-5 diyalogdan kurulur; kimlik `kavram:biçim`. Zorluk `ZR` (kullanıcı: öğrenciler 13-15 yaş, A0 çok kolay olmalı): cümle uzunluğu, kelime sıklığı, izinli biçimler. Uzun paragraf sorusu ekleme.
- Telefonda soru/cevap metni ASLA gösterilmez, yalnız dört renk. Puan, süre, doğru cevap yalnız sunucuda.
- v37.sql: yöneticiler (`ea_any_admin_id`) 1 oyuncuyla başlatabilir ve kendi odasına girebilir; 4'ten az kişilik oyun liderlik tablosuna sayılmaz. v36b/v36c yeniden çalıştırılırsa v37 de tekrar çalıştırılmalı.
- Ayrı uygulama DEĞİL: `#page-verse` içindeki çerçevede (`#vsF`) açılır; oyun sırasında `html.ea-oyun` ile tam ekran. QR/bağlantı `./?verse=PIN` → giriş → oyun. `verse.html` doğrudan açılırsa uygulamaya yönlenir. Misafir girişi kapalı.
- QR tarama: `BarcodeDetector`, yoksa `js/jsqr.js` (yalnız taramada yüklenir), kamera yoksa fotoğraf.
- Tepkiler: telefon → realtime `qve-<oda>` yayını → yalnız sunucu ekranı; soru sırasında kapalı. Yorumlar `yorum()`, puan farkı `fark()`.
- v38.sql: eşit puanda doğru cevapların toplam süresine göre sıra, `qv_me` içinde `ms/up/dw`, `qv_leave` (lobiden çıkma). v36b yeniden çalışırsa v37 ve v38 de çalıştırılmalı.
- v39.sql: `qv_code` (oda sahibine 8 haneli yönetim kodu) + `qv_board` (kodu yazan cihaz `qv_cohosts` ile ortak yönetici, 10 dk'da 8 yanlış sınırı), `cfg.auto` otomatik geçiş (`oto()`; sonuç 7/10 sn, sıralama 6 sn). En az oyuncu kuralı odayı AÇAN kişiye göre. Kodu alan cihaz dinleme sesini çalmaz (`qv_tah`). v36b yeniden çalışırsa v37-v39 da.
- Yöneten telefonda da tepki düğmeleri var; `#page-verse` açıkken Bilge ve yönetici kalemi gizli (`html.ea-vs`).
- Sahneler (`js/verse-tema.js`) kullanıcının "Oyun Temaları" görseline göre çizildi (10 tema, hepsi SVG kod); görünümü değiştirme. Oyunda sol üstte geri oku (`GERI`, `cikis()`): Akademi'ye ya da VERSE menüsüne.
- Yan panel: 1050 px ve altı (telefon + dik tablet) üstten açılan çekmece, 1051 ve üstü sabit panel + `body.sbhide`. Sınır CSS ve JS'te aynı kalmalı (`wide`, `mobile()`, `mob()`).
- Logo: kullanıcının EneslerVerse logosu (`QV_LOGO('simge'|'yazi'|'')`, `verse/logo.svg`). Dosyada koyu kutu yok, çizim saydam zeminde; Oyunlar kartında açık temalarda CSS filtresiyle koyulaşır, Adaçayı'nda bej olur. Tema 8/9 = marka sahnesi koyu/açık.
- VERSE renkleri uygulamanın temasından gelir: `verse.js` `tema()` `localStorage.enesler_theme` okur, `html[data-tm=…]` değişkenleri `verse.html` sonunda. Menüler (`body.menu`, uygulama içinde zemin saydam) ve varsayılan oyun sahnesi 14 "Uygulama teması" (`body.dz`, düz, resimsiz) böyle boyanır; resimli sahneler 0–13 değişmez. Yeni tema eklenirse `TMA` listesine ve `verse.html`e bir satır.
- Oyunlar sayfasındaki Verse kartı (`#eaVs`) Adaçayı'nda bej zemin; bordo bant, sayfa başındaki bandın aynı açı ve genişlikte devamı (`--e1/--e2`), sağı dolu blok yapma; logo `verse/logo-adacayi.svg` (aynı çizim, iki ton; öbür temaların logosu da bundan üretilir). Verse'ün iç ekranları kullanıcıya göre uygun, dokunma.
- Sağ alttaki Bilge: tam robot (anten, kol, "Bilge" yazısı) ; kafası yalnız Adaçayı temasında köşeli, öbürlerinde yuvarlak. Temanın adı Adaçayı kalır (kullanıcı isteği). Yalnız yüzlü sade düğme denendi, kullanıcı fazla basit buldu. Adaçayı temasında yalnız Taş Yıldız çerçevesi bordo-bakır tonda; öbür avatar çerçeveleri kendi renginde kalır.
- Temaya bağlı parçalar: Bilge robotu `.nb` (n1–n4, renkler `--b1..--b3,--ba,--bd`), seri kutusu ve kartı `--al/--ab/--ay`, sesli görüşme ekranı `--vz/--vm/--vh/--vg`; sabit renk yazma.
- Henüz yok: süreli ödev yarışması, turnuva.

## Edebiyat Akademisi (`#edebiyat`): ŞU AN GİZLİ
- Kullanıcı isteğiyle gizlendi (24 Aralık 2026), dosyalar duruyor. "Edebiyat" deyince geri aç: index.html `eaEdebiyatKur` içinde `ACIK=1`, kılavuzda `<!--EDB … EDB-->` açıklamalarını kaldır, kılavuzu yeniden üret. Oyunlardaki ve VERSE'teki Edebiyat dersi açık kalır.
- Kullanıcı isteğiyle Türkçe (A0–C2) bölümü tamamen kaldırıldı (eski dosyalar git geçmişinde, `turkce/`). Türkçe yalnız oyunlarda, ENESLER VERSE'te ve çeviride ders/dil olarak duruyor. Eski `#turkce` adresi Edebiyat'a gider.
- index.html'de yalnız `<script id="eaEdebiyatKur">` var (`EDV` sürümü). Arayüz `js/edebiyat.js` (ES5) + `js/edebiyat.css`. Bunlar ya da `edebiyat/**` değişince `python3 araclar/edebiyat_surum.py`.
- Veri: `edebiyat/index.json` (`siniflar`, `kaynakca`, `not`, `metinler`; `hazir:true` olan tema açılır) ve `edebiyat/<sinif>-<tema>.json`. Yeni tema eklenince `metinler` listesini de doldur. Doğru şık veride ilk sırada, arayüz karıştırır.
- Zor kelimeler: `araclar/edebiyat_sozluk.txt` → `python3 araclar/edebiyat_sozluk.py`.
- BEKLEMEDE: kullanıcı "Edebiyat" diyene kadar 10, 11, 12. sınıf içeriğine başlama, önerme.
- Dolu: Hazırlık ve 9. Eksik: 10, 11, 12. İçerikler özgün; kitaptan alıntı yok. Temalar 2026 TDE programından (mufredat.meb.gov.tr).
- İlerleme `ea_tr_<kullanıcı>`; ses `sesAta` (kadın/erkek/yaşlı), anahtar varsa ElevenLabs (`enesler_el_key`), önbellek `ea-tr-ses`.
- Kullanıcı kuralı: kaydırınca üstte kalıp içeriği örten şerit OLMAZ; yalnız `.topbar` sabittir. Telefonda metinler sola yaslı.

## Oyunlar, Çeviri ve soru bankası (DİĞER bölümü)
- `window.OYD` (index.html, `#eaOyd`): oyunların ortak ders/seviye katmanı (Arapça, Kur'an, Türkçe, Edebiyat, İngilizce; `localStorage.enesler_oyun_ders`). Arapça `js/tabu.js` DKW'den, diğerleri `oyun/<ders>.json`'dan gelir. Kaynak metin `araclar/oyun/*.txt`; değişince `python3 araclar/oyun_veri.py` çalıştır, index.html'deki `.json?v=` değerini de değiştir. `js/tabu.js` değişince `?v=` özeti elle güncellenir.
- Oyun görünümü tek yerde: `#eaOyCss` (body sonunda, eski oyun stillerini bilerek ezer). Sade: tema vurgusu + `--ink` tonları, renk cümbüşü yok.
- Çeviri (ak.html): Google `dt=bd,at` ile numaralı/gizlenebilir anlamlar, Latin okunuş (zh, hi, bn, ru, ur; Arapça bilerek yok), küçük mikrofonlar. Çerçeve (`#akFrame`) ekrandan uzunsa `ea-ak-lock` kalkmalı ve çerçevenin `overscroll-behavior`u boş olmalı; yoksa telefonda sayfa kaymaz.
- Kelime Düellosu: dersi davet eden seçer (`OYD.bar()`), soruları o kurar ve `ready` yayınıyla rakibe gönderir; SQL gerekmez. Paket gelmezse iki taraf da eski `qs(seed)` Arapça listesine döner.
- Hafıza Kartları (`HZ`): 6/8/10 çift, rekor anahtarı `enesler_hafiza_best`+çift; `sigdir()` uzun yazıyı karta sığdırır.
- ENESLER VERSE soru bankası: `araclar/verse_ders/<ders>.txt` → `python3 araclar/verse_havuz_ders.py` → `verse/d/<ders>.json`. Ek satırlar: `g|soru (# = A)|soru (# = B)|eşleştirme başlığı` + `p|A|B` ve `y|olay|yıl`; dil kelimeleri `araclar/verse_kelime_ingilizce.txt` / `_turkce.txt` (`kelime|anlam|cümle|çeviri`). "Karışık" derslerden eşit pay alır. Bölümler `#9.1`…`#12.2` (sınıf.dönem), dillerde `#A0`…`#C1`. `k|Kavram|Tanım` satırından her oyunda beş ayrı soru biçimi kurulur (`kavP`); aynı bölümde kavram ve tanım tekrar etmemeli, tanımlar başka kavrama da uymamalı.
- `js/verse-uret.js` (matematik, fizik, kimya, biyoloji sayı soruları) ve `js/verse-dil.js` (Türkçe, İngilizce, Arapça dil bilgisi) kurala göre soru üretir, yalnız gerekince yüklenir. Arapçada soruların %40'ı dil bilgisi, kalanı seçilen diyaloglardan. Bunlar, `oyun/*.json` ya da `js/verse*.js` değişince `python3 araclar/verse_surum.py`.
- Soru türleri `kd`: yok=çoktan seçmeli, `dy`, `es`, `si`, `ac`. Süre zorlukla artar, asla azalmaz (`diz`).
- `supabase/v40.sql` yeni soru türleri için (kullanıcı çalıştırdı, 23 Aralık 2026: `v40_kurulum_tamam`); v36b/v36c yeniden çalışırsa v37–v40 da tekrar çalıştırılmalı. Çalışmadığı sunucuda canlı oyunda yalnız çoktan seçmeli gelir (`qv_ver`<40), tek başına oyunda hepsi var.

## Açılış ekranı (`#fxSplash`) hızı
- Açılış ekranının bütün biçimleri `#fxSplashPro` içinde, ekranın hemen üstünde kalmalı. Sayfa sonuna yazılırsa bütün dosya inene kadar görünmez.
- `#preCv`: gizli sayfa yüklenirken çizilmesin diye `content-visibility:hidden`; DOMContentLoaded'da kalkar.
- head'deki `preload` satırlarında `logo.jpg` ve `js/supabase.js` sürümleri (`?v=`) aşağıdaki kullanımla aynı olmalı.

## Sohbet tikleri ve mesaj düzenleme (v41.sql)
- `chat_reads` (grp,user_id,kind 1=ulaştı 2=görüldü,upto,at). İstemci: `chat_got` (uygulama açılınca / yeni mesajda), `chat_seen` (sohbet açık ve sayfa görünürken, yalnız yeni mesaj varsa), `chat_ticks` (en geride kalan üyeye göre), `chat_msg_info` (yalnız gönderen). Haberleşme: `cm-` kanalında `rd` yayını; yedek 25 sn, yalnız sohbet açıkken ve mavi olmamış mesaj varken.
- Üye olmayan yönetici sohbete bakarsa görenlere yazılmaz.
- `edit_class_message`: herkes kendi mesajını, yalnız yönetici başkasınınkini (öğretmen dahil başka kimse değil). Yönetici düzenlemesi `admin_log`'a `msg_edit` olarak yazılır, mesajda "yönetici düzenledi" görünür.
- v41 kurulana kadar tek tik görünür, düzenleme/bilgi kurulum uyarısı verir.

## Sohbet güvenliği, bildirim, @bilge (v42a, v42b, v42c.sql; sırayla kurulur)
- v19 canlıda kurulmamıştı (gdesc yoktu); içeriği v42b başına eklendi.
- v42a: kural sözlüğü `ea_mod_words` + `ea_mod_scan/report/crisis`. v42b: `chat_check` (istemci ön denetimi, kaydı da yazar), `ea_chat_guard` tetikleyicileri (tarayıcı atlansa da engeller; hata `EA_GATE:`/`EA_MOD:`), yaptırımlar `chat_limits`, kayıt `chat_mod` (metin 30 gün), push çağrısı. v42c: `my_chat_quota`, `set_chat_mute`, `chat_bilge`, `chat_appeal`, `my_chat_mod`, `admin_chat_mod/act` (yalnız yöneticiler).
- Sınırlar: 500 karakter, 10 mesaj/dk, 300 kelime/30 dk; Pro dahil herkes için.
- `push` işlevi: `chat` (gruba bildirim + yapay zekâ denetimi), `check` (göndermeden önce), `sys`. Yapay zekâ denetimi yalnız Supabase gizli anahtarı `GEMINI_API_KEY` varsa çalışır; yoksa kurallar tek başına çalışır.
- İstemci: `chk/modNo/appeal/myMod/bilge/setMute/nBan/onNew` (sohbet kapanışı), yönetici kartı `eaModAdm`, görünüm `eaChatPro`. v42 yoksa eski hâl çalışır. Bilge baloncuğu grup içinde gizli (yerine @bilge).
- v43.sql: `ea_chat_ev` ile ankete oy veren ya da sonradan yazan üye "gördü" sayılır (v41 öncesi okumaların kaydı yok). İstemcide gönderim sırası `OUT`/`run`/`outH`: gönderiliyor, gönderilemedi (Tekrar dene / Sil), internet gelince kendiliğinden yeniden dener.
- v44.sql (v43'ü de içerir): argo türü (`argo`: engeller, ceza yazmaz), `class_poll_voters`, `class_reacts` + `class_react`/`class_reacts_get`. İstemci: basılı tut/sağ tık menüsü (`menu`, `.v3-mov`), sağa kaydırıp yanıtlama, `votes`, `delAsk`, `rx*`. Sadece "@bilge" yazılınca hazır karşılık (yapay zekâ hakkı harcamaz).
- Sayfadaki emoji temizleyici yüklenirken script metnini de temizler: JS içinde emoji `\\uXXXX` ile yazılmalı, kapsayıcıya `data-emoji` konmalı.
- `bgN`: push işlevi eskiyse uygulama arka plandayken sohbet bildirimini istemci gösterir.

## v45.sql: sınıflar, çeviri, süreli mesaj, üye arama, uygulama kapalıyken iletim
- Sınıflarım (`#snC`): `teacher_classes`, `create_classes`, `rename_class`, `delete_class`. Her sınıf bir `chat_groups` kaydı; ana sınıf hâlâ `profiles.teacher_id`.
- Süreli mesaj `class_settings.ttl` + `class_messages.expires_at`; sohbeti temizle `chat_clears` (yalnız o kişi). Üye arama `find_members`.
- Yönetici ve admin (`ea_any_admin_id`) bütün sohbet/Bilge sınırlarından ve mesaj denetiminden muaf. v42 yeniden çalışırsa v44 ve v45 de çalıştırılmalı.
- `chat_got_push(ep)`: bildirim cihaza ulaşınca `sw.js` çağırır, "iletildi" yazılır; anon açıktır, yalnız kayıtlı bildirim adresiyle çalışır.
- Grup ayarları `grp()`, sınıflar `gx-*`. `eaGrpSheet` dışarı dokununca kapatır; ayarlardan açılan pencereler (`#v3Rd`, `#eaTs`) hariç tutulmalı. Geri tuşu yığını `SUBS`/`K`.
- HD profil fotoğrafı: listelerde `profiles.photo` (360 px, ≤60 bin karakter), tam ekranda Storage `profil` kovası (özel, 4 MB, en çok 2160×2160 JPEG; `supabase/v49.sql`). Dosya yolu = kişi + küçük fotoğrafın özeti (`hp()`); küçük fotoğraf değişirse eski HD görünmez. Kova yoksa sessizce küçük fotoğraf açılır. Kayıt `eaPhHd`, imzalı adres `hd()`.
- Profil penceresi `#eaPf` (`<style id="eaPfPro">`), fotoğrafa dokununca tam ekran `#eaPfV` (WhatsApp mantığı). `eaGizJs`: yalnız `#eaPfV` açıkken pencere odağı gidince siyah ekran (yönetici ve kendi fotoğrafı hariç). Yeni avatar rengi kuralı yazarken `:not(.ph)` ekle, yoksa harf fotoğrafın üstüne biner. Web sayfası ve TWA ekran görüntüsünü engelleyemez; bu yüzden APK'da ayrı ekran var: `FotoActivity` (FLAG_SECURE), site `yerel()` ile `intent://foto` açar, yalnız uygulama `?apk=2` ile açıldıysa. iPhone ve tarayıcıda engel yok.
- `v45.sql` tek dosyadır: v43 + v44 + v45 içinde (`v43_44_45_kurulum_tamam`).

## "Sade" teması (anahtar `akademi`)
- `data-tema=beyaz` + `html.tema-akd`: Açık Tema'nın bütün kurallarını kullanır, renkleri `<style id="eaAkd">` ezer. Bu blok üretilir: elle değiştirme, `araclar/tema_akademi.css` ya da Açık Tema kuralları değişince `python3 araclar/tema_akademi.py`.
- Zemin fildişi #F6F1E6, kart #FFFCF5, lacivert #21407A; mat altın #B38B43 yalnız seri, rozet ve başarılarda. Panel ve logo alanı fildişi (kullanıcı lacivert kutuyu istemedi), lacivert yalnız yazı ve seçili satır.
- Kullanıcının telefonu panodan 20 000 karakterden sonrasını kesiyor: SQL dosyaları 16 000 karakteri geçmemeli. v45 bu yüzden `v45_1..3.sql` olarak kurulur.
- v45_1..3 ve yeni push işlevi canlıda kurulu (24 Aralık 2026, dışarıdan doğrulandı).
- VERSE karakterleri: kullanıcının kendi (yapay zekâ ile yaptığı) 16 karakteri ve 16 süsü. `python3 araclar/verse_karakter.py <süsler.jpg> <karakterler.jpg>` (scipy ister) → `verse/k/k*.webp`, `s*.webp` (hacim gölgesi dahil). Oturma noktaları, boyut ve çizim `js/verse-avatar.js` (`QV_AV`); numara = 100 + karakter + 24*(şapka + 24*(aksesuar + 12*renk)). Başka çizim ekleme; hepsi her karaktere oturmalı (kurbağanın ayrı ölçüsü var).
- Karakter güçleri: metinler `js/verse.js` `GUC`, hesap sunucuda `supabase/v46.sql` (`qv_power`, `qv_pwscore`, tablo `qv_pow`). Oyunda bir kez (Baykuş 2), Ayı pasif. Kurbağa atlayışı `opt=255`. Doğru cevap yalnız Robot'un o sorusunda telefona gider. Oda ayarı `cfg.pw` (yoksa açık). `qv_ver()<46` ise güç ve süs gizli, yalnız karakter ile 3 renk seçilir.
- Duraklatmada açık uçlu cevap silinmez (`#pg.du`).
- Karakterler sağa sola DÖNMEZ/KAYMAZ (kullanıcı istemiyor): hep karşıya bakar, yalnız tabandan sabit hafif nefes (`nefes`); şapka ve aksesuar karakterle aynı katmanda çizilir.
- VERSE süre: 10–120 sn ya da süresiz (86400, v47). Rakip etkisi soru süresinin 1/5i (en az 4 sn, süresizde 15); Tembel Hayvan +%50 süre ve kendine +300. 14 tema (10–13: Kütüphane, Volkan, Şeker, Ay Üssü); açık temalarda --gc güç adı rengi.
- Bilge yazımı: `SYS` içinde YAZIM kuralları, `yazim()` her cevaptan emojiyi ve cins ada gelen kesmeyi temizler, `yarim()` yarım sohbet mesajına yapay zekâsız karşılık verir. Ücretsiz servis (pollinations) ağ başına günde 100 cevapla sınırlı (402 FREE_LIMIT); okul ağında çabuk dolar.
- Seri: yalnız sunucudan (`eaStreakSrv`), son değer `ea_seri_<kullanıcı>`; tarayıcı sayacı kaldırıldı (yavaş ağda yanlış sayı gösteriyordu). `enesler_streak_*` bugüne aitse bir kez hesaba işlenir ve silinir. Görünüm `eaSeriCss`, kutlama `#eaSeriK`. Sade teması animasyonu `yildiz()` (ENG.akademi).
- Seri kutlama kartı (`#eaSeriK`) ve paneldeki seri düğmesi her temada o temanın kart/vurgu rengini kullanır; tek sabit renkli (kahverengi/altın) kart yapma, kullanıcı "arka plandan alakasız" dedi.
- VERSE katılma ekranı: `.kt0/.kt1`, QR alanı `.qv` her cihazda KARE (en çok 340px / 46vh), geniş ekranda QR solda PIN sağda; durumlar `ac` (açılıyor) ve `on` (canlı), `#jx` kamerayı kapatır.
- Yönetim Paneli sekmeleri (`#admTabs`) yapışkan DEĞİL (relative); `top` verme, 75px kayıyordu. Tema renkleri `eaAdmTema`. Test: `gorA.js` + `fakeA.js` (am_i_admin=true).
- Seri alevi: Google Noto Animated Emoji 1f525 (CC BY 4.0, atıf Telif Hakları metninde; silme). `seri-alev.webp` durağan (panel, günler), `seri-alev-canli.webp` hareketli (kutlama kartı). Gün şeridi `.sr-g` + hedef çubuğu `.sr-h` panel ve kutlama kartında ortak.
- Bildirim metinleri: `js/bildirim.js` (`eaCanli`), sunucudan gelen sade metni emojili hâle çevirir; sw.js (importScripts) ve `eaNotify` kullanır. push/index.ts'deki başlık/gövde kalıpları değişirse burayı da güncelle. Emoji `\\uXXXX` yazılır. Denetim uyarıları bilerek sade kalır.
- Arkadaşlar sayfası görünümü `<style id="eaArkCss">` (yalnız `#page-arkadas`; profildeki `#igF` penceresi ayrı). `--accent` hiçbir yerde tanımlı değil: tema rengi için `var(--ea-a1,…)`/`var(--ea-a2,…)` kullan.

## Güvenlik düzeni (v49)
- `supabase/v49.sql` = v48 (HD fotoğraf) + güvenlik. Öğretmen kayıt anahtarı ve bildirim anahtarı `ea_secrets` tablosunda; yalnız SQL sonucunda görünür, depoya ASLA yazılmaz. Yanlış anahtarla öğretmen kaydı `EA_TKEY` hatası verir. Anahtarı yenilemek: `update ea_secrets set v = ea_new_key(15) where k = 'ogretmen' returning v`.
- Pro kodu üretmek: SQL ekranında `select * from ea_new_pro_codes(10)`. Kullanılmamış eski kodlar v49 ile iptal.
- `profiles` tablosunda istemci yalnız id, username, name, role, cls, teacher_id, created_at, points, frame, nframe, photo okur. Yeni sütun okunacaksa izin ver ya da `my_profile()` kullan (kendi satırı, istemcide `benim(uid)`). `select('*')` yazma.
- `ea_push_call` `x-ea-key` gönderir; push fonksiyonu `streak/chat/sys` için bunu ister. `tts` oturum ister.
- index.html ve verse.html başında CSP var: yeni dış betik kaynağı eklenirse `script-src`ye yaz. `Function()`/`eval` kullanma. Pencereler arası iletide kaynak denetlenir.
- Tarayıcıda şifre tutulmaz; eski yerel giriş kaldırıldı. Yapımcı e-postaları yalnız özet olarak durur.
- Profil fotoğrafı koruması yönetici dahil herkese uygulanır (yalnız kendi fotoğrafı hariç; kullanıcı isteği 2026-12-25). Android'de `FotoActivity` açılmazsa fotoğraf yerine `#eaPfK` güncelleme kartı çıkar, korumasız `#eaPfV` açılmaz. HD kaydı olmayan fotoğraf küçük ve yuvarlak gösterilir; sahibine `hdBak()` bir kez "yeniden yükle" der.
- Çerçeve resimleri koyu zemine göre çizilmiş; profil penceresinde koyu kapak `.ea-pfh` üstünde durur.
- 2026-12-25 temizliği: yan menüdeki eski profil kutusu, Dil Bilgisi, Rehberlik, Kelime Analizi, Dinleme ve Mahreç, Projelerim, eski Arapça sayfası, eski Fihrist kartı ve eski Tecvid motoru silindi (eski adresler yeni sayfalara yönlenir). `TVL` yalnız ödev seçicisi için kaldı. Kur'an Okuma'daki **Ezber Takibi** ve **Meal ve Tefsir Notları** sekmeleri KULLANIMDADIR, silinmez. Yeni bir öğeyi gizleyeceksen sonradan `display:none` ekleme: ya sil ya da kuralı `<head>` içindeki `#eaIlk`'e koy, yoksa yavaş bağlantıda görünüp kaybolur.
- 2026-12-25 ikinci temizlik ("görünmese bile sil"): eski Elif Ba motoru, köprü kartları, Genel Bakış'ın gizli sayı kutuları, Çalışma Masası'nın gizli iki kartı, geri şeridi, Bilge'yi gizleme düğmesi, profildeki gizli QR/kılavuz kartları (yerine `EA_QR()`, `EA_GUIDE()`), Tabu afişi ve 230'dan çok ölü stil kuralı silindi. `araclar/stil_temizle.py` hiçbir yerde geçmeyen sınıf/kimliklerin stillerini siler; ardından `tema_akademi.py` çalıştır ve eski/yeni ekranları karşılaştır. Ezber, Tefsir, Sınav ve Liderlik açıklamaları sekmelerde GÖRÜNÜR, silme.
- **Tema renkleri (2026-12-25, yayında):** renkli temalarda zemin/kart tonu ve doygunluk `YZ` + `vivid()` içinde; canlılık doygunluktan ve zemin-kart farkından gelir (`eaCam` notuna bak). Bütün temalarda ortak sarı YOK: ikinci renk `--sv` (`eaIkinci`; `vivid` i==10 ile aynı), yeni stilde sabit altın/sarı yazma. Altın yalnız seri, rozet, uyarıda. Sohbet ve ayar pencerelerinin koyu zemini `--gk/--gy/--gu` ile temadan gelir. Sade ve Açık'ın parlaklığı değişmez. Turkuaz tonu 193/187; daha yükseği maviye kaçıyor.
- **Açılış hızı (2026-12-25):** gövde stilleri `<!--STIL-->…<!--/STIL-->` arasında, açılış ekranının hemen ardında durur; yeni stil bloğunu da oraya koy. Açılış ekranı hazır olunca kendi kapanır (`fxGo()`). `sw.js` sayfayı ve dosyaları önbellekten açar (`ea-1`), yeni sürümü `surum.txt` ile alır. `eaUyan()` sayfa değişince düzelticileri hemen bir kez çalıştırır. Sayfa giriş animasyonu bilerek kısa (.16/.18 sn). Telefonda menü ve karartma `100lvh` (`eaMenuDip`).
- **v50.sql:** öğrenci en çok 6 öğretmen, öğretmen en çok 20 sınıf (yönetici muaf, var olanlar silinmez). İlk öğretmen `profiles.teacher_id`, ek öğretmenlerin ana sınıfı `chat_group_members.group_id = öğretmen kimliği`. İstemci `eaJoinClass` penceresi, `my_teachers`/`leave_teacher`; v50 yoksa eski tek öğretmenli hâl çalışır.
- v50 canlıda kurulu (25 Aralık 2026, kullanıcı `v50_kurulum_tamam` gördü). Yeni SQL kurulumu için `kurulum.html` listesini güncelle ve kullanıcıya o sayfayı ver: telefonda elle seçince metnin başı eksik kopyalanıyor.
- **Cam görünüm (`eaCam`, 2026-12-25, kullanıcı isteği):** Koyu tema gri değil parlak SİYAH (`blk` dolgun siyah, zemin #000); koyu zeminli beş temada kart, üst çubuk ve panelde üstten ışık yansıması. Yalnız degrade ile yapılır, `backdrop-filter` ekleme. Yeni kart sınıfı yazınca `eaCam` listesine ekle. ak.html kitaplık kartları `.dc` aynı görünümde.
  Renkli düğmeler de "renkli cam": `eaCam` içindeki iç gölgeli kural; yeni vurgu düğmesi sınıfı o listeye eklenir. `#page-sohbet` kart kuralından bilerek hariç (deseni örtüyordu).
  Renkli dört temada formül: derin zemin (`vivid`, doygunluk .66-.88) + parlak renkli ışıklı zemin üstünde YARI SAYDAM kart (`--cz`), keskin çapraz yansıma ve parlak kenar + parlak düğme (`--b1/--b2`). Beyaz ışık ve orta ton zemin denendi, kullanıcı "canlılık yok" dedi; geri dönme.
  Vurgu değişkenleri `--cb1/--cb2` (`--b1` Bilge robotuna ait, kullanma). Kullanıcı "çok daha parlak" istedi: zemin, yan panel ve kart temanın rengiyle ışır, Koyu'da ışık kırmızı.
  Kartı temanın rengiyle doldurmak denendi, kullanıcı "cam gibi değil" dedi: cam = saydamlık + keskin yansıma.
  Son kademe "çok çok parlak" (kullanıcı isteği, siyah dahil): `--cb1` zemin ışığı, `--cb4` açık çekirdek, `--cb3/--cb2` düğme. Parlak zemine düşen yazı koyu gölgeyle okunur; parlaklığı kısma. Açık/Sade'de yalnız düğmeler camsı.
  Renkli zemin `html` öğesinde (body'de `fixed` uzun sayfada büyüyordu), body saydam.
  Kart saydamlığı kullanıcı isteğiyle %50 (`--cz`), tonu koyu; daha dolgun yapma.
  SON HÂL (2026-12-25): renkli temalar da siyah gibi kurulu: çok koyu zemin `--cd0` + köşelerde neon ışık `--cb1/--cb4` + %42 kart + yansıma temanın renginde (beyaz yansıma ve baştan başa açık zemin rengi soldurdu, geri dönme).
- Tema geçiş animasyonu `eaThxJs` içindeki `P` tablosundan gelir; yeni tema eklenince oraya da satır yaz (Sade eksik kalmıştı).
  Küçük parçalar da cam: menü satırları (iki ton aynı rengin açık/koyusu, gri yok), input/select, `.eo-av`, `.btn.light`, sekme şeritleri `eaCam` sonundaki listelerde. Mat kalanı `$S/mat.js` benzeri taramayla ara.
  Açık ve Sade de cam: zemin açık kalır, köşelerde hafif renk; değişkenler `--lg/--l1/--l2/--lt0/--lp/--lw` (`eaCam` sonu).
  Açık/Sade ışık renkleri Okuma Kütüphanesi'ne `__akth` içindeki `--l1/--l2/--lw` ile gider; değişince iki yerde birden değiştir.
  Açık/Sade SON KURAL: "siyahın beyazı" — saf beyaz (Sade çok hafif fildişi) zemin, renk yalnız iki köşede, parlaklık beyaz yansıma ve keskin kenardan; parlaklık istenince yeşili/fildişini ARTIRMA.
  `tema_akademi.py` eaCam'i atlar (değişkenle uyar) ve parantezi bozuk kural üretirse durur; bozuk tek kural Sade'nin sonraki bütün kurallarını düşürür.
- **Logo:** `python3 araclar/logo_cam.py` `logo.jpg`den menüdeki `logo_cam.webp`yi üretir. Logonun kendi renkleri ORİJİNAL kalır (kullanıcı isteği); yalnız dış siyah kutu yok, çerçeve temanın renginde cam (`.lgc`, `--g1..--g3`). Giriş/hesap oluşturma ekranlarına DOKUNMA: cam logo denendi, kullanıcı "eski hâlinde kalsın, onlara karışma" dedi (yalnız "Hesap türü"/"Sınıf" seçim kutuları isteğiyle siyah yapıldı). `logo_s.jpg` silindi.

## İngilizce Dil Akademisi
- Menüde "İngilizce Dersleri" (`page-ingilizce`, `#eaIngilizceKur`). `HERKES=1`: herkese açık (kullanıcı isteği, 2026-12-26); 0 yapılırsa yalnız öğretmen ve yönetici görür. Giriş ekranındaki "Yakında" yazısına dokunma.
- İçerik `araclar/ingilizce/`: `a0…c2.txt` (dersler: `@g @s @w @v`), `kitap.json` (350 metin, kullanıcının verdiği kitaptan: d diyalog, h hikâye, m masal, b bilgi, l dinleme; `q`: dy, sec, bos, es, sira, yaz; doğru yanıt hep ilk), kapaklar `ingilizce/oku/<id>-1.webp`, `havuz.txt` (ek alıştırma cümleleri `İngilizce|Türkçe`), `sozluk.txt` (`kelime|düzey|anlam`), `yerles.txt`. Her değişiklikten sonra `python3 araclar/ingilizce_kur.py` → `ingilizce/*.json` ve index.html'deki `INV`.
- Ses: `python3 araclar/ingilizce_ses.py <Kokoro klasörü> <parça> <toplam> [türler]` → `ingilizce/oku/<id>.mp3` + `araclar/ingilizce/zaman/<id>.json`; biten dosyayı atlar, metni değişeni yeniler ("SES ESKI" uyarısı = yeniden üret). `k<seviye>` dosyaları ders cümleleri ve kelimeleridir. Sesi olmayan metni cihaz sesi okur.
- PDF: `node araclar/ingilizce_pdf.js 0 2 & node araclar/ingilizce_pdf.js 1 2` → `ingilizce/pdf/` (konu başına çalışma kâğıdı, seviye testi, okuma-dinleme kitapçığı, kelime listesi); değişmeyen yeniden yazılmaz. Sonra yine `ingilizce_kur.py`.
- Grammar bölümü (menüde "Grammar", `#ingilizce` sayfasının `gram` görünümü): ekran `js/ingilizce-gramer.js` (`ingilizce.js` içindeki `gramer()` gerektiğinde yükler, `enGramer(X)`); 180 konu `araclar/ingilizce/grammar.txt` + seviye dosyalarındaki `@g`, ek sorular `sorular.txt` (`@SEVİYE Konu` + `q:`), listeler `basvuru.txt` → `ingilizce/basvuru.json`. Görünümler: `gram` merkez, `gkat` başlık, `gtab` fiil çekimi, `girr` düzensiz fiiller, `gbas` listeler, `gtur` sınırsız alıştırma (`AL` üreticileri), `gsin` süreli sınav, `gyan` yanlışlar (`P.yl`). Üreticilerde yanlış şık hiçbir okumada doğru olmamalı. Seviye JSON'unda `t` yalnız Verse soruları; test havuzu `tumT(J)`.
- Ekran `js/ingilizce.js` + `.css`: `G.*` sayfalar, `D.*` ders türleri, `calar()` oynatıcı, `tur()` soru motoru, `havuz()` rastgele alıştırma, `alst()` metnin alıştırmaları, `cark()` çark, `hizli()` 60 saniye. ElevenLabs anahtarı uygulamanın ortak anahtarıdır (`enesler_el_key`).
- **Kaynaklar sayfası kullanıcı isteğiyle kaldırıldı** (2026-12-26). Bu yüzden atıf isteyen içerik (Tatoeba, African Storybook vb.) EKLEME; `havuz.txt` cümleleri özgündür. Düzey etiketlerinin kaynağı `araclar/ingilizce/LISANS.md`. British Council metin ve soruları alınmaz.
- Test merkezi (`G.test`, `G.sin`, `testQ`, `sinav`): seviye başına okuma, dinleme, kelime, grammar, yazma ve 26 soruluk tam deneme; yanıtlar sonda açılır, süre `SR`+`OS` (seviye yükseldikçe artar), sonuç `P.d[seviye+'t']` (deneme) ve `P.d[seviye+'x'+tür]`. Karşılıklı konuşma `G.roller`/`G.rol` (`P.d['r'+id]`), yazı denetimi `denet()`, günlük hedef `P.g` (20 soru), son ders `P.son`. Yeni sayfaya `data-gi='{"s":...}'` ile gidilir (geri tuşu çalışır). Kelime setleri sırası: konulu setler `kelime.txt` (`@A1 Başlık` + `kelime|anlam|cümle|çeviri`, özgün), sonra `oyun/ingilizce.json`, sonra kitabın sözlükçesi (4. alanı yok).
- Ders sesleri 110 sözlük parçalara bölünür: `k<seviye>-N` (konuşma, kelime, yazma), `g<seviye>-N` ve `gx-N` (grammar); sayıları index.json `kp`, yükleyen `sesHazir`. Bir kelime/cümle değişince yalnız o parçalar yeniden üretilir ("SES ESKI"). **Hızlı ses üretimi:** `ses-uretim` dalındaki `.github/workflows/ses.yml` işi 20 GitHub makinesine böler (repo herkese açık, ücretsiz); `ses-tur.txt` tür harfleri (dhmbl / kg), sonuç `ses-cikti*` dalında `cik/` klasöründe. main'e bu iş akışı konmaz.
- **Hiz kurallari (acilis):** 1) CSS'te `:has()` KULLANMA (her degisiklikte tum sayfa taraniyor, acilisi 2 katina cikariyordu); yerine nitelik kullan: `body[data-sf=<acik sayfa>]`, `html[data-fx]` (acilis ekrani), `html[data-ei]` (tanitim), `body[data-em]` (.eo-m penceresi), `.topbar[data-ac]` (acik menu) - `eaDurum` betigi gunceller; ak.html'de `[data-tr]` (ceviri), `body[data-sh]` (kelime penceresi). 2) `<style>` bloklari acilis ekraninin hemen arkasinda topludur; yenisini govdeye ekleyince `python3 araclar/stil_topla.py`. 3) Sayfa okunurken olcum yapma (offsetWidth/getComputedStyle), `load` sonrasina birak. 4) Acilis ekranina surekli hareket (canvas, golge/zemin animasyonu) koyma.
- ak.html cercevesi istenen sayfayla dogrudan acilir (`__EU__.v/a/tm/th`); eski Genel Bakis, Portfolyo, Ilerleme ve ic Kur'an sayfalari silindi (Kur'an: index.html `mushaf`).
- **Zemin isigi:** `background ... fixed` KULLANMA; her kaydirmada butun ekrani yeniden boyatiyor (dunku cam temalar uygulamayi bu yuzden 2-3 kat yormustu). Tema isigi `html[data-tema]::before` icinde, `position:fixed;will-change:transform` ayri katmandadir (ak.html'de `html[data-tm]::before`, ceviride gizli).
- **Yayin sikligi:** her surum.sh telefonlara sayfayi yeniden indirtir. Yalniz ses kaydi eklenince surum.sh calistirma; `ingilizce_kur.py` + surum toplu halde sonda bir kez. sw.js surum kontrolu acilistan 5 sn sonra yapar.
- **Dinleme odevi:** ref "Mulk Suresi, 3 kez"; `eaDin` (Kur'an Okuma betigi) dinlemeyi `ea_din_<kullanici>` icinde sayar, `ea-dinleme` olayi odevi (`homework_done`) tamamlar. Ref cozulemezse (birden cok sure, tek ayet) odev elle tamamlanir. Eski yerel odev cizimi (page-sosyal `render`) hesapla girildiyse calismaz.

## Yavaş bağlantı kuralları (2026-12-26)
- **Güncelleme açılışı bekletmez:** `eaAutoUpd` açık sayfayı yenilemez; `sw.js`ye `{eaYeni:sürüm}` gönderir, yeni sayfa arkada iner. Geçiş bir sonraki açılışta ya da uygulama 30 dk arkada kalıp dönünce (`gec`). Eski `?eav=` adresi saklanan sayfayı açar. Açılışta `location.replace` ya da ağdan sayfa bekleme GERİ KOYMA (yavaş hatta 12+ sn bekletiyordu).
- **Sure metni uygulamada:** `kuran/m/NNN.json` = `[[arapça,okunuş,cüz,sayfa],…]` (quran-uthmani harfi harfine; besmele istemcide `strip` ile ayrılır). Yalnız meal alquran.cloud'dan gelir; `load(n,once)` metni hemen çizer, `mealDoldur` meali sonradan ekler. 30 ayetten uzun surede ilk 12 ayet hemen, kalanı ardından çizilir. Dua ve Sureler (`stext(it,once)`) de aynı.
- Açılışta dış istek yok: GitHub sürüm bilgisi 15 sn, kılavuz sayısı 12 sn, sürüm denetimi 20 sn sonra.

## Hesap cihazda hatırlanır (2026-12-26)
- **Neden:** Sohbet, Arkadaşlar ve paneller eskiden yalnız sunucu yanıt verince ekleniyordu; zayıf internette menüden kayboluyor, `super_init` hatası yöneticinin çerçevelerini kilitliyordu.
- `localStorage.ea_kimlik` = `{k:kullanıcı, me:{…profil}, adm, sup}`. Açılışta `EA_ME` buradan kurulur, modüller sunucuyu beklemez; `onay()` gelen gerçek profille tazeler (rol ya da kimlik değiştiyse bir kez yeniler). Yetki yalnız görünüm içindir, gerçek denetim sunucudadır.
- `EA_YETKI('adm'|'sup'[,değer])`: yalnız sunucunun KESİN yanıtıyla değişir, ağ hatasında ASLA `false` yazma. Her yönetici için `__ALLFR`/`ea_allfr` açılır (çerçeveler kilitlenmez). `EA_YONQ()`: tek, ortak `am_i_admin` sözü.
- `agIste()` (supabase istemcisinin `fetch`i): `OKU` listesindeki OKUMA istekleri kopunca kendiliğinden yinelenir. Yazan istekleri bu listeye EKLEME, iki kez gönderilir.
- İlerleme önce `updated_at` ile denetlenir (`pull`), denetim bitmeden sunucuya yazılmaz (`esitle`). Başka cihazdan yeni veri geldiyse sayfa yenilenir ve aynı sayfaya dönülür (`sessionStorage.ea_don`).
- Boş liste yazısı ("Henüz mesaj yok" vb.) yalnız veri gerçekten geldiyse gösterilir; gelmediyse `EA_BKL('mesajlar')`.
- Çıkış internet yokken de çalışır; `ea_kimlik` ve oturum anahtarı silinir.

## Çeviri yalnız Google (2026-12-26)
- Kullanıcı isteği: çeviri doğrudan Google'dan. MyMemory, kelime kelime sözlük (`offline`) ve Gemini ile değiştirme (`gemTr`) KALDIRILDI, geri koyma. Gemini anahtarı yalnız harekeleme/fotoğraf/konuşma içindir.
- Google aynı istek türünü sık gelince 302 ile geri çevirir. `goo()` (ak.html) ve `trGo` (sohbet, index.html) aynı adresin beş türünü sırayla dener; yanıtlar bellekte saklanır. Hiçbiri olmazsa `trYine` aralıklarla ve `online` olunca yeniden dener.

## Genel denetim (2026-12-26)
- **Supabase isteği `.then`/`await` olmadan HİÇ gönderilmez** (istemci tembeldir). Puanlar, ödevin "tamamlandı" bilgisi, düello sonucu/ret/iptal ve geri bildirim işaretleri bu yüzden sunucuya hiç gitmiyordu. Her değişiklikten sonra `python3 araclar/istek_denetle.py` (boş çıktı = temiz).
- Puan (`set_points` sunucudaki değerin ÜSTÜNE yazar): yalnız `window.EA_ESIT` olduktan sonra, yani başka cihazdaki ilerleme alındıktan sonra gönderilir; yoksa yeni cihaz puanı sıfırlar.
- Sohbet: "sınıfın yok" kararı ancak gruplar yüklendikten sonra verilir; `EA_GRPS` tanımsız = henüz bilinmiyor (`EA_BKL`). Yalnız kodla katılan öğrencide `profiles.teacher_id` boş olabilir.
- Öğrenci menüsünde **Ödevlerim** (`#page-sosyal`, `#socBadge`) vardır; eski iç sekmeler yok. Öğretmen ödevi panelden verir.
- Renk: `--card`, `--text`, `--accent` TANIMSIZDIR, kullanma (`--panel`, `--ink`, `--ea-a1/--ea-a2`). Koyu temada `--ea-a1/2` boştur, yedek ver: `var(--ea-a1,#c81414)`. `--c21` ve sabit `#fff` açık temalarda okunmaz olur. `:focus-visible` kuralına `border-radius` yazma.
- CSS değişkenine konan `url()` tam adres olmalı (değişkenin kullanıldığı dosyaya göre çözülür). Kopyalama tek yerden: `EA_KOPYA(metin)`.
- **Ücretsiz yapay zekâ (pollinations):** ağ başına günde 100 yanıt, 00:00 UTC'de yenilenir (402); 503 = yoğun. `chain()` istekleri SIRAYLA dener, aynı anda birden çok istek atma (hakkı boşa yakıyordu). Sınırı aşmaya çalışma. Tabu yeni kartı ancak seviyenin %70'i bitince ister; harekeleme `vAI()` 402'den sonra 30 dk sormaz.
- Fihrist bağlantılarının dokunma alanı parmakla kullanımda `::after` ile büyütülür.

## "Adaçayı" teması (anahtar `adacayi`, 2026-12-26, kullanıcının görseline göre)
- `data-tema=beyaz` + `tema-acik` + `tema-adc`: Açık Tema'nın kurallarını kullanır, renkleri ayrı dosya `js/tema-adacayi.css` ezer (yalnız bu tema seçilince iner; diğer temalara yük değil). Dosya ÜRETİLİR: `araclar/tema_adacayi.css` ya da Açık Tema kuralları değişince `python3 araclar/tema_adacayi.py` (özeti index.html'e kendisi yazar). `@@` = tema ön eki, `##` = 12 `:not(#_x)` ile güçlü `body`. Sıralama denetimi: `--ayni <dosya>` ile renkleri değişmeyen sürüm yazılır, Açık Tema ile birebir aynı görünmelidir.
- Palet: adaçayı #969588 (zemin), kart #a8a79b, sıcak bej #E5C4A9 / #f0dccb, bordo #530506. Kural: görseldeki gibi DÜZ, MAT, KÖŞELİ (3px); gölge, parlama, cam, hap düğme yok. Cam/bej kart sürümü denendi, kullanıcı "hiç attığım gibi durmuyor" dedi.
- Bordo bant yalnız başlık bölümünde (`body::before`, yükseklik `--hh`, eğim `--a`, kenarlar `--d1/--d2`); içeriğin arkasına uzatma. Genel Bakış'ta dev başlık + ad + tarih (`.page-head[data-gun]`), ince çizgili "ENESLER" `::after`. Yeni sayfada başlık `.page-head` içinde olmalı.
- Yazı tipleri: `fonts/baslik.woff2` (EA Baslik) ve `fonts/baslik-dev.woff2` (EA Dev), Big Shoulders'tan daraltıldı (SIL OFL, `fonts/baslik-LICENSE.txt`; silme).
- Okuma Kütüphanesi çerçevesi `__akth['--bf']` varsa `data-ad` alır (ak.html `#adAk`).

## Sade görünüm kuralı (2026-12-26, "yapay zekâ gibi durmasın")
- Bütün temalarda YAPMA: başlık üstü küçük etiket (eyebrow), slogan, "Yeni" rozeti, süs noktası, hap biçimli etiketler, simge karoları, degrade yazı, mavi-mor degrade, parıltı simgesi, satır içi uzun açıklama. Başlıklar normal yazım (menü ana başlıkları renkli ve belirgin kalır). Yeni ekran da böyle yazılır.
- Bilge: tek Gemini kutusu `#eaKeyCard` (ayarlarda), tek sesli sohbet düğmesi `#bvOpen`; sesli kip durumu `window.__vm`. `bilgeSay()` aç/kapa çalışır. `#chHist` telefonda `flex:none` kalmalı, yoksa eski sohbetler görünmez. Ayarlar açıkken `html.ea-bgs` ≡ ve × düğmelerini gizler.
- Aç/kapa anahtarları (`.ea-pk-sw`, `.ph-sw`, `.gx-sw`) her temada YUVARLAK kalır, rengi temadan gelir (kullanıcı köşeli ve parlak kırmızı hâlini beğenmedi). Yönetici kalemi `#eaEdBtn`, düzenleme şeridi ve Çalışma Masası işaretleri (`--ct-q/a/b/f`) de temaya bağlı.
- Adaçayı'nda VERSE karakterlerinin karesinde (`.av>.az`) ve sohbetteki Bilge resminde (`.v3-bav`) aynı ince çerçeve vardır (içten dışa bej, bordo, soluk adaçayı #cdcebd; kullanıcı seçti). Sabittir: seçenek olarak sunulmaz, kapatılamaz; öbür temalarda ve resimli sahnelerde yoktur.
- VERSE durum sınıfları (seçili, açık…) başka öğenin sınıf adıyla aynı OLMAMALI: seçili eşleştirme satırı `ak` adını karakter resmiyle paylaşınca bütün ekranı kaplamış, soru hiçbir temada oynanamamıştı (şimdi `gsec`). Soru ekranı değişince `cs/dy/es/si/ac` türlerinin hepsini telefonda cevaplayarak dene.
- VERSE Arapça: `verse/d/arapca.json`de seviye başına yalnız 3–6 farklı türde satır var, görülünce oyun tamamen çoktan seçmeli kalıyordu; `arP` (js/verse.js) seçilen diyalogların kelimelerinden her seferinde yeni `dy`/`es` kurar (15 soruda 2–3).
- Canlı oyunu denerken: `text=doğru` şıktaki "Doğru"yu da bulur, sonuç ekranını `.st .up` / `.ozt` ile bekle; hedefli güçlerde (`#hu`) onay düğmesine basılmazsa pencere açık kalır.

## Admin temaları ve kare çerçeveler (2026-12-27, YALNIZ Admin yani süper yönetici görür; diğer yöneticiler GÖRMEZ)
- Sınama: sahte hesapta `EA_ME.id` yoksa `super_init` hiç sorulmaz, Admin açılmaz.
- `html.yon` sınıfı = Admin (`ea_sup` anahtarı; yalnız sunucunun `super_init` yanıtı `EA_YETKI('sup',…)` ile yazar, sonra `ENT.yon()`). Admin değilse bu temalar menüde gizli, `ENT.apply` onları Adaçayı'na çevirir.
- 7 tema (lacivert, koyuyesil, haki, gulkurusu, kahverengi, kiremit, antrasit; Bordo kullanıcı isteğiyle kalktı, Mürdüm → Gül Kurusu, Zeytin → Haki) Adaçayı'nın birebir aynısı, yalnız renk farklı. `js/tema-<id>.css`, `js/verse-pal.css`, `verse/logo-<id>.svg` ve index.html'deki `PAL` ÜRETİLİR: `tema_adacayi.css` ya da verse.html Adaçayı kuralları değişince `python3 araclar/tema_adacayi.py`, sonra `python3 araclar/yeni_temalar.py`, sonra `python3 araclar/verse_surum.py`. Çalışma anındaki renk çevirici `palC` ile betikteki `cev` aynı olmalı.
- Bilge sesli ekranı (`#bvO`): resim mavi çizilmiş; `boya()` açılışta bir kez canvas ile temanın tonlarına çevirir. Tonlar `--vt` (koyu,orta,vurgu,açık), `--vl` (ışık/düğme), `--vc` (koyu dolgu); yeni temada bunları ver. `.vt` sınıfı = boyandı, yoksa eski süzgeçli resim kalır.
- Kütüphanede (`ak.html` `#adAk`) renkler `var(--x<hex>,#<hex>)`; yeni sabit renk eklenirse index.html'deki `--x` listesine de ekle.
- Kare çerçeveler `cerceve/kare/*.webp` (kullanıcının attığı resimden, şekli DEĞİŞTİRİLMEDEN), stili `araclar/cerceve.py` üretir. Öğrenciler eski yuvarlak çerçeveleri görür. `tac` kullanıcının ayrıca attığı resimdir (`araclar/tema_bekleyen/tac_kaynak.jpg`, `tac_kes.py` zeminini ayırır): kareden uzundur, tacın fazlası yukarı taşar, payı `cerceve.py` resmin boyundan hesaplar.
- Kullanıcı "Tema" deyince: Adaçayı dışındaki ESKİ temaları kaldır, bu temaları, çerçeveleri ve yeni logoyu HERKESE aç (`yon` kısıtlarını kaldır, eski `cerceve/*.webp` yerine kareler), kılavuzu güncelle. Yazmadan başlama. Kaynaklar `araclar/tema_bekleyen/`.

## Üstteki github.io adresi (2026-12-27)
- APK'da adres çubuğu yalnız imza `Muhammed-44.github.io` deposundaki `.well-known/assetlinks.json` ile tutmazsa çıkar. v1.0.4 ve sonrası tutuyor (Google denetleyicisi `linked: true`); v1.0.2 ve v1.0.3 geçici anahtarla imzalıydı, onlarda adres hep görünür ve üstüne yeni sürüm kurulamaz: eskisi kaldırılıp yenisi kurulur. O deponun README'si dosyanın değiştirilmemesini ister; dokunma.
- Tarayıcıda adres kaldırılamaz; `uygulama.webmanifest` (display standalone) sayesinde iPhone'da "Ana Ekrana Ekle", bilgisayar ve tahtada Chrome "Yükle" ile adressiz açılır. iPhone'da ana ekrandan açılınca (`navigator.standalone`) Google düğmesi gösterilmez, açılır penceresi geri dönemeyebilir.

## Yeni açılış, giriş ve hesap ekranı (2026-12-27, YALNIZ Admin'in cihazında)
- Kullanıcı isteği: "Açılış, tema sadece ve sadece Admin hesabında yayınlansın, profil herkeste olabilir". Başkaları eski açılışı ve giriş ekranını birebir görür, yeni dosyaları indirmez.
- Kapı: index.html head'deki `<script id="eaYac">`: `ea_sup` dolu ve (oturum yok ya da aynı hesap) ise `html.yac` + `data-ac=<tema>`; başka hesap girmişse `ea_sup` silinir. Çıkış yapınca `ea_sup` kalır, giriş ekranı o cihazda yeni görünür. İlk girişten sonraki açılışta başlar (sunucu "Admin" demeden bilinmez).
- `#fxSplash` hemen ardından `document.write` ile `js/acilis.css` + `js/acilis.js`. Başlık iki kat (`.y-kat`, üstteki `.y-ters` bandın biçiminde kesik), böylece yazı bandın üstünde açık renge döner. Tema seçilince `EA_ACR(tema)`: `data-ac` + `theme-color`.
- Kaynak `araclar/giris.css` (`@@`=html.yac, `%%`=giriş kartı) ve renk tablosu `araclar/giris.py`; değiştirince `python3 araclar/giris.py` (karşıtlığı da denetler, zemin tablosunu `/*AC*/` ve damgaları yazar). `js/acilis.css` elle değişmez. Hesap formunda aydınlatma metni kutusu işaretlenmeden ilerlenmez.
- "Tema" denince herkese açılırken: `eaYac` kapısı kaldırılır, eski `#fxSplash`/`.login-art` stilleri silinir, kılavuza yazılır.

## Admin ve yönetici hesapları: sınırsız puan ve takip (2027-01-02)
- `EA_SNZ()` = bu cihazdaki hesabın puanı sınırsız mı (Admin, yapımcı, yönetici); kendi puanı her yerde ∞, sunucuya yine gerçek puan yazılır. `EA_SUB()` = bu cihazdaki hesap Admin mi. `EA_RZT(u)` = hesabın rozeti (Admin, Yapımcı, Yönetici ya da boş); rozeti olan herkesin ekranında ∞ görünür ve liderlikte üsttedir. Yönetici bilgisi (`EA_YNT`) takip listesinden gelir, çünkü yöneticileri herkes takip eder; ayrı istek yoktur.
- `supabase/v51.sql` + `v52.sql` (2027-01-02'de canlı sunucuya kuruldu, kullanıcı onayıyla bağlı Supabase üzerinden): herkes Admin'i ve yöneticileri kendiliğinden takip eder. Yeni üye `ea_follow_admin` tetiğiyle, yeni atanan yönetici `super_set_admin` içindeki `ea_follow_all` ile eklenir. Üye bu takibi bırakamaz; Admin kendi listesinden bırakabilir, Admin ve yönetici takipçisini çıkarabilir. Yöneticiliği alınan kişi takipte kalır ama bırakılabilir.
- Ekranda bu hesapların satırında "Takibi bırak" yok (Admin'de var); Düello ve Dürt yalnız karşılıklı takipte görünür. Takipçi listesi ilk 60 kişiyi gösterir. v15, v42 ya da v45 yeniden çalıştırılırsa v51 ve v52 de çalıştırılmalı.
- Bugün üç yönetici hesabı da yapımcıdır (`admin_roles` boş).

## Profil çerçeveleri (2026-12-27)
- **Çerçeve hiç kıpırdamaz, profil resmi içeride 3D döner** (kullanıcı isteği). Öge = sabit koyu oyuk; `::before` = fotoğraf (`background-image:inherit`) ya da harf (`data-h`), `::after` = çerçeve resmi. Stil `<style id="eaCerceve">` tek yerden ÜRETİLİR: `python3 araclar/cerceve.py` (yuvarlaklar `Y`, Admin'in kareleri `K`; resim yüzü kapatmasın diye her çerçevenin fotoğraf yeri/boyu ayrı). Resim dosyası değişince de bunu çalıştır, `?v=` damgasını o yazar.
- **Yuvarlakların resmi (2027-01-02):** büyük kopyalar `araclar/cerceve_ana/`, yapım aracı `araclar/cerceve_daire.py`. Dokuz çerçevede ESKİ ÇİZİM aynen durur, yalnız iç kenara kesintisiz ince halka eklendi (`eski()`); Öğrenci, Alev Halkası ve Kaptan Dümeni'nin eski resmi kırık olduğu için eksiksiz kare çizimden bükülür (`SIS`: süsler dışarı açılır). Kullanıcı istekleri: eski çizim bozulmasın, İÇİ tam yuvarlak olsun, kanat gibi süsler dışarı taşabilir, estetik dursun, gölge ve hafif ışık olsun. Hepsini daireye bükmeyi ve sade yeni çizimi istemedi, tekrar deneme. Boyut ya da keskinlik için `python3 araclar/cerceve_kucult.py`, çıkan ölçüleri `cerceve.py` `Y` tablosuna yaz, sonra `cerceve.py`.
- Seçim kartlarında boşluk her çerçevede aynı (adlar aynı hizada). Dar telefonda üst çubukta çerçeve yanlara 5 px taşar (`--e`), başlık sığsın diye; büyütme.
- Hareket betiği ("PROFİL RESMİ: çerçeve sabit durur"): fare/telefon eğimi `--bx/--by` yazar, 2,5 sn sonra ortaya döner; kendiliğinden salınım (`frsal`) 4 tur sonra durur. "Hareketi azalt" ayarında hareket yok. Fotoğraf seçicide bir kez `#eaRsm` stilinde durur (her karta ayrı yazma, yavaşlatıyor).
- Çerçeve kimlikleri görünen adla aynıdır: stu, tea, ilim, sakura, simya, kasif, gok, yildiz, kaptan, defne, alev, ejder, tac. Eski kimlikler (`ates`, `buz`, `bronz`…) yalnız `EA_FRE` çevirisinde durur: telefonda/sunucuda eski adla kayıtlı seçimler kaybolmasın diye; silme. Sunucu kuralı `^[a-z]{1,12}$`.
- Puan: `EA_PUAN()`; profil menüsündeki `#pmPts` ve Profil sayfası bunu okur. Üst çubuktaki gizli puan düğmesi, hiç eklenmeyen puan kartı, simge stili seçici, konfeti, eski onay penceresi ve `innerHTML` kancaları silindi.
- "Hakkında ve gizlilik" yazıları gerçeğe göre düzeltildi (veriler sunucuda saklanır). Hesap açarken KVKK onayı SORULMUYOR: eski pencere eski giriş ekranına bağlıydı; yeni giriş tasarımında onay satırı önerildi.
- Çeviri sayfasında çeviri kutusu (`#to`) yazma kutusuyla aynı davranır: uzun kelime satıra bölünür, satır başları korunur, yalnız aşağı kayar (`trProCss`).
- **Yeni logo (2026-12-27): sitede, YALNIZ Admin görür** (kullanıcı: "sadece ve sadece Admin'in hesabında"). Diğer yönetici, öğretmen ve öğrenci eski logoyu görür, yeni dosyaları indirmez. Eski logonun şekli düz ve mat; renkleri temadan (varsayılan Adaçayı). Dosyalar `logo/<tema>.svg` (büyük) ve `logo/<tema>-k.svg` (düşük çözünürlüklü ekranda menü, sekme simgesi). Yerleri: menü (`tema_adacayi.css`, `@@.yon … .lgc`), açılış ve giriş ekranı (`giris.py` → `js/acilis.css`, `html.yac[data-ac=…] .y-lg`), tarayıcı sekmesi (`js/acilis.js`; Safari'de eski simge). Eski temalarda (Koyu, Açık, Sade, Yeşil…) Admin de eski logoyu görür. Şekli `araclar/logo_ciz.py` çizer, öbür temaların rengini `yeni_temalar.py` verir; sıra: logo_ciz, tema_adacayi, yeni_temalar, giris. Bildirim simgesi (`icon-192.png`) değişmedi.
- **Ana ekran simgesi (yeni logo, hep Adaçayı renginde, YALNIZ Admin):** Admin'in cihazında tarayıcıdan "Ana ekrana ekle"/"Yükle" yeni simgeyi verir (`js/acilis.js` → `logo/uygulama.webmanifest`, `logo/simge-*.png`; üretim: `python3 araclar/logo_ciz.py simge`, `node araclar/simge.js`, `python3 araclar/giris.py`). APK'nın simgesi dosyanın içindedir, hesaba göre değişmez: `android/` ana dalda değişirse herkese açık yeni sürüm çıkar ve HERKES yeni simgeyi alır, "Tema" denmeden yapma. Admin'in ayrı APK'sı: `admin-apk` dalı (`.github/workflows/admin-apk.yml` yalnız orada; `mipmap-anydpi-v26` uyarlanır simge, `versionCode 7`, aynı kalıcı anahtar) → `admin-yeni-logo` ÖN sürümü, `EneslerAkademi-yeni.apk`. Oraya her gönderim yeniden derler; herkesin "latest" sürümü (v1.0.6) değişmez. Admin'in "APK indir" düğmeleri `js/acilis.js` içinde bu dosyaya çevrilir, paylaşım bağlantısı herkesin sürümü olarak kalır. Ana daldaki `android/` değişirse `admin-apk` dalını da güncelle; "Tema" denince o daldaki simgeler ana dala alınır, ön sürüm ve yönlendirme kaldırılır.

## Elif Ba şedde/cezm sesleri v10 ve yazısı (27 Aralık 2026)
- Eski birleştirme "çift ses" veriyordu: ünlü, kısa harf, yeni ünlü ayrı ayrı duyuluyordu. Yenisi `araclar/elifba_ses/` ile kuruldu: ilk yarı hocanın gerçek "ünlü+harf" kaydı (N ders 10-11), ikinci yarı gerçek şeddeli kelime ya da ders 4 hecesi; ikisi harfin ORTASINDA, ses perdesi eşitlenerek birleşir. Ölçü gerçek ebbe/ette/ecce kartlarıdır (harf 0,34-0,38 sn; م ve ن ğunneli 0,43 sn).
- Çalıştırma: klasörün içinde `NOORANI=<arşiv>/sounds/ python kart.py` (praat-parselmouth, scipy, soundfile gerekir), denetim `denet.py`. ب ت ج şedde kartları ve b..ayn cezm kartları gerçek kayıttır, dokunma. TTS ve başka sitelerin kaydı yasak.
- Ses değişince `eaEbx` içindeki `?v=10` artırılır; `SYN` listesi "Benzetilmiş ses" yazısını belirler (`isSyn`).
- `fonts/naskh-ar.woff2`: `araclar/yazi_sedde.py` şedde+esre bitişiklerini kaldırdı, esre harfin altında çıkar. Yazı tipi adresleri `?v=` damgalı (index, ak, verse, sw): dosya değişirse damgayı hepsinde yenile.
- Telefonda üç heceli Elif Ba kutuları iki sütun.
- Adaçayı bandı (`--d1`, `--d2`) üst çubuktaki QR/tema düğmelerinin altına girmeyecek biçimde hesaplanır; değiştirirsen 360/412/600/768/1366 genişliklerine bak.
- "Mobil Uygulama" sayfası Admin'e 1.0.9 (`admin-yeni-logo`) dosyasını verir; herkesinki 1.0.8 (ikisinde de bildirim izni satırı ve beyaz sayfa yerine logolu açılış, `drawable-*/acilis.webp`, aynı imza). Yeni sürümde Admin numarası herkesinkinden büyük olsun; `index.html`'deki 'Sürüm 1.0.9' yazısını da değiştir. "Tema" denince bu da kalkar.

## Tanıtım kartları ve Bilge'nin tanıtımı (27 Aralık 2026)
- **Tanıtım kartları:** `js/tanitim.js` (ES5; yazı, kod ve stil birlikte). `index.html` içindeki `eaIntroJs` yalnız yükleyicidir; dosya kartlar ilk açılınca iner. `eaIntro()` ilk giriş (sonda "Başlayalım"), `eaIntro(1)` ayarlardan yeniden oynatma (sonda "Bitir"). 8 kart; öğretmende 7. kart farklı. Adaçayı ve Admin temalarının görünümü `araclar/tema_adacayi.css` sonundadır. Dosya değişirse `index.html` içindeki `js/tanitim.js?v=` damgasını (md5'in ilk 8 hanesi) yenile.
- **Bilge'nin tanıtımı:** `eaTour`. Her adımı `bilgeOku()` ile Bilge için seçili ses okur (doğal Emre seçiliyse hazır kayıt `tour/emre/`); okunacak yazı `o` alanıdır (yoksa başlık + yazı; "Grammar" gibi sözcükler okunduğu gibi yazılır, öğrencinin adı okunmaz). Hiçbir ses başlamazsa yedek kayıt çalar: `tour/fahrettin/<k>.mp3` (bkz. `tour/README.md`). Bitince başlatıldığı sayfaya döner.
- **Bilge'nin sesi (2 Ocak 2027):** tek ses ayarı `enesler_as_voice` (Leyla/Emre), sohbette ve tanıtımda ortaktır. Önce doğal ses okur (ilk ses Emre, bkz. “Doğal sesler”); eski ses seçildiyse ya da doğal ses gelmezse sıra: ElevenLabs (yalnız anahtar **ve** kullanıcının kendi yazdığı ses kimliği varsa; tanıtımda hiç kullanılmaz) → cihazın Türkçe sesi → internetteki Türkçe ses (`__ttsP`) → robotik cihaz sesi. ElevenLabs'ın hazır sesleri (Sarah, Adam) Amerikalıdır, Türkçeyi yabancı aksanla okur ve "Bilge"yi yanlış söyler: Türkçe metinde varsayılan yapma (Çeviri sayfasındaki `sayNet` de böyledir). Pardus tahtadaki eSpeak/speechd sesi son sıradadır (`robot()`).
- İkisi de Profil ve Ayarlar > Tercihler > Tanıtımlar kartından (`#trCard`) yeniden oynatılır. Uygulamaya bölüm eklenince ya da kalkınca kartları, turu, Bilge'nin hazır cevaplarını (`KB`) ve `SYS` içindeki "UYGULAMA" bölümünü birlikte güncelle.
- `.btn:hover{background:var(--c24)}` kuralı kaldırıldı: açık temalarda fareyle üstüne gelinen düğmenin yazısı kayboluyordu. Geri ekleme.
- Kılavuzda "kaldırıldı", "artık", "yoktur" gibi geçmişi anlatan cümle yazma; yalnız bugünkü hâli anlat. Tablo başlığı ilk satırıyla aynı sayfada kalır (`tr:first-child{break-after:avoid}`).

## Bildirim izni ve yeni sürüm satırı (27 Aralık 2026)
- **Android 13+ izin penceresini APK açar.** Manifestte şu satır yoksa `Notification.requestPermission()` hiç cevaplanmaz (düğme "çalışmıyor" görünür): `<activity android:name="com.google.androidbrowserhelper.trusted.NotificationPermissionRequestActivity" />`. 1.0.6 ve 1.0.7-admin'de YOK. 2027-01-01te yayınlandı: ana dalda `android/app/src/main/AndroidManifest.xml` (herkese 1.0.7, simge eski kalır), `admin-apk` dalında aynı satır ve `VERSION_CODE: 8`.
- `eaEnableNotif()` düğmeden çağrılır; 2,2 sn içinde pencere açılmazsa (blur ya da görünürlük değişimi yoksa) `eaNotifHelp(1)` (`js/izin.js`) telefon ayarlarındaki yolu gösterir. `eaEnableNotif(1)` kendiliğinden sorulan izindir, pencere açmaz. Uygulamada telefon ayarından verilen izin ancak uygulama kapatılıp açılınca görülür, bu yüzden orada "Yeniden dene" yoktur.
- **Yeni sürüm satırı (`#eaYs`):** yeni sürüm inince yalnız Admin'de "Yeni sürüm hazır · Yenile" çıkar; basınca aynı sayfada yeni sürüm açılır (`gec(1)`, `ea_don`). Diğer hesaplarda geçiş eskisi gibi sonraki açılışta olur.
- Yayındaki bir dosyanın adını değiştirirken eskisini bir yayın boyunca bırak: eski sürümü açık olan cihaz eski adı ister (tanıtım sesleri bu yüzden susmuştu).

## İzin ve internet isteyen özellikler (28 Aralık 2026)
- **İzinlerin tek yeri `js/izin.js` (`window.eaIzin`, ES5):** `bak` (nedeni ve yolu), `anlat` (pencere `#eaNH` ya da kısa mesaj), `nobet` (cevapsız istek: 3 sn ipucu, 12 sn sonra yardım), `dinle` (konuşma tanıma nöbeti). Bilge, sohbet, çeviri (`ak.html`, `parent.eaIzin`), İngilizce ve VERSE bunu kullanır; yeni izin yazısı başka yere yazma. Dosya değişince `index.html` içindeki `js/izin.js?v=` damgasını yenile.
- Android uygulamasında kamera ve mikrofonu CHROME sorar; uygulamanın kendi ayarlarında bu izinler görünmez, yol Chrome'dan anlatılır. Yalnız bildirim iznini uygulama dosyası (APK) sorar.
- QR tarayıcı ve VERSE: kamera açılmazsa "Yeniden dene" ve fotoğraftan okuma çıkar. Fotoğraf seçicide `capture` YAZMA: Chrome'un kamera izni yoksa hiçbir şey açılmıyor.
- Cevapsız kalan istek bırakılır: `agIste` (giriş 25, QR 20, işlevler 45, mail 120, öbürleri 90 sn; dosya yükleme ve oturum yenileme hariç), VERSE `agis` (cevap 8, yoklama 12, kaydetme 120, öbürleri 30 sn). Hata `cevap yok` → `emsg`. `busy(b,false)` düğme yazısını hep geri getirir.
- **Bozuk çizim (yatay siyah çizgiler):** bazı telefonların ekran kartı, canlı `filter` uygulanan SVG'yi bozuk çiziyor ve bütün şeridi bozuyordu. Oyunlar kartındaki logo bu yüzden hazır iki resimdir (`verse/logo.webp`, `verse/logo-acik.webp`; Adaçayı ailesi kendi dosyasını kullanır). Resme ya da SVG'ye `invert/hue-rotate/brightness` gibi canlı renk filtresi yazma, rengi hazır dosya üret. Açık temalarda üst çubuk tam doludur; yarı saydam yapma, başlık arkasından görünüyordu.
- **Bildirimi kapatma:** izin açıkken "Cihaz bildirimleri" kartında aç/kapat anahtarı (`#v3NtSw`) vardır. Kapalı bilgisi cihazda `ea_bild=0`; `subscribe`, `eaNotify` ve kendiliğinden izin sorma buna bakar, kapatınca `drop_push` ile sunucudaki kayıt da silinir. Yeni bildirim yolu eklenirse `bKp()` denetimini unutma.

## Site modu / Uygulama modu (29 Aralik 2026, YALNIZ Admin)
- Kullanici istegi. **Site modu (`s`)**: Adacayi + 7 duz tema, kare cerceveler, yeni acilis/giris, yeni logo. **Uygulama modu (`u`)**: Koyu, Acik, Sade, Yesil, Turkuaz, Gun Batimi, Mor + yuvarlak cerceveler, eski acilis ve logo. Tarayicida `s`, kurulu uygulamada `u` ile baslar; ikisi de her iki yerde secilebilir (tema penceresi ustu `#mdTh`, Profil > Gorunum `#mdCard`). Secince sayfa yenilenir ve ayni sayfaya donulur.
- Kod: head'deki `eaModu` (`EA_UYG` kurulu uygulama mi, `EA_MODU()` secili mod, `EA_MODT(mod,tema)`), `eaModJs`. Kayit: `ea_mod_s` / `ea_mod_u` (yere gore secim; site ve uygulama ayni localStorage'i paylasir), `ea_tema_s` / `ea_tema_u` (moda gore son tema).
- `html.yon` = Admin VE site modu; `html.mod-u` = Admin ve uygulama modu; `html.yac` yalniz site modunda. "Admin mi" sorusu icin sinifa degil `ENT.adm()`e bak. Yeni duz tema eklenirse `EA_MODE` listesine de yaz.
- Admin olmayanlarda mod yoktur, 8 temanin hepsi gorunur. "Tema" denince bu ayrim herkese acilabilir; o gun kullaniciya eski temalarin uygulama modunda kalip kalmayacagini sor (eski talimat "kaldir" idi).
- **Profil karti kurali:** `#page-profil`e kart ekleyen kod, referans aldigi ogenin `parentNode===pg` oldugunu denetlemeli. `#v3Fs` ust kutuya tasindigi icin yanina eklenen kart kutunun icine giriyor, sayfa bozuluyordu (yalniz sayfa dogrudan profille acilinca). `build()` boyle bir karti geri alir.
- **E-posta gonder (Yonetim Paneli, yalniz Admin):** kullanici satirindaki E-posta dugmesi formu `EA_ADMTAB('m')` ile acar; kart sekmede gizli oldugu icin yalniz kaydirmak ise yaramiyordu. Sonuc ve hata nedeni kartta kalir (`#spMr`, `snc`, `mhata`). Gonderim icin Supabase gizli anahtarlari `SMTP_USER` + `SMTP_PASS` gerekir (gonderen, Admin'in kendi adresi olamaz).
- **Pembe tema (`pembe`, 2026-12-30):** renkli tema ailesinden (Mor gibi koyu zemin, cam kart, `data-tema=pembe`), herkese acik; Admin'de Site ve Uygulama modunun IKISINDE de gorunur (kullanici tahtada Site modunda bulamamisti; `EA_MODT`), acilis renkleri giris.py'de. Ana ton 332, ikinci renk seftali krem `hsl(14 84% 87%)`; mor/camgobegi/altin karistirma. Yeni renkli tema eklerken: `TH`, `YZ`, `vivid`, `ENG`, `S`, `P` (gecis), `ORD`, `eaModCss` gizleme listesi, `eaCam` degiskenleri, js/tanitim.js, ak.html (`data-tm`), verse.html + js/verse.js `TMA`. Eski tarayici icin ayri is gerekmez (`js/eski.js`).
- Tahtada kart ustunde kesik koyu cizgi (2026-12-31, turkuaz): kayan/olceklenen kartin silinmeyen pikselleri; `eaKartSabit` 1100px ve ustunde kart hareketini kapatir (yalniz sayfa belirmesi). Buyuk ekranda kartlara transform EKLEME.
- Geri bildirim kutusu iki yerde (`kur(c)`): ana sayfanin en ustu `#fbCardD` (sabit HTML) ve Profil `#fbCard`. Tur dugmeleri kullanici istegiyle yok; sunucuya hep `idea` gider. Ilk geri bildirim 50 puan: `data.fb50` + `data.points`.
- **Eski tarayici yardimcisi (`js/eski.js`, 2027-01-01):** `color-mix` bilmeyen tarayicida (akilli tahta, eski iPhone/Android) index, ak ve verse sayfalarinin basindaki `eaEski` yukler; karisim renklerini cihazda hesaplayip stil bloklarina yazar, tema degisince yeniden kurar. Yeni tarayici bu dosyayi hic indirmez. Dosya degisince `python3 araclar/eski_surum.py`. Renkleri elle yedeklemeye gerek yok. JS'te `(?<=` / `(?<!` KULLANMA: iOS 16.3 ve oncesinde butun sayfanin kodu calismaz. `color-mix(in srgb,currentColor N%,transparent)` zemin ve çizgide eşdeğer griye çevrilir (`gri()`); `color:` satırında çevrilmez.
- **Ana sayfa acilisi (2027-01-01):** kartlar acilis ekrani kalkmadan son yerinde ve dolu olmali. `#fbCardD` betik okunurken `kur()` ile dolar, durtme karti dogrudan sayfanin sonuna eklenir. Ana sayfaya kart ekleyen kod araya sonradan kart sokmasin.
- `python3 araclar/stil_ezilen.py [yaz]`: ayni secicide sonradan ezilen stil satirlarini siler. Calistirdiktan sonra `eski_surum.py` ve `verse_surum.py`.
- **Yenilikler penceresi (`eaDuyuru`, `#eaDuy`) - HER YAYINDA GUNCELLE:** kullanici istegi: herkesin gorecegi her degisiklikte `index.html`'deki `var Y=[` listesinin EN USTUNE `['YYYY-AA-GG n','Baslik','Kisa aciklama']` ekle (n ayni gun icinde artar; en yeni ustte, sade Turkce). Admin'e ozel isler ve kucuk duzeltmeler yazilmaz; liste 8'i gecerse en eskileri sil. Giriste/acilista ana sayfada cikar, disina basinca kapanmaz, yalniz carpi (geri/Esc) kapatir. Okundu: `ea_duy_<id>` + hesapla tasinan `data.dy`.
- **Adacayi temasi KALDIRILDI (2027-01-01, kullanici istegi):** menude yok; secili olan hesap Sade'ye, Admin'in site modu Lacivert'e gecer (site modunun varsayilani Lacivert). Yukaridaki Adacayi notlari artik duz Admin temalarinin KALIBI icin gecerli: `araclar/tema_adacayi.css` -> `tema_adacayi.py` -> `araclar/taban/tema.css` -> `yeni_temalar.py`; logo kaliplari `araclar/taban/`. Ic adi `adacayi` (verse.html `data-tm`, `ENT.kok()`) bu ailenin etiketidir, silme. "Tema" denince Adacayi da kalkmis sayilir. Telefon simgesi ve Admin APK'si adacayi zeminli kalir, sorulmadan degistirme.

## Doğal sesler (Deepgram Flux, seçilebilir ek seçenek)
- İstek: “Bu sesleri Bilge'nin yapay zekâsına, çevirilere, diyaloglara vs. seçilebilir şekilde eski seçeneklere dokunmadan ekle.” Eski Leyla/Emre, cihaz, çevrim içi ve ElevenLabs seçenekleri aynen durur. “Serkan” sesi EKLENMEZ.
- **İlk ses doğal Emre** (“Şimdilik otomatik olarak varsayılan sesi Emre (doğal) yap”): `EA_SES_ILK='emre'` (`index.html`); `''` yazılırsa ilk ses yeniden cihazın Leyla'sı olur. Seçim yapmamış herkes bununla başlar: Bilge, tanıtım, Çeviri. `enesler_as_dogal` yoksa = seçim yok, `''` = eski sesi bilerek seçti, ad = o ses. Kendi ElevenLabs sesini (anahtar + kimlik) kullanan, seçim yapmadıkça onunla kalır. Çeviri'de elle seçim `S.vTk=1` ile anlaşılır (`vTr()`). Arapça diyalogların, Arapça ses kutusunun ve İngilizce metinlerin ilk sesi değişmedi.
- Tanıtımı doğal Emre hazır kayıttan okur: `tour/emre/<k>.mp3` (`araclar/tur_emre.py`, sürüm `TE`); kayıt inmezse canlı sesle, o da olmazsa cihazla sürer. Günlük hakkı harcamaz.
- Hizmetin şartı: sesin yapay zekâ sesi olduğu yazılır (Bilge ses ayarı, Tercihler kartı, kılavuz).
- Türkçe: Zeynep, Ecem, Gizem, Dilek, Emre, Mehmet (`EA_SESLER`). Öbür dillerde bir kadın bir erkek (`js/ses.js` `DV`), İngilizce metinlerde dört ses (`js/ingilizce.js` `DGE`). Yeni ses eklenince ad üç yere birden yazılır: istemci listesi, `supabase/functions/qr/index.ts` `SESLER`, kılavuz.
- **Arapça:** kullanıcı bu seslerin Arapçayı da okumasını istedi. Ölçüldü (Deepgram Arapça dinleyici, 11 diyalog satırı): gerçek insan okuyuşunda sözlerin %76-88'i doğru duyuluyor, Emre'de %45, Zeynep'te %31-37; yavaşlatmak ve satırı bölmek düzeltmedi (Emre %30-34), Latin harfli yazım daha kötü (%25-30). Kullanıcı yine de istedi (“o sesleri kullan ya da başka bir yerden ses çek”): Arapçayı okuyan seçenekler **herkese açık**, adında “(deneme)” yazar, hiçbir yerde ilk ses değildir. Diyalogda `S.voice='da:ad'|'da:oto'`, Çeviri'de `S.vAr='d:ad'`; yazı `bilgeSes.hrk()` ile hazırlanır (durakta son hareke düşer, sükûn ve uzatmadan önceki hareke kalkar: en iyi sonuç veren yazım). `d:` seçenekleri satırın **Türkçe anlamını** okur. Kur'an, dua ve Elif Ba'ya hiç bağlanmaz.
- **Cihazın doğal Arapça sesi** (`ak.html` `avD`, `avK`): Edge gibi “Natural” Arapça ses veren cihazda diyalogları onlar okur (önce Suudi: Hamed, Zariyah; her konuşana ayrı ses). Böyle ses yoksa eski sıra aynen kalır.
- **Gerçek çözüm:** Deepgram'ın tanıtım sayfası Arapça desteklediğini yazıyor, hesaba açık değil (`flux-layla-ar` → 403 “Project does not have access”). Kullanıcı support@deepgram.com'a yazıp açtırırsa ad üç yere eklenir ve diyaloglar gerçek Arapça sesle okunur. Google'ın Gemini ses hizmeti 18 yaş altına dönük uygulamada kullanılamaz (şartları); ElevenLabs ücretsiz hakkı 1840 satıra yetmez.
- **Doğal Arapça sesler (`ses/ar`, anahtar `EA_AR` index.html'de):** `1` = açık (2027-01-02'den beri herkese), `0` = kapalı, her yer eski seslerle okur. Diyalogların her satırı ve kelimesi açık lisanslı `oddadmix/tiny-voca-arabic-v2.1` (Apache-2.0, yapay ses, 4 kadın 4 erkek, yalnız `model.onnx`) ile BİR KEZ okutulur, mp3 olarak depoda durur; günlük hak ve ücret gerekmez. Ölçü (Deepgram Arapça dinleyici): 1840 satırın tamamında sözlerin %95,7'si birebir, harf hatası %1,7; farklı duyulanların çoğu yabancı ad, rakamla yazılan sayı ve i'rab sonu. 11 satırlık karşılaştırmada gerçek insan %76-88, Emre %45. Kelimeler `sm3` sesiyle (220 kelimede %67 birebir, `a000` %55).
  - Dosya adı metnin kendisinden çıkar: `eaArKay(metin)` (index.html) = `nrm`+`fnv` (`araclar/arapca_ses/hazir.py`). İki kural birebir aynı kalmalı. Metin ya da hareke değişirse o satırın kaydı yeniden yapılır, yoksa eski sese düşer.
  - Çalma: `ak.html` `S.voice=='na'` -> `sayNa()` (ilk ve varsayılan seçenek; otomatik/deneme sesindekiler bir kez buna geçer, `S.na`), oyunlar + çark + günün kelimesi `eaArSoz(metin,yedek)`. Kayıt inmezse eski ses okur. Satır süreleri `NAD` tablosunda (`sureler.py`), süre çubuğu bununla ilerler.
  - Yeniden üretim: `araclar/arapca_ses/` -> `hazir.py` (liste) -> `kaydet.py` (model) -> `kodla.py ses/ar` (mp3) -> `dinlet.py` (denetim) -> `sureler.py`. Okunuş kuralları `seslet.py` (yazılan harekeyi okur; durakta vakıf; kadına hitapta son kesre kalır), konuşan -> ses `sesler.json`.
  - Kur'an, ayet, hadis, dua ve Elif Ba'ya KULLANILMAZ. Çeviri ve Bilge'nin değişen metinlerinde de yok (hazır kayıttır).
- Seçim yerleri ve kayıtları: Bilge ayarları + Tercihler kartı (`localStorage enesler_as_dogal`, '' = eski sesler; okuma/yazma `eaSes()`, liste `eaSesOpt()`), diyalog ve Çeviri (`ak.html` `S.voice='d:ad'|'d:oto'`, `S.vTr='d:ad'`), İngilizce okuyucu (`P.a.v='n:ad'|'n:oto'`).
- Akış: `js/ses.js` ilk kez doğal ses konuşacağı anda yüklenir (`sesYukle()`); `bol()` metni 230 harflik parçalara böler, Chromium parça inerken çalar, iPhone parçayı bekler (ilk parçalar kısa). Türkçede sayı, saat, kısaltma yazıya çevrilir (`oku()`), öğrencinin adı çıkarılır. Parça gelmezse o parçadan sonrasını **eski ses** okur; her neden için 10 dakikada bir kısa bildirim çıkar.
- Sunucu: `Qr` işlevi `action:"ses"` (canlı, sürüm 12), anahtar yalnız Supabase gizli değeri `DEEPGRAM_API_KEY`. Günlük sınır `supabase/v53.sql` `ses_al` (canlı): kişi 5000, toplam 50 000 harf, yönetici ve Admin sınırsız. 200 dolarlık ücretsiz hak (1000 harf 0,045 dolar) bitince sunucu 503 döner, eski sesler okur.
- Arama ve kart ekranlarındaki hoparlör Deepgram seslerini kullanmaz; Arapça kelimeler `ses/ar` kayıtlarından çalar. Açılışta hiçbir istek yapılmaz.
