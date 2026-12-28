/* Kamera, mikrofon ve bildirim izinlerinin tek yeri: cevapsiz kalan ya da reddedilen istegi dogru yaziyla anlatir (index.html, ak.html, verse.html, js/ingilizce.js).
   Android uygulamasinda kamera ve mikrofonu Chrome sorar, uygulamanin kendi ayarinda bu izinler gorunmez. Bildirimi ise uygulama dosyasi (APK) sorar. */
(function(){'use strict';
var W=window,D=document;
function plat(){var u=navigator.userAgent||'';if((D.referrer||'').indexOf('android-app://')===0||(/Android/i.test(u)&&W.matchMedia&&matchMedia('(display-mode: standalone)').matches))return 'app';
 if(/iPhone|iPad|iPod/i.test(u)||(/Macintosh/.test(u)&&navigator.maxTouchPoints>1))return 'ios';return /Android/i.test(u)?'and':'pc'}
function yol(){return [].map.call(arguments,function(x){return '<b>'+x+'</b>'}).join(' → ')}
var AD={kamera:['Kamera','kameraya','kamerayı','camera'],mikrofon:['Mikrofon','mikrofona','mikrofonu','microphone']},DON='Buraya dönüp <b>Yeniden dene</b>’ye bas.';
/* neden: site = bu site icin kapali, cihaz = telefon ya da bilgisayar Chrome'a izin vermiyor */
function adim(k,neden,p){var a=AD[k];
 if(p==='ios')return ['iPhone’un '+yol('Ayarlar','Safari',a[0])+' bölümünde izin ver.','Buraya dönüp sayfayı yenile ve yeniden dene.'];
 if(neden==='cihaz')return p==='pc'?['Bilgisayarın gizlilik ayarlarında tarayıcının '+a[2]+' kullanmasına izin ver.','Tarayıcıyı kapatıp yeniden aç.']:['Telefonun '+yol('Ayarlar','Uygulamalar','Chrome','İzinler',a[0])+' bölümüne gir ve izin ver.'].concat(k==='mikrofon'?['Aynı izni <b>Google</b> uygulamasına da ver, konuşmayı yazıya o çevirir.']:[],DON);
 if(p==='app')return ['Telefonda <b>Chrome</b> uygulamasını aç.','Sağ üstteki <b>⋮</b> menüsünden '+yol('Ayarlar','Site ayarları',a[0])+' bölümüne gir.','<b>'+location.hostname+'</b> adresine dokun ve izin ver.',DON];
 if(p==='and')return ['Adres çubuğunun solundaki <b>ayar simgesine</b> dokun.',yol('İzinler',a[0])+' yolundan izin ver.',DON];
 return ['Adres çubuğunun solundaki <b>site ayarları simgesine</b> tıkla.','<b>'+a[0]+'</b> seçeneğini <b>İzin ver</b> yap.',DON]}
function durum(k){try{return navigator.permissions.query({name:AD[k][3]}).then(function(r){return r.state},function(){return ''})}catch(e){return Promise.resolve('')}}
/* h: hata adi (getUserMedia), hata kodu (konusma tanima) ya da 'susar'. Sonuc: {y: yazi, a: adimlar, t: yeniden denenebilir} */
function bak(k,h){h=String(h||'');var a=AD[k],p=plat();function S(y,t,n){return {y:y,a:n?adim(k,n,p):[],t:t!==0}}
 if(/NotFound|Overconstrained/.test(h))return Promise.resolve(S('Bu cihazda '+a[0].toLowerCase()+' bulunamadı.',0));
 if(h==='audio-capture')return Promise.resolve(S('Mikrofon bulunamadı ya da başka bir uygulama kullanıyor.'));
 if(/NotReadable|TrackStart|AbortError/.test(h))return Promise.resolve(S(a[0]+' başka bir uygulamada açık olabilir. Onu kapatıp yeniden dene.'));
 if(h==='network')return Promise.resolve(S('Konuşmanı yazıya çevirmek için internet gerekiyor. Bağlantını kontrol edip yeniden dene.'));
 if(h==='no-speech')return Promise.resolve(S('Sesini duyamadım. Mikrofona basıp yeniden konuş.'));
 if(h==='language-not-supported')return Promise.resolve(S('Bu cihaz bu dilde konuşmayı yazıya çeviremiyor.',0));
 var izin=/NotAllowed|not-allowed|Permission|Security/.test(h);if(!izin&&h!=='susar')return Promise.resolve(S(a[0]+' açılamadı. Yeniden dene.'));
 return durum(k).then(function(s){
  if(s==='denied'||(izin&&!s))return S(p==='app'?a[0]+' izni kapalı. Uygulama '+a[2]+' Chrome üzerinden kullanır, izni oradan açabilirsin:':a[0]+' izni kapalı. Şöyle açabilirsin:',1,'site');
  if(s==='granted')return izin?S((p==='pc'?'Bilgisayar, tarayıcının ':'Telefon, Chrome’un ')+a[2]+' kullanmasına izin vermiyor. Şöyle açabilirsin:',1,'cihaz'):S(k==='kamera'?'Kamera cevap vermedi. Kamerayı kullanan başka bir uygulama varsa kapatıp yeniden dene.':'Ses tanıma hizmeti cevap vermedi. Biraz sonra yeniden dene.');
  if(izin)return S('İzin verilmedi. Yeniden dene ve açılan pencerede '+a[1]+' izin ver.');
  return p==='pc'?S('Tarayıcı, adres çubuğunun yanında '+a[0].toLowerCase()+' izni soruyor. Oradan izin ver.'):S('İzin penceresi açılmadı. Yeniden dene. Yine açılmazsa:',1,'cihaz')})}
/* Istek cevapsiz kalirsa f(0) 3 sn sonra (ipucu), f(1) 12 sn sonra cagrilir. Izin penceresi acildiysa (sayfa odagi gitti) f(1) gelmez. Donen islev nobeti bitirir */
function nobet(f){var gor=0,a=setTimeout(function(){f(0)},3000),b=setTimeout(function(){bit();if(!gor)f(1)},12000);function g(){gor=1}
 W.addEventListener('blur',g);D.addEventListener('visibilitychange',g);
 function bit(){clearTimeout(a);clearTimeout(b);W.removeEventListener('blur',g);D.removeEventListener('visibilitychange',g)}return bit}
function say(m){if(m&&W.toast)W.toast(m)}
/* o: {b: baslik, y: yazi, a: adimlar, t: yeniden dene islevi} */
function ac(o){var d=D.getElementById('eaNH');if(!d){d=D.createElement('div');d.id='eaNH';D.body.appendChild(d)}
 d.innerHTML='<div class="nh-b" role="dialog" aria-modal="true" aria-labelledby="nhB"><h4 id="nhB">'+o.b+'</h4><p>'+o.y+'</p>'+(o.a.length?'<ol>'+o.a.map(function(x){return '<li>'+x+'</li>'}).join('')+'</ol>':'')+'<div class="nh-a">'+(o.t?'<button type="button" class="btn light" data-nh="x">Kapat</button><button type="button" class="btn" data-nh="r">Yeniden dene</button>':'<button type="button" class="btn" data-nh="x">Tamam</button>')+'</div></div>';
 d.onclick=function(e){var r=e.target.closest('[data-nh=r]');if(e.target===d||r||e.target.closest('[data-nh=x]'))d.classList.remove('on');if(r)setTimeout(o.t,50)};
 d.classList.add('on')}
/* Izin sorununda pencere, digerlerinde kisa mesaj */
function anlat(k,h,yeniden){if(!h||h==='aborted')return;bak(k,h).then(function(s){if(s.a.length)ac({b:AD[k][0]+' izni',y:s.y,a:s.a,t:yeniden});else say(s.y)})}
/* Konusma tanima: rec.start() cagrilmadan hemen once baglanir. Hic baslamazsa kapatir ve nedenini soyler */
function dinle(rec,yeniden,bitti){var son=nobet(function(n){if(!n)return durum('mikrofon').then(function(s){if(s==='prompt'&&!bas)say('Açılan pencerede mikrofona izin ver.')});
  if(bitti)bitti();try{rec.abort()}catch(e){}anlat('mikrofon','susar',yeniden)}),bas=0;
 function b(){bas=1;son()}rec.addEventListener('start',b);rec.addEventListener('audiostart',b);rec.addEventListener('error',b);rec.addEventListener('end',b)}
W.eaIzin={plat:plat,bak:bak,nobet:nobet,ac:ac,anlat:anlat,dinle:dinle};
/* Bildirim. yok: istek hic cevaplanmadi (uygulama dosyasi pencereyi acamadi) */
W.eaNotifHelp=function(yok){var k=plat(),api='Notification' in W;if(yok&&k!=='app')return;
 ac({b:'Bildirimleri aç',y:!api&&k==='ios'?'iPhone’da bildirimler yalnız ana ekrana eklenen uygulamada çalışır:':yok?'Telefon izin penceresini açmadı. Bildirimleri telefonun ayarlarından açabilirsin:':'Bildirimler bu cihazda engellenmiş. İzni ayarlardan açabilirsin:',
  a:{app:['Telefonun <b>Ayarlar</b> uygulamasını aç.','<b>Uygulamalar</b> bölümünden <b>Enesler Dil Akademisi</b>’ni seç.','<b>Bildirimler</b>’e gir ve <b>izin ver</b>.','Uygulamayı <b>kapatıp yeniden aç</b>.'],
   and:['Adres çubuğunun solundaki <b>ayar simgesine</b> dokun.',yol('İzinler','Bildirimler')+' yolundan izin ver.','Sayfayı yenile ve <b>Yeniden dene</b>’ye bas.'],
   ios:['Siteyi Safari’de '+yol('Paylaş','Ana Ekrana Ekle')+' ile ekle ve oradan aç.','iPhone’un '+yol('Ayarlar','Bildirimler','Enesler Dil Akademisi')+' bölümünü aç.','Uygulamaya dönüp <b>Bildirimleri etkinleştir</b>’e bas.'],
   pc:['Adres çubuğunun solundaki <b>site ayarları simgesine</b> tıkla.','<b>Bildirimler</b> seçeneğini <b>İzin ver</b> yap.','Sayfayı yenile (F5) ve <b>Yeniden dene</b>’ye bas.']}[k],
  t:k==='app'||!api?0:function(){W.eaEnableNotif&&W.eaEnableNotif()}})};
})();
