/* Yeni acilis ve giris gorunumu: YALNIZ Admin hesabinin cihazinda yuklenir (index.html head: html.yac). Renkler ve duzen js/acilis.css (araclar/giris.py). */
(function(){
var D=document,$=function(i){return D.getElementById(i)};
var IC='<span class="y-lg"><img src="logo_cam.webp?v=79d9316c" alt=""></span><span class="y-ok">Fen ve Teknoloji<br>Proje AİHL</span><div class="y-ad"><b>ENESLER</b><b>DİL AKADEMİSİ</b></div>';
/* ayni icerik iki kat: ustteki, bandin seklinde kesilir ve acik renktedir */
function iki(e,ic){['','y-ters'].forEach(function(t){var d=D.createElement('div');d.className='y-kat '+t;if(t)d.setAttribute('aria-hidden','true');d.innerHTML=ic;e.appendChild(d)})}
var sp=$('fxSplash');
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
