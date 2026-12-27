/* Yeni acilis ve giris gorunumu: YALNIZ Admin hesabinin cihazinda yuklenir (index.html head: html.yac). Renkler ve duzen js/acilis.css (araclar/giris.py). */
(function(){
var D=document,$=function(i){return D.getElementById(i)};
var IC='<span class="y-lg"><img src="logo_cam.webp?v=79d9316c" alt=""></span><span class="y-ok">Fen ve Teknoloji<br>Proje AİHL</span><div class="y-ad"><b>ENESLER</b><b>DİL AKADEMİSİ</b></div>';
/* ayni icerik iki kat: ustteki, bandin seklinde kesilir ve acik renktedir */
function iki(e,ic){['','y-ters'].forEach(function(t){var d=D.createElement('div');d.className='y-kat '+t;if(t)d.setAttribute('aria-hidden','true');d.innerHTML=ic;e.appendChild(d)})}
var sp=$('fxSplash');
/* sekme simgesi de temanin logosu; Safari SVG simge gostermez, orada eskisi kalir */
(function(){var L=/*LG*/{"adacayi":"a38f72c9","lacivert":"5b0d4c5a","koyuyesil":"df4ab8d4","haki":"ee5a2f69","gulkurusu":"b364cc68","kahverengi":"a8f0081e","kiremit":"42fd8891","antrasit":"fde2b64e"}/*LG-*/,l=D.querySelector('link[rel=icon]'),e=l&&l.getAttribute('href'),A=window.EA_ACR;if(!l||!A||/^Apple/.test(navigator.vendor))return;
function s(){var t=D.documentElement.getAttribute('data-ac'),h=L[t]?'logo/'+t+'-k.svg?v='+L[t]:e;if(l.getAttribute('href')!==h){l.type=L[t]?'image/svg+xml':'image/png';l.href=h}}
window.EA_ACR=function(t){A(t);s()};s()})();
/* "Ana ekrana ekle" ve "Yukle" ile eklenen simge de yeni logo */
[['manifest','logo/uygulama.webmanifest?v=663f15b7'],['apple-touch-icon','logo/simge-180.png?v=2f0d57d5']].forEach(function(x){var l=D.querySelector('link[rel='+x[0]+']');if(l)l.href=x[1]});
/* "APK indir" Admin'de yeni simgeli uygulamayi indirir (admin-apk dali); paylasilan baglanti herkesin surumu olarak kalir */
D.addEventListener('click',function(e){var a=e.target.closest&&e.target.closest('a[href$="/latest/download/EneslerAkademi.apk"]');if(a&&D.documentElement.classList.contains('yon'))a.href=a.href.replace('latest/download/EneslerAkademi.apk','download/admin-yeni-logo/EneslerAkademi-yeni.apk')},true);
if(sp)iki(sp,IC+'<div class="y-bs">بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ</div><div class="y-yk"><i></i><span>Yükleniyor</span><span>Arapça · Kur’an · İngilizce</span></div>');
/* giris formu hazir olunca index.html cagirir (authUI) */
window.EA_GIRIS=function(c){
 var A=D.querySelector('.login-art'),er=$('eaUpErr');if(!A||!er||A.querySelector('.y-kat'))return;
 iki(A,IC+'<ul class="y-li"><li><b>Arapça Dil Akademisi</b>Okuma kütüphanesi, kelimeler, testler</li><li><b>Kur’an Akademisi</b>Kur’an okuma, Elif Ba, tecvid, dualar</li><li><b>İngilizce Dil Akademisi</b>Metinler, dil bilgisi, kelimeler</li></ul>');
 var o=D.createElement('div');o.className='y-onay';
 o.innerHTML='<label><input type="checkbox" id="yOnay"><span><u role="button" tabindex="0" id="yMet" aria-expanded="false" aria-controls="yMetin">Aydınlatma metnini</u> okudum. 18 yaşından küçüksem velimin haberi var.</span></label><div id="yMetin" tabindex="0" hidden></div>';
 er.parentNode.insertBefore(o,er);
 function ac(e){e.preventDefault();var m=$('yMetin');if(!m.textContent)m.textContent=((window.ENESLER_LEGAL||{}).docs||[]).slice(0,3).map(function(d){return d.title+'\n\n'+d.text}).join('\n\n');m.hidden=!m.hidden;$('yMet').setAttribute('aria-expanded',String(!m.hidden))}
 $('yMet').addEventListener('click',ac);$('yMet').addEventListener('keydown',function(e){if(e.key==='Enter'||e.key===' ')ac(e)});
 $('yOnay').addEventListener('change',function(){c.classList.toggle('y-tm',this.checked);if(this.checked)er.textContent=''});
 c.addEventListener('click',function(e){if(e.target.closest('#eaUpGo')&&!$('yOnay').checked){e.preventDefault();e.stopPropagation();er.textContent='Devam etmek için aydınlatma metnini okuyup kutuyu işaretle.'}},true);
};
})();
