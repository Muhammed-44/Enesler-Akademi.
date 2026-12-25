/* Bildirim metinleri: sunucudan gelen sade metni canli hale getirir (sw.js ve index.html ortak kullanir).
   Taninmayan bildirim ve sohbet denetimi uyarilari oldugu gibi kalir. */
var EA_SERI = {
  // sabah/ogle: n = suanki seri, m = basinca olacak sayi
  g: [['\ud83d\udd25 {n} gündür alevin yanıyor!', 'Bugün de bas, alev sönmesin. +20 puan seni bekliyor \ud83d\udcaa'],
      ['\ud83d\ude80 {m}. güne hazır mısın?', 'Tek dokunuşla serini uzat, +20 puanı kap \u2b50'],
      ['\ud83d\udcaa {n} gündür bırakmadın!', 'Bugünü de ekle, serin {m} güne çıksın \ud83d\udd25'],
      ['\ud83d\udcda Bugünkü çalışman hazır!', 'Serine bas, bir kelime öğren, +20 puan kazan \u2728'],
      ['\ud83c\udf1f Küçük adım, büyük yol', '{n} günlük serin seninle gurur duyuyor. Devam! \ud83d\udd25'],
      ['\ud83c\udfaf Bugünkü hedefin belli', '{m} günlük seri! Bir dokunuş yeter \ud83d\udc46'],
      ['\u2600\ufe0f Yeni gün, yeni alev', 'Serin {n} gün oldu. Bugün de yak \ud83d\udd25 +20 puan']],
  a: [['\u23f0 {n} günlük serin sönmek üzere!', 'Gün bitmeden bas, alevini kurtar \ud83d\udd25'],
      ['\ud83c\udf19 Uyumadan önce tek dokunuş', '{n} günlük serini koru, +20 puanı al \u2b50'],
      ['\ud83d\ude2e Bugün basmayı unuttun!', '{n} günlük emeğin boşa gitmesin. Hemen bas \ud83d\udd25'],
      ['\ud83d\udd25 Alevin seni bekliyor!', 'Gün bitiyor, {m}. günü kaçırma \ud83d\udcaa'],
      ['\ud83c\udfc3 Son saatler!', 'Serine bas, {m}. güne çık. +20 puan hazır \u2728'],
      ['\ud83d\udee1\ufe0f Serini koruma vakti', '{n} gün az değil! Bir dokunuşla sürdür \ud83d\udd25'],
      ['\u2728 Günü güzel bitir', 'Serine bas, +20 puanla uyu \ud83d\ude34']],
  y: [['\ud83c\udf31 Bugün başlamak için güzel bir gün', 'İlk alevini yak, +20 puan kazan \ud83d\udd25'],
      ['\ud83d\udd25 Alevini yakmaya ne dersin?', 'Tek dokunuşla serin başlasın. +20 puan \u2b50'],
      ['\ud83d\ude80 Yeni bir seri başlat!', 'Her büyük seri 1. günle başlar \ud83d\udcaa'],
      ['\ud83c\udfaf Seni özledik!', 'Gel, serine bas, +20 puanı kap \u2728']]
};
var EA_BLD = [
  [/seni çalışmaya çağırıyor/, '\ud83d\udc4b Arkadaşın seni çağırıyor!', '{b} Hadi, birlikte çalışın \ud83d\udcaa'],
  [/^Yeni ödev$/, '\ud83d\udcda Yeni ödevin var!', '{b}'],
  [/sana arkadaşlık isteği gönderdi/, '\ud83e\udd1d Yeni arkadaşlık isteği!', '{b}'],
  [/arkadaşlık isteğini kabul etti/, '\ud83c\udf89 Artık arkadaşsınız!', '{b}'],
  [/seni etiketledi:/, '\ud83d\udcac Senden bahsettiler!', '{b}'],
  [/^Yeni sınıf$/, '\ud83c\udfeb Yeni sınıfına hoş geldin!', '{b}'],
  [/seni takip etmek istiyor/, '\ud83d\udc40 Seni takip etmek isteyen var!', '{b}'],
  [/takip isteğini onayladı/, '\u2705 Takip isteğin onaylandı!', '{b}'],
  [/seni düelloya davet ediyor/, '\u2694\ufe0f Düelloya var mısın?', '{b} Kabul et, puanları topla \ud83c\udfc6'],
  [/Bildirimler bu cihazda çalışıyor/, '\ud83d\udd14 Harika, bildirimler çalışıyor!', 'Serini ve mesajlarını artık kaçırmazsın \ud83d\udd25']
];
function eaCanli(t, b, tag) {
  t = String(t || ''); b = String(b || ''); tag = String(tag || '');
  try {
    if (/^streak-/.test(tag)) {
      var k = /^(\d+) günlük serin/.exec(b), n = k ? +k[1] : 0, L = n ? (/bitmeden/.test(t) ? EA_SERI.a : EA_SERI.g) : EA_SERI.y;
      var g = Math.floor((Date.parse(tag.slice(7, 17)) || Date.now()) / 864e5) + (!n && /bitmeden/.test(t) ? 2 : 0), x = L[g % L.length];
      var y = function (s) { return s.replace(/\{n\}/g, n).replace(/\{m\}/g, n + 1); };
      return { t: y(x[0]), b: y(x[1]) };
    }
    if (/^chat-/.test(tag)) return { t: '\ud83d\udcac ' + t, b: b };
    // kullanici yazisi eslesmesin: baslik ya da iki noktaya kadar olan kisim bakilir
    var bas = b.split(': ')[0] + (b.indexOf(': ') > 0 ? ':' : '');
    for (var i = 0; i < EA_BLD.length; i++) if (EA_BLD[i][0].test(t) || EA_BLD[i][0].test(bas)) return { t: EA_BLD[i][1], b: EA_BLD[i][2].split('{b}').join(b) };
  } catch (e) {}
  return { t: t, b: b };
}
