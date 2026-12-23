/* Turkce Akademisi: Turkce (A0-C2) ve Edebiyat. Veriler turkce/ klasorundeki JSON dosyalarindadir. */
(function(){
var SR=(document.currentScript&&document.currentScript.src.split('?v=')[1])||'',ST={},IX=null,V={turkce:{s:'ev'},edebiyat:{s:'ev'}},P=null,PK='';
function E(x){return String(x==null?'':x).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]})}
function ic(n){return '<svg class=ic aria-hidden="true"><use href="#i-'+n+'"></use></svg>'}
var GERI='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>';
var DUR='<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M7 5h4v14H7zM13 5h4v14h-4z"/></svg>';
var CAL='<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M7 4.5v15l12-7.5z"/></svg>';
function al(p){if(ST[p])return ST[p];return ST[p]=fetch('turkce/'+p+'.json'+(SR?'?v='+SR:'')).then(function(r){if(!r.ok)throw r.status;return r.json()}).catch(function(e){delete ST[p];throw e})}
/* ilerleme: hesaba bagli anahtar, uygulamanin kendi esitlemesiyle tasinir */
function yukle(){var u='';try{u=localStorage.getItem('enesler_current_user')||''}catch(e){}PK='ea_tr_'+(u||'misafir');try{P=JSON.parse(localStorage.getItem(PK)||'{}')}catch(e){P={}}if(!P||typeof P!='object')P={};P.d=P.d||{};P.y=P.y||{};if(!P.dil)P.dil='en'}
function yaz(){try{localStorage.setItem(PK,JSON.stringify(P))}catch(e){}}
function bitti(k,v){v=v==null?1:v;if(P.d[k]==null||v>P.d[k]){P.d[k]=v;yaz()}}
function dil(){return IX.diller.filter(function(d){return d.k===P.dil})[0]||IX.diller[0]}
/* T: Turkce sayfasinda arayuz yazisini secilen dile cevirir (dil/<dil>/arayuz.json); Edebiyat'ta Turkce kalir */
var UI={};
function T(t,o){var r=SY2==='turkce'&&UI[t]||t;if(o)for(var k in o)r=r.replace('{'+k+'}',o[k]);return r}
function yon(){return ' lang="'+dil().k+'" dir="'+dil().yon+'"'}
function low(w){return w.replace(/I/g,'ı').replace(/İ/g,'i').toLowerCase()}
function kar(a){a=a.slice();for(var i=a.length-1;i>0;i--){var j=Math.floor(Math.random()*(i+1)),t=a[i];a[i]=a[j];a[j]=t}return a}
function cub(n){return '<div class="tk-cb" role="progressbar" aria-valuemin="0" aria-valuemax="100" aria-valuenow="'+n+'"><i style="width:'+n+'%"></i></div>'}
function tik(v){return '<span class="tk-tik'+(v?' on':'')+'"'+(v?' aria-label="Tamamlandı"':' aria-hidden="true"')+'>✓</span>'}
/* ---- ses ---- */
var SY=window.speechSynthesis||null,OK=null;
function sesler(){try{return SY?SY.getVoices():[]}catch(e){return []}}
function trses(){return sesler().filter(function(v){return /^tr/i.test(v.lang)})}
function sesYok(){return !pro()&&(!SY||(sesler().length>0&&!trses().length))}
if(SY)sesler();
/* konusmaciya gore ses: k kadin, e erkek, y yasli. Pro ses ElevenLabs'tir (anahtar uygulamanin geri kalaniyla ortak); uretilen ses cihazda saklanir, ayni cumle ikinci kez kredi harcamaz */
var KADIN=' zeynep meryem elif ayşe leyla emine saliha aygül fatma hatice bermet elena selin merve sare sümeyye yasemin zühre amine halime aynur güneş leysan aysen dilnur günel nigar aigerim nodira maral ceren alsu maria gulnaz patigül samira farida aziza gülbahar gülnara alfia svetlana dinara defne ada nehir derya asya ece nine anne öğretmen sunucu hemşire kızı abla ',YASLI=' dede derviş nine usta ihtiyar tüccar ';
var EV={k:['EXAVITQu4vr4xnSDxMaL','FGY2WhTYpPnrIDTdsKH5','Xb7hH8MSUJpSbSDYk0k2'],e:['JBFqnCBsd6RMkjVDRZzb','TX3LPaxmHKxFdv7VOQHJ','nPczCjzI2devNBz1zQrb'],y:['pqHfZKP75CvOlQylNhV4']},PK2=0,AU=null;
function anahtar(){try{return localStorage.getItem('enesler_el_key')||localStorage.getItem('enesler_eleven')||''}catch(e){return ''}}
function pro(){return !PK2&&P&&P.ses!=='cihaz'&&!!anahtar()}
/* kisiler: metindeki konusmacilar sirayla; ayni turdekiler farkli ses alir */
function sesAta(ad2){var sy={k:0,e:0,y:0};return ad2.map(function(n){var w=' '+low(String(n||'')).split(' ')[0]+' ',y=YASLI.indexOf(w)>-1,g=KADIN.indexOf(w)>-1?'k':'e',t=y&&g==='e'?'y':g;return {g:g,y:y,i:sy[t]++,v:EV[t][(sy[t]-1)%EV[t].length]}})}
function cihaz(t,o){var u=new SpeechSynthesisUtterance(t),v=trses(),k=o.kim||{g:'k',i:0},re=k.g==='k'?/emel|yelda|filiz|seda|female|kad[ıi]n/i:/ahmet|tolga|cem|\bmale|erkek/i,z=v.filter(function(x){return re.test(x.name)}),u2=k.i%3*.12;
 u.lang='tr-TR';u.rate=(o.hiz||.85)*(k.y?.92:1);if(v.length)u.voice=z[0]||v[0];if(o.kim)u.pitch=k.y?.65:z.length?1+(k.i%3?(k.i%3===1?.12:-.12):0):k.g==='k'?1.18+u2:.72+u2;u.onend=function(){if(o.son)o.son()};u.onerror=function(){if(o.hata)o.hata()};window.__tkU=u;SY.speak(u)}
function kutu(){return window.caches?caches.open('ea-tr-ses').catch(function(){return null}):Promise.resolve(null)}
function uret(t,vid){var ad3='https://ses.yerel/'+vid+'/'+encodeURIComponent(t);return kutu().then(function(c){return (c?c.match(ad3):Promise.resolve()).then(function(r){if(r)return r.blob();
 return fetch('https://api.elevenlabs.io/v1/text-to-speech/'+vid+'?output_format=mp3_44100_64',{method:'POST',headers:{'xi-api-key':anahtar(),'Content-Type':'application/json'},body:JSON.stringify({text:t,model_id:'eleven_multilingual_v2'})}).then(function(q){if(!q.ok)return q.json().catch(function(){return {}}).then(function(d){throw d.detail&&(d.detail.status||d.detail.code)||q.status});return q.blob()}).then(function(b){if(c)c.put(ad3,new Response(b)).catch(function(){});return b})})})}
var SN=0;
function soyle(t,o){o=o||{};var no=++SN;if(!pro())return cihaz(t,o);var a=AU=window.__eaAudGet?window.__eaAudGet():(AU||new Audio());
 uret(t,(o.kim||sesAta([''])[0]).v).then(function(b){if(no!==SN)return;var u=URL.createObjectURL(b);a.onended=function(){URL.revokeObjectURL(u);if(no===SN&&o.son)o.son()};a.onerror=null;a.src=u;try{a.preservesPitch=true}catch(e){}a.playbackRate=a.defaultPlaybackRate=o.hiz?(o.hiz<.7?.75:o.hiz>1?1.15:1):1;return a.play()}).catch(function(e){if(no!==SN)return;PK2=1;if(window.toast)toast(T(/quota/.test(e)?'ElevenLabs kredisi bitti. Cihaz sesi kullanılıyor.':'Pro ses çalışmadı. Cihaz sesi kullanılıyor.'));if(sesYok()){if(o.hata)o.hata()}else cihaz(t,o)})}
function durSes(){SN++;try{if(AU)AU.pause()}catch(e){}try{if(SY)SY.cancel()}catch(e){}}
function sus(){if(OK){OK.cal=0;OK.no++;OK=null}durSes()}
function tek(t,kim){if(sesYok()){if(window.toast)toast(T('Bu cihazda Türkçe ses yüklü değil. Metni okuyarak devam edebilirsin.'));return}var o=OK;if(o)o.dur();durSes();soyle(t,{kim:kim})}
function proAc(){proKapa();var d=document.createElement('div'),k=anahtar(),c=P.ses==='cihaz';d.id='tkPro';d.setAttribute('role','dialog');d.setAttribute('aria-label',T('Pro ses'));
 d.innerHTML='<form'+(SY2==='turkce'?yon():'')+'><h3>'+T('Pro ses')+'</h3><p>'+T('Her konuşmacı ayrı ve doğal bir sesle okunur. Bunun için kendi ElevenLabs anahtarını gir.')+'</p><p><small>'+T('Anahtarı elevenlabs.io → Profile → API Keys bölümünden alabilirsin.')+'</small></p><input type="password" autocomplete="off" dir="ltr" placeholder="sk_…" aria-label="ElevenLabs" value="'+E(k)+'"><div class="tk-alt"><button class="tk-dg ana">'+T('Kaydet')+'</button>'+(k?'<button type="button" class="tk-dg" data-p="d">'+T(c?'Pro sesi kullan':'Cihaz sesini kullan')+'</button><button type="button" class="tk-dg" data-p="s">'+T('Anahtarı sil')+'</button>':'')+'<button type="button" class="tk-dg" data-p="k">'+T('Kapat')+'</button></div></form>';
 d.addEventListener('click',function(e){var b=e.target.closest('[data-p]');if(e.target!==d&&!b)return;var x=b?b.dataset.p:'k';if(x==='d'){P.ses=c?'':'cihaz';PK2=0;yaz()}if(x==='s'){try{localStorage.removeItem('enesler_el_key');localStorage.removeItem('enesler_eleven');var cu=localStorage.getItem('enesler_current_user');if(cu)localStorage.removeItem('ea_elk_'+cu);sessionStorage.setItem('ea_elk_cleared','1')}catch(y){}}proKapa()});
 d.firstChild.addEventListener('submit',function(e){e.preventDefault();var v=d.querySelector('input').value.trim();if(v.length<20){if(window.toast)toast(T('Anahtar eksik görünüyor.'));return}try{localStorage.setItem('enesler_el_key',v);sessionStorage.removeItem('ea_elk_cleared')}catch(y){}P.ses='';PK2=0;yaz();proKapa();if(window.toast)toast(T('Pro ses açıldı.'))});
 document.body.appendChild(d);d.className='tk'}
function proKapa(){var d=document.getElementById('tkPro');if(!d)return false;d.remove();document.querySelectorAll('.tk [data-o=p]').forEach(function(b){b.classList.toggle('on',pro())});return true}
function bol(t){return (t.match(/[^.!?…]+[.!?…”"’)]*\s*/g)||[t]).map(function(x){return x.trim()}).filter(function(x){return /[^\W_]|[çğıöşüÇĞİÖŞÜ]/.test(x)})}
function oynatici(kok,cs,yeri){
 var kisi=[],q=[],yer=0,hiz=.85,o={cal:0,no:0};
 cs.forEach(function(c,i){if(!c.t)return;var k=c.k?kisi.indexOf(c.k):0;if(k<0){kisi.push(c.k);k=kisi.length-1}bol(c.t.replace(/^\s*[—–-]\s*/,'').replace(/\([^)]*\)/g,' ')).forEach(function(t){q.push({i:i,t:t,n:k})})});
 var KM=o.kim=sesAta(kisi);var b=document.createElement('div');b.className='tk-ses';
 b.innerHTML='<button class="tk-dg ana" data-o="c" aria-label="Dinle">'+CAL+'<span>'+T('Dinle')+'</span></button><button class="tk-dg" data-o="g" aria-label="Önceki cümle">'+GERI+'</button><button class="tk-dg" data-o="i" aria-label="Sonraki cümle"><span style="display:grid;transform:scaleX(-1)">'+GERI+'</span></button><button class="tk-dg" data-o="h" aria-label="Okuma hızı">'+T('Normal')+'</button><button class="tk-dg'+(pro()?' on':'')+'" data-o="p">'+T('Pro ses')+'</button>'+cub(0)+'<div class="tk-uy" hidden></div>';
 if(yeri)yeri.appendChild(b);else kok.insertBefore(b,kok.firstChild);
 var bc=b.querySelector('[data-o=c]'),cb=b.querySelector('.tk-cb i'),uy=b.querySelector('.tk-uy');
 function ciz(){bc.innerHTML=(o.cal?DUR:CAL)+'<span>'+T(o.cal?'Durdur':'Dinle')+'</span>';bc.setAttribute('aria-label',o.cal?'Durdur':'Dinle');cb.style.width=Math.round((o.cal||yer?yer+(o.cal?1:0):0)/q.length*100)+'%';
  kok.querySelectorAll('.tk-c.ok').forEach(function(x){x.classList.remove('ok')});if(o.cal){var s=kok.querySelector('.tk-c[data-i="'+q[yer].i+'"]');if(s){s.classList.add('ok');var r=s.getBoundingClientRect();if(r.bottom>innerHeight-90||r.top<80)s.scrollIntoView({block:'center',behavior:'smooth'})}}}
 function git(){var no=++o.no;durSes();ciz();if(pro()&&q[yer+1])setTimeout(function(){if(no===o.no&&o.cal&&pro())uret(q[yer+1].t,KM[q[yer+1].n].v).catch(function(){})},900);soyle(q[yer].t,{hiz:hiz,kim:KM[q[yer].n],son:function(){if(no!==o.no||!o.cal)return;if(yer<q.length-1){yer++;git()}else{o.cal=0;yer=0;ciz();cb.style.width='100%'}},hata:function(){if(no!==o.no||!o.cal)return;o.dur();uy.hidden=false;uy.textContent=T('Ses çalınamadı. Metni okuyarak devam edebilirsin.');if(o.metin)o.metin()}})}
 o.dur=function(){o.cal=0;o.no++;durSes();ciz()};
 b.addEventListener('click',function(e){var t=e.target.closest('[data-o]');if(!t)return;var k=t.dataset.o;
  if(k==='p')return proAc();
  if(k==='h'){hiz=hiz===.85?.6:hiz===.6?1.05:.85;t.textContent=T(hiz===.6?'Yavaş':hiz===.85?'Normal':'Hızlı');if(o.cal)git();return}
  if(sesYok()){uy.hidden=false;uy.textContent=T('Bu cihazda Türkçe ses yüklü değil. Metni okuyarak devam edebilirsin.');if(o.metin)o.metin();return}
  uy.hidden=true;OK=o;
  if(k==='c'){if(o.cal)o.dur();else{o.cal=1;git()}return}
  yer=Math.max(0,Math.min(q.length-1,yer+(k==='g'?-1:1)));if(o.cal)git();else{o.cal=1;git()}});
 return o}
/* ---- kelime karti ---- */
function kapat(){var k=document.getElementById('tkKart');if(!k)return false;k.remove();document.documentElement.classList.remove('tk-ac');document.querySelectorAll('.tk w.on').forEach(function(x){x.classList.remove('on')});return true}
function kart(goster,kok,anlam,ornek,kisi){kapat();var k=document.createElement('div');k.id='tkKart';k.setAttribute('role','dialog');k.setAttribute('aria-label','Kelime anlamı');
 k.innerHTML='<div class="b"><b lang="tr">'+E(goster)+'</b><button data-ks aria-label="Dinle">'+ic('vol')+'</button><button data-kk aria-label="Kapat">'+ic('x')+'</button></div>'+
 (kok&&low(kok)!==low(goster)?'<small>'+T('Yalın hâli')+': <b lang="tr">'+E(kok)+'</b></small>':'')+'<div class="an"'+yon()+'>'+E(kisi?T('Özel ad'):anlam||T('Bu kelimenin anlamı henüz eklenmedi.'))+'</div>'+
 (ornek?'<div class="or"><small>'+T('Örnek')+'</small><div lang="tr">'+E(ornek)+'</div></div>':'');
 k.addEventListener('click',function(e){if(e.target.closest('[data-kk]'))kapat();else if(e.target.closest('[data-ks]'))tek(goster)});
 document.body.appendChild(k);document.documentElement.classList.add('tk-ac')}
/* ---- seviye verisi ---- */
function soz(l){return Promise.all(l.map(function(x){return al('sozluk/'+x)}).concat(l.map(function(x){return al('dil/'+P.dil+'/'+x)}))).then(function(r){
 var n=l.length,o={kel:{},bic:{},an:{},};for(var i=0;i<n;i++){Object.assign(o.kel,r[i].kelime);Object.assign(o.bic,r[i].bicim);Object.assign(o.an,r[n+i].kelime)}return o})}
function sozc(t,o){return E(t).replace(/([A-Za-zÇĞİÖŞÜçğıöşüâîû]+(?:&#39;[A-Za-zçğıöşü]+)?)/g,function(m,a,i,s){if(/&[#a-z0-9]*$/.test(s.slice(Math.max(0,i-5),i))&&/^(amp|lt|gt|quot)$/.test(m))return m;return o&&!o(low(m.replace(/&#39;/g,"'")))?m:'<w>'+m+'</w>'})}
function ad(k){return k.split('#')[0]}
/* ---- ortak parcalar ---- */
function ust(b,alt,geri,d){return '<div class="tk-ust">'+(geri?'<button class="tk-geri" data-geri aria-label="Geri">'+GERI+'</button>':'')+'<h2>'+E(b)+(alt?'<small>'+E(alt)+'</small>':'')+'</h2>'+(d?'<select class="tk-dil" aria-label="Çeviri dili">'+IX.diller.map(function(x){return '<option value="'+x.k+'"'+(x.k===P.dil?' selected':'')+'>'+E(x.ad)+(x.k==='en'||x.ad===x.tr?'':' – '+E(x.tr))+'</option>'}).join('')+'</select>':'')+'</div>'}
function yonerge(tr){return '<div class="tk-yon"'+yon()+'><b>'+E(T(tr))+'</b></div>'}
function sekme(L,on){return '<div class="tk-sek" role="tablist">'+L.map(function(x){return '<button role="tab" data-sek="'+x[0]+'" aria-selected="'+(x[0]===on)+'"'+(x[0]===on?' class="on"':'')+'>'+E(T(x[1]))+'</button>'}).join('')+'</div>'}
/* sorular: [{s,c,d,a}] ; son(yuzde) */
function sorular(kok,L,uz,son,tekrar){var kal=L.length,dg=0;
 L.forEach(function(x,n){var d=document.createElement('div');d.className='tk-s';var sir=x.sabit?x.c.map(function(_,i){return i}):kar(x.c.map(function(_,i){return i}));
  d.innerHTML='<p>'+(n+1)+'. '+(x.ses?'<button class="tk-dg" data-ses>'+ic('vol')+T('Dinle')+'</button>':x.ui?E(T(x.s)):E(x.s)).replace('___','<span aria-label="boşluk">______</span>')+'</p>'+(!x.ui&&T(x.s)!==x.s?'<p class="tk-cv"'+yon()+'>'+E(T(x.s))+'</p>':'')+'<div class="tk-sc'+(uz?' uz':'')+'">'+sir.map(function(i){return '<button data-c="'+i+'">'+E(x.sabit?T(x.c[i]):x.c[i])+'</button>'}).join('')+'</div><p class="tk-ac" role="status" hidden></p>';
  d.addEventListener('click',function(e){if(e.target.closest('[data-ses]'))return tek(x.ses);var b=e.target.closest('[data-c]');if(!b||b.disabled)return;var ok=+b.dataset.c===x.d;d.querySelectorAll('[data-c]').forEach(function(z){z.disabled=true;if(+z.dataset.c===x.d)z.classList.add('d')});if(!ok)b.classList.add('y');else dg++;
   var a=d.querySelector('.tk-ac');a.hidden=false;if(SY2==='turkce')a.dir=dil().yon;var ac=x.a||'';a.innerHTML='<b>'+T(ok?'Doğru!':'Yanlış.')+'</b> '+(ac?(SY2==='turkce'&&T(ac)===ac?'<span>'+T('Metinde:')+'</span> <bdi lang="tr">'+E(ac)+'</bdi>':'<span'+(SY2==='turkce'?yon():'')+'>'+E(T(ac))+'</span>'):ok?'':T('Doğru cevap:')+' <bdi>'+E(x.c[x.d])+'</bdi>');
   if(!--kal){var y=Math.round(dg/L.length*100),z=document.createElement('div');z.className='tk-son';z.innerHTML='<div>'+T('{n} sorudan {d} doğru',{n:L.length,d:dg})+'</div><div class="tk-alt" style="margin-top:10px"><button class="tk-dg">'+T('Yeniden çöz')+'</button></div>';z.querySelector('button').onclick=tekrar;kok.appendChild(z);son(y)}});
  kok.appendChild(d)})}
function dyList(L){return L.map(function(x){return {s:x.s,c:['Doğru','Yanlış'],d:x.d?0:1,a:x.a,sabit:1}})}
/* eslestirme: [[sol,sag]] */
function esle(kok,L,cev,son,yeni){var g=document.createElement('div');g.className='tk-es';var a=kar(L.map(function(_,i){return i})),b=kar(a),sec=null,kal=L.length;
 g.innerHTML='<div>'+a.map(function(i){return '<button data-l="'+i+'" lang="tr">'+E(L[i][0])+'</button>'}).join('')+'</div><div'+(cev?yon():'')+'>'+b.map(function(i){return '<button data-r="'+i+'">'+E(L[i][1])+'</button>'}).join('')+'</div>';
 g.addEventListener('click',function(e){var t=e.target.closest('button');if(!t||t.disabled)return;if(sec===t){t.classList.remove('sec');sec=null;return}
  if(!sec||(sec.dataset.l==null)===(t.dataset.l==null)){if(sec)sec.classList.remove('sec');sec=t;t.classList.add('sec');return}
  var s=sec;sec=null;s.classList.remove('sec');var x=s.dataset.l||s.dataset.r,y=t.dataset.l||t.dataset.r;
  if(x===y){[s,t].forEach(function(z){z.classList.add('d');z.disabled=true});if(!--kal){var o=document.createElement('div');o.className='tk-son';o.style.marginTop='14px';o.innerHTML='<div>'+T('Hepsini eşleştirdin.')+'</div><div class="tk-alt" style="margin-top:10px"><button class="tk-dg">'+T(cev?'Yeni kelimeler':'Yeniden çöz')+'</button></div>';o.querySelector('button').onclick=yeni;kok.appendChild(o);son()}}
  else{[s,t].forEach(function(z){z.classList.add('y')});setTimeout(function(){[s,t].forEach(function(z){z.classList.remove('y')})},550)}});
 kok.appendChild(g)}
function sirala(kok,L,son){var kal=L.length;L.forEach(function(c,n){var w=c.split(' '),d=document.createElement('div'),sec=[],bas=kar(w.map(function(_,i){return i}));if(w.length>1&&bas.every(function(x,i){return x===i}))bas.reverse();d.className='tk-s';
 function ciz(){var bt=sec.length===w.length,ok=bt&&sec.map(function(i){return w[i]}).join(' ')===c;d.innerHTML='<p>'+T('{n}. cümle',{n:n+1})+'</p><div class="tk-cp hed">'+sec.map(function(i,k){return '<button data-g="'+k+'"'+(ok?' disabled':'')+'>'+E(w[i])+'</button>'}).join('')+'</div><div class="tk-cp">'+bas.filter(function(i){return sec.indexOf(i)<0}).map(function(i){return '<button data-e="'+i+'">'+E(w[i])+'</button>'}).join('')+'</div>'+(bt?'<p class="tk-ac" role="status"><b>'+T(ok?'Doğru!':'Olmadı.')+'</b> '+(ok?E(c):T('Kelimelere dokunup geri al, yeniden dene.'))+'</p>':'');return ok}
 d.addEventListener('click',function(e){var a=e.target.closest('[data-e]'),g=e.target.closest('[data-g]');if(a)sec.push(+a.dataset.e);else if(g&&!g.disabled)sec.splice(+g.dataset.g,1);else return;if(ciz()&&!--kal)son()});ciz();kok.appendChild(d)})}
/* ---- ilerleme yuzdeleri ---- */
var BL=[['konu','Konu'],['metin','Metin'],['alis','Alıştırma'],['test','Test'],['acik','Açık Uçlu']];
function tmK(z,n){return z.k+'-'+(n+1)}
function tmY(z,n){return z.temalar[n].hazir?Math.round(BL.filter(function(b){return P.d[tmK(z,n)+'.'+b[0]]!=null}).length/5*100):0}
/* ---- gorunumler ---- */
var G={};
G.turkce=function(r,v){
 if(v.s==='kaynak')return kaynak(r);
 if(v.s==='kit')return kitap(r,v);
 if(v.s==='dk')return konu(r,v);
 if(v.s==='ev'&&FK.b==='dk')return yol(r);
 return raf(r)};
/* ---- okuma kutuphanesi: Arapca kutuphanedeki 92 metnin Turkcesi (araclar/turkce_kitap.py) ---- */
var FK={b:'kit',lv:'',q:'',c:'',y:0};
var BB=[['kit','Kütüphane','Türkçe Okuma Kütüphanesi'],['dk','Dil Kuralları','Dil Kuralları']];
function bas(){return ust(T(BB.filter(function(x){return x[0]===FK.b})[0][2]),null,0,1)+'<div class="tk-sek" role="tablist">'+BB.map(function(x){return '<button role="tab" data-bol="'+x[0]+'" aria-selected="'+(FK.b===x[0])+'"'+(FK.b===x[0]?' class="on"':'')+'>'+T(x[1])+'</button>'}).join('')+'</div>'}
/* ---- dil kurallari: siralı konular; her konu %60 ile sonrakini acar, gunde bir konu onerilir ---- */
function gun(){var d=new Date();return d.getFullYear()+'-'+(d.getMonth()+1)+'-'+d.getDate()}
function kural(){return Promise.all(IX.kural.map(function(k){return Promise.all([al('kural/'+k),al('dil/'+P.dil+'/kural-'+k)])})).then(function(r){var o=[];r.forEach(function(x,i){x[0].forEach(function(k,n){o.push({k:'R.'+IX.kural[i]+'.'+n,lv:IX.kural[i].toUpperCase(),d:k,c:x[1][n]})})});return o})}
function gec(x){return P.d[x.k]!=null&&P.d[x.k]>=60}
function yol(r){return kural().then(function(L){var n=0;while(n<L.length&&gec(L[n]))n++;var x=L[n],bt=P.g===gun(),lv='';
 r.innerHTML=bas()+'<div class="tk-gun"'+yon()+'>'+(x?'<small>'+T(bt?'Bugünkü konu tamam. Yarının konusu hazır:':'Bugünün konusu')+'</small><b>'+E(x.c.ad)+'</b><span lang="tr">'+E(x.d.ad)+'</span><button class="tk-dg'+(bt?'':' ana')+'" data-dk="'+n+'">'+T(n?'Devam et':'Başla')+'</button>':'<b>'+T('Bütün konuları tamamladın.')+'</b>')+cub(Math.round(n/L.length*100))+'</div><ol class="tk-yol">'+L.map(function(x,i){var b='';if(x.lv!==lv){lv=x.lv;b='<li class="lv">'+lv+'</li>'}return b+'<li><button data-dk="'+i+'"'+(i>n?' disabled title="'+T('Önce önceki konuyu tamamla.')+'"':'')+' class="'+(i<n?'ok':i===n?'su':'')+'"><i>'+(i<n?'✓':i+1)+'</i><span><b'+yon()+'>'+E(x.c.ad)+'</b><small lang="tr">'+E(x.d.ad)+'</small></span></button></li>'}).join('')+'</ol><div class="tk-alt"><button class="tk-dg" data-kay>'+T('Kaynakça')+'</button></div>'})}
function konu(r,v){return kural().then(function(L){var x=L[v.n],d=x.d,c=x.c,y=yon();
 r.innerHTML=ust(c.ad,x.lv+' · '+T('{n}. konu',{n:v.n+1})+' · '+d.ad,1,1)+'<section class="tk-kur"'+y+'><h3>'+T('Kural')+'</h3><ul>'+c.p.map(function(p){return '<li>'+E(p)+'</li>'}).join('')+'</ul></section><div class="tk-tb tk-dt" lang="tr"><table>'+d.t.map(function(t){return '<tr><th scope="row">'+E(t[0])+'</th><td>'+E(t[1])+'</td></tr>'}).join('')+'</table></div><h3 class="tk-ar"'+y+'>'+T('Örnekler')+'</h3><div class="tk-orn">'+d.o.map(function(t,i){return '<div><button data-od="'+i+'" aria-label="'+T('Dinle')+'">'+ic('vol')+'</button><span><b lang="tr">'+E(t)+'</b><small'+y+'>'+E(c.o[i])+'</small></span></div>'}).join('')+'</div><h3 class="tk-ar"'+y+'>'+T('Alıştırma')+'</h3><p class="tk-yon"'+y+'>'+T('Sonraki konunun açılması için en az %60 doğru yap.')+'</p><div class="sr"></div><h3 class="tk-ar"'+y+'>'+T('Cümle kurma')+'</h3><div class="cu"></div>';
 r.querySelector('.tk-orn').addEventListener('click',function(e){var t=e.target.closest('[data-od]');if(t)tek(d.o[+t.dataset.od])});
 var s=r.querySelector('.sr');function kur(){s.innerHTML='';sorular(s,kar(d.al).map(function(q){return {s:q.y?'Hangisi doğru yazılmış?':q.s,c:q.c,d:0,ui:q.y}}),0,function(p){var ilk=!gec(x);bitti(x.k,p);if(p<60)return;if(ilk){P.g=gun();yaz()}var z=s.querySelector('.tk-son');z.firstChild.insertAdjacentHTML('beforebegin','<b>'+T('Konu tamam!')+'</b>');if(L[v.n+1])z.querySelector('.tk-alt').insertAdjacentHTML('beforeend','<button class="tk-dg ana" data-dk="'+(v.n+1)+'">'+T('Sonraki konu')+'</button>')},kur)}kur();
 sirala(r.querySelector('.cu'),d.o.filter(function(t){return t.split(' ').length>2}),function(){bitti(x.k+'.s')})})}
function raf(r){return al('kitap/liste').then(function(L){var kn={};L.forEach(function(x){kn[x.konu]=1});
 r.innerHTML=bas()+'<div class="tk-ara"><input type="search" placeholder="'+T('Metin ara…')+'" aria-label="'+T('Metin ara…')+'" value="'+E(FK.q)+'"><select aria-label="Konu"><option value="">'+T('Tüm konular')+'</option>'+Object.keys(kn).map(function(k){return '<option value="'+E(k)+'"'+(FK.c===k?' selected':'')+'>'+E(T(k))+'</option>'}).join('')+'</select></div><div class="tk-lv">'+['','A0','A1','A2','B1','B2','C1'].map(function(l){return '<button data-lv="'+l+'"'+(FK.lv===l?' class="on"':'')+'>'+(l||T('Hepsi'))+'</button>'}).join('')+'</div><div class="tk-say" role="status"></div><div class="tk-raf"></div>';
 var g=r.querySelector('.tk-raf'),s=r.querySelector('.tk-say');
 function doldur(){var q=low(FK.q.trim()),z=L.filter(function(x){return(!FK.lv||x.lv===FK.lv)&&(!FK.c||x.konu===FK.c)&&(!q||low(x.ad+' '+x.oz+' '+x.konu+' '+T(x.konu)).indexOf(q)>-1)});s.textContent=T('{n} metin',{n:z.length})+' · '+T('{n} tamamlandı',{n:z.filter(function(x){return P.d['K.'+x.id]!=null}).length});
  g.innerHTML=z.map(function(x){return '<button data-kt="'+x.id+'"><span class="kp"><img loading="lazy" decoding="async" alt="" src="kapak/'+x.id+'.webp"><i>'+x.lv+'</i>'+(P.d['K.'+x.id]!=null?tik(1):'')+'</span><b>'+E(x.ad)+'</b><small>'+E(T(x.konu))+' · '+T('{n} satır',{n:x.sat})+'</small></button>'}).join('')||'<p class="tk-yon">'+T('Aramana uyan metin yok.')+'</p>'}
 doldur();r.querySelector('.tk-ara input').addEventListener('input',function(){FK.q=this.value;doldur()});r.querySelector('.tk-ara select').addEventListener('change',function(){FK.c=this.value;doldur()});
 r.querySelector('.tk-lv').addEventListener('click',function(e){var t=e.target.closest('[data-lv]');if(!t)return;FK.lv=t.dataset.lv;[].forEach.call(this.children,function(b){b.classList.toggle('on',b===t)});doldur()})})}
function puntoD(b){punto(b);b.querySelector('[data-o=h]').insertAdjacentHTML('afterend','<button class="tk-dg" data-pt="-1" aria-label="Yazıyı küçült">A−</button><button class="tk-dg" data-pt="1" aria-label="Yazıyı büyüt">A+</button>');b.querySelector('.tk-ses').addEventListener('click',function(e){var t=e.target.closest('[data-pt]');if(t){P.pt=Math.min(3,Math.max(.85,Math.round(((P.pt||1)+t.dataset.pt*.15)*100)/100));yaz();punto(b)}})}
function gorun(q){var k=document.getElementById('tkKart').getBoundingClientRect(),z=q.getBoundingClientRect();if(z.bottom>k.top-8)scrollBy({top:z.bottom-k.top+30,behavior:'smooth'})}
function punto(b){b.style.setProperty('--pt',P.pt||1)}
function kitap(r,v){var ar=P.dil==='ar';return Promise.all([al('kitap/liste'),al('kitap/'+v.id),soz(IX.sozluk)]).then(function(w){var L=w[0],c=w[1].c,o=w[2],n=0,m,ks=[];L.forEach(function(x,i){if(x.id===v.id)n=i});m=L[n];c.forEach(function(x){if(ks.indexOf(x.k)<0)ks.push(x.k)});
 r.innerHTML='<div class="tk-ust"><button class="tk-dg" data-geri>← '+T('Kütüphane')+'</button><span style="flex:1"></span>'+ust('','',0,1).match(/<select[\s\S]*<\/select>/)[0]+'</div><div class="tk-kapak"><img alt="" src="kapak/'+m.id+'.webp"><div><h2>'+E(m.ad)+'</h2><p class="bl"><i>'+m.lv+'</i> '+E(T(m.konu))+' · '+T('{n} kelime',{n:m.kel})+' · '+T('{n} satır',{n:m.sat})+'</p><p>'+E(m.oz)+'</p></div></div><div class="tk-cubuk">'+sekme([['metin','Metin'],['kelime','Kelimeler'],['alis','Alıştırma']],v.t)+'</div><div class="gv"></div>';
 var b=r.querySelector('.gv'),cb=r.querySelector('.tk-cubuk');
 function kl(e){var k=o.bic[low(e)];if(k)kart(e,ad(k),o.an[k],o.kel[k]&&o.kel[k].o);else kart(e,'','','',k===0)}
 if(v.t==='metin'){
  b.innerHTML=c.map(function(x,i){return '<div class="tk-c tk-st s'+ks.indexOf(x.k)%2+'" data-i="'+i+'"><div class="u"><span class="k">'+E(x.k)+'</span><button data-ss="'+i+'" aria-label="Satırı dinle">'+ic('vol')+'</button></div><div class="t" lang="tr">'+sozc(x.t)+'</div>'+(ar?'<div class="a" lang="ar" dir="rtl"'+(v.cv?'':' hidden')+'>'+E(x.ar)+'</div>':'')+'</div>'}).join('')+'<div class="tk-alt"><button class="tk-dg ana" data-bt>'+T(L[n+1]?'Tamamla ve sonrakine geç':'Tamamla')+'</button></div>';
  punto(b);var pl=oynatici(b,c,cb),se=cb.querySelector('.tk-ses'),h=se.querySelector('[data-o=h]');
  h.insertAdjacentHTML('afterend','<button class="tk-dg" data-pt="-1" aria-label="Yazıyı küçült">A−</button><button class="tk-dg" data-pt="1" aria-label="Yazıyı büyüt">A+</button>'+(ar?'<button class="tk-dg'+(v.cv?' on':'')+'" data-cv>'+T('Çeviri')+'</button>':''));
  se.addEventListener('click',function(e){var t=e.target.closest('[data-pt]');if(t){P.pt=Math.min(3,Math.max(.85,Math.round(((P.pt||1)+t.dataset.pt*.15)*100)/100));yaz();punto(b)}t=e.target.closest('[data-cv]');if(t){v.cv=!v.cv;t.classList.toggle('on',v.cv);b.querySelectorAll('.a').forEach(function(x){x.hidden=!v.cv})}});
  b.addEventListener('click',function(e){var q=e.target.closest('w');if(q){if(pl.cal)pl.dur();kl(q.textContent);q.classList.add('on');gorun(q);return}
   q=e.target.closest('[data-ss]');if(q){tek(c[+q.dataset.ss].t,pl.kim[ks.indexOf(c[+q.dataset.ss].k)]);return}
   if(e.target.closest('[data-bt]')){bitti('K.'+m.id);if(L[n+1]){v.id=L[n+1].id;ciz(1)}else geri()}});return}
 if(v.t==='kelime'){var g={},z=[];c.forEach(function(x){(x.t.match(/[A-Za-zÇĞİÖŞÜçğıöşüâîû]+(?:'[a-zçğıöşü]+)?/g)||[]).forEach(function(y){var k=o.bic[low(y)];if(k&&!g[k]){g[k]=1;z.push(k)}})});
  b.innerHTML=yonerge('Kelimeye dokun; sesini dinle, örneğini gör.')+'<div class="tk-kl">'+z.map(function(k){return '<button data-kl="'+E(k)+'"><b lang="tr">'+E(ad(k))+'</b><span'+yon()+'>'+E(o.an[k])+'</span></button>'}).join('')+'</div>';
  b.addEventListener('click',function(e){var t=e.target.closest('[data-kl]');if(t){var k=t.dataset.kl;kart(ad(k),'',o.an[k],o.kel[k].o)}});return}
 /* alistirmalar metnin kendi cumlelerinden kurulur */
 var A=[],kur=[];function bolum(ad2,yr,f){var s=document.createElement('div');b.appendChild(s);function yap(){s.innerHTML='<h3'+yon()+'>'+T(ad2)+'</h3><p class="tk-yon"'+yon()+'>'+T(yr)+'</p>';f(s,yap)}yap()}
 function son(k){return function(){A.push(k);bitti('K.'+m.id+'.a')}}
 var kelm=function(t){return t.split(' ')},uy=[];kar(c).forEach(function(x){var q=kelm(x.t);if(q.length<5||q.length>16)return;var ad3=[];q.forEach(function(y,i){if(i&&/^[a-zçğıöşü]{5,}$/.test(y.replace(/[.,!?;:…]+$/,'')))ad3.push(i)});if(ad3.length)uy.push([x,ad3[Math.floor(Math.random()*ad3.length)]])});
 var hv=uy.map(function(u){return kelm(u[0].t)[u[1]].replace(/[.,!?;:…]+$/,'')});
 bolum('Boşluk doldurma','Uygun kelimeyi seç.',function(s,yap){sorular(s,uy.slice(0,6).map(function(u,i){var d=hv[i],y=kar(hv.filter(function(h,j){return h!==d&&h.slice(-2)!==d.slice(-2)})).filter(function(h,j,a){return a.indexOf(h)===j}).slice(0,2),q=kelm(u[0].t);q[u[1]]=q[u[1]].replace(d,'___');return {s:q.join(' '),c:[d].concat(y),d:0,a:u[0].t}}),0,son('b'),yap)});
 if(ks.length>1)bolum('Kim söyledi?','Cümleyi metinde kim söylüyor?',function(s,yap){sorular(s,kar(c.filter(function(x){return kelm(x.t).length>3})).slice(0,5).map(function(x){return {s:'“'+x.t+'”',c:ks,d:ks.indexOf(x.k)}}),0,son('k'),yap)});
 if(!sesYok())bolum('Dinle ve seç','Dinlediğin cümle hangisi?',function(s,yap){var k=kar(c.filter(function(x){return kelm(x.t).length<15}));sorular(s,k.slice(0,3).map(function(x,i){return {s:'',ses:x.t,c:[x.t,k[(i+3)%k.length].t,k[(i+6)%k.length].t],d:0}}),1,son('d'),yap)});
 var kisa=c.map(function(x){return x.t}).filter(function(t){var q=kelm(t).length;return q>3&&q<9}).sort(function(a,z){return a.length-z.length}).slice(0,8);
 if(kisa.length)bolum('Cümle kurma','Kelimeleri sıraya koyup cümle kur.',function(s){sirala(s,kar(kisa).slice(0,4),son('s'))})})}
/* tema kapaklari: cizgi motifli, resim dosyasi yok */
var MT=['M50 82C50 60 50 40 72 18 78 44 66 62 50 70M50 82C50 66 44 54 30 46 28 62 36 72 50 76','M24 30h36a8 8 0 018 8v16a8 8 0 01-8 8H42L30 72V62h-6zM74 42h4v26h-6v9L62 68H50','M50 32C40 24 28 23 18 26v46c10-3 22-2 32 6 10-8 22-9 32-6V26c-10-3-22-2-32 6zM50 32v46','M20 40c10-10 20-10 30 0s20 10 30 0M20 54c10-10 20-10 30 0s20 10 30 0M20 68c10-10 20-10 30 0s20 10 30 0M50 30a5 5 0 110-10 5 5 0 010 10','M50 18v64M50 18l-14 26a14 14 0 0014 18 14 14 0 0014-18zM34 82h32','M44 22a22 22 0 110 44 22 22 0 010-44zM60 60l20 20','M22 74V54h18v20zM42 74V54h18v20zM62 74V54h18v20zM32 52V32h18v20zM52 52V32h18v20z','M50 80V46M50 46c-16 0-22-10-22-20 14 0 22 8 22 20zM50 56c14 0 24-8 24-20-14 0-24 8-24 20z','M38 72V28l36-8v42M38 72a9 7 0 11-18 0 9 7 0 0118 0zM74 62a9 7 0 11-18 0 9 7 0 0118 0z','M16 50h12l7-22 12 46 10-34 7 18h20','M50 20a30 30 0 110 60 30 30 0 010-60zM50 32v18l13 9','M50 80V52M50 52L30 34M50 52l20-18M50 62l-14-8M50 62l14-8M30 34a7 7 0 110-14 7 7 0 010 14zM70 34a7 7 0 110-14 7 7 0 010 14z','M22 44v14h12l24 16V28L34 44zM68 40c5 6 5 16 0 22M75 32c10 12 10 26 0 38','M18 70l20-34 14 22 10-14 20 26zM68 32a6 6 0 110-12 6 6 0 010 12','M34 80c0-12 6-14 6-24M58 80c0-12 6-14 6-24M36 48a5 8 0 110-16 5 8 0 010 16zM62 40a5 8 0 110-16 5 8 0 010 16','M32 20h36v44a18 18 0 01-36 0zM42 38h2M56 38h2M42 56c5 6 11 6 16 0','M20 78c20 0 10-22 30-22s10-24 30-32M74 18l8 6-7 8','M50 26v50M26 34h48M26 34l-9 22h18zM74 34l-9 22h18zM38 78h24','M50 22v56M22 50h56M50 50m-28 0a28 28 0 1056 0 28 28 0 10-56 0','M50 18l9 20 22 2-17 15 5 22-19-12-19 12 5-22-17-15 22-2z'];
var RN={hazirlik:['#0f5a5e','#1a2f4a'],'9':['#7a3b1e','#3a1a24'],'10':['#23507c','#1b2145'],'11':['#2f6a45','#14302f'],'12':['#7b5a1c','#33231a']};
function kapakS(k,n){var c=RN[k],x=IX.siniflar.map(function(z){return z.k}).indexOf(k)*4+n;return '<svg class="tk-kps" viewBox="0 0 160 100" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><defs><linearGradient id="g'+x+'" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="'+c[0]+'"/><stop offset="1" stop-color="'+c[1]+'"/></linearGradient></defs><rect width="160" height="100" fill="url(#g'+x+')"/><g fill="none" stroke="#f1d798" opacity=".2"><circle cx="80" cy="50" r="46"/><circle cx="80" cy="50" r="60"/><circle cx="80" cy="50" r="76"/></g><path transform="translate(30)" d="'+MT[x]+'" fill="none" stroke="#f1d798" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/></svg>'}
/* Edebiyat rafi: Okuma Kutuphanesi ile ayni duzen */
var FE={b:'tema',s:'',q:'',y:0};
function snA(k){return k==='hazirlik'?'Hazırlık':k+'.'}
function edRaf(r){r.innerHTML=ust(FE.b==='tema'?'Edebiyat':'Edebiyat Metinleri','Türkiye Yüzyılı Maarif Modeli')+'<div class="tk-sek" role="tablist">'+[['tema','Temalar'],['met','Metinler']].map(function(x){return '<button role="tab" data-eb="'+x[0]+'" aria-selected="'+(FE.b===x[0])+'"'+(FE.b===x[0]?' class="on"':'')+'>'+x[1]+'</button>'}).join('')+'</div><div class="tk-ara"><input type="search" placeholder="Tema veya metin ara…" aria-label="Tema veya metin ara" value="'+E(FE.q)+'"></div><div class="tk-lv">'+[''].concat(IX.siniflar.map(function(z){return z.k})).map(function(k){return '<button data-lv="'+k+'"'+(FE.s===k?' class="on"':'')+'>'+(k?snA(k):'Hepsi')+'</button>'}).join('')+'</div><div class="tk-say" role="status"></div><div class="tk-raf"></div><div class="tk-alt"><button class="tk-dg" data-kay>Kaynakça</button></div>';
 var g=r.querySelector('.tk-raf'),s=r.querySelector('.tk-say');
 function doldur(){var q=low(FE.q.trim()),z=[],h='';
  if(FE.b==='tema'){IX.siniflar.forEach(function(x){if(FE.s&&x.k!==FE.s)return;x.temalar.forEach(function(t,n){if(q&&low(t.ad+' '+t.okuma+' '+t.kavram.join(' ')).indexOf(q)<0)return;var y=tmY(x,n);z.push(1);h+='<button data-tk="'+x.k+'" data-tm="'+n+'"><span class="kp">'+kapakS(x.k,n)+'<i>'+snA(x.k)+(x.k==='hazirlik'?'':' sınıf')+'</i>'+(y===100?tik(1):'')+'</span><b>'+(n+1)+'. '+E(t.ad)+'</b><small>'+(t.hazir?(y?'%'+y+' tamamlandı':E(t.okuma)):'Hazırlanıyor')+'</small>'+(t.hazir&&y?cub(y):'')+'</button>'})});s.textContent=z.length+' tema'}
  else{IX.metinler.forEach(function(m){if(FE.s&&m[0]!==FE.s||q&&low(m[3]+' '+m[4]).indexOf(q)<0)return;var y=P.d[m[0]+'-'+(m[1]+1)+'.m'+m[2]]!=null;z.push(1);h+='<button data-tk="'+m[0]+'" data-tm="'+m[1]+'" data-em="'+m[2]+'"><span class="kp">'+kapakS(m[0],m[1])+'<i>'+snA(m[0])+(m[0]==='hazirlik'?'':' sınıf')+'</i>'+(y?tik(1):'')+'</span><b>'+E(m[3])+'</b><small>'+(m[5]==='dinleme'?'Dinleme · ':'Okuma · ')+E(m[4])+'</small></button>'});s.textContent=z.length+' metin'}
  g.innerHTML=h||'<p class="tk-yon">'+(q?'Aramana uyan sonuç yok.':'Bu sınıfın metinleri hazırlanıyor.')+'</p>'}
 doldur();r.querySelector('.tk-ara input').addEventListener('input',function(){FE.q=this.value;doldur()});
 r.querySelector('.tk-lv').addEventListener('click',function(e){var t=e.target.closest('[data-lv]');if(!t)return;FE.s=t.dataset.lv;[].forEach.call(this.children,function(b){b.classList.toggle('on',b===t)});doldur()})}
function edUst(z,t,n){return '<div class="tk-ust"><button class="tk-dg" data-geri>← Edebiyat</button></div><div class="tk-kapak"><span class="kp">'+kapakS(z.k,n)+'</span><div><h2>'+E(t.ad)+'</h2><p class="bl"><i>'+E(z.ad)+'</i> '+(n+1)+'. tema'+(t.hazir&&tmY(z,n)?' · %'+tmY(z,n)+' tamamlandı':'')+'</p><p>'+E(t.kavram.slice(0,6).join(' · '))+'</p></div></div>'}
G.edebiyat=function(r,v){
 if(v.s==='kaynak')return kaynak(r);
 if(v.s==='ev')return edRaf(r);
 var z=IX.siniflar.filter(function(x){return x.k===v.k})[0],t=z.temalar[v.n],K=tmK(z,v.n);
 if(!t.hazir){r.innerHTML=edUst(z,t,v.n)+'<p class="tk-yon">Bu temanın dersleri hazırlanıyor. Öğretim programına göre temada şunlar işlenir:</p><div class="tk-tb"><table>'+[['Okuma',t.okuma],['Dinleme / İzleme',t.dinleme],['Konuşma',t.konusma],['Yazma',t.yazma],['Anahtar kavramlar',t.kavram.join(', ')]].map(function(x){return '<tr><th scope="row">'+x[0]+'</th><td>'+E(x[1])+'</td></tr>'}).join('')+'</table></div>';return}
 return Promise.all([al('edebiyat/'+K),al('edebiyat/sozluk')]).then(function(w){var d=w[0],SZ=w[1];
  r.innerHTML=edUst(z,t,v.n)+'<div class="tk-cubuk">'+sekme(BL,v.t)+'</div><div class="gv"></div>';var b=r.querySelector('.gv'),ix=0;BL.forEach(function(x,i){if(x[0]===v.t)ix=i});
  function ileri(ad2){var q=document.createElement('div');q.className='tk-alt';q.innerHTML='<button class="tk-dg ana">'+(BL[ix+1]?ad2+BL[ix+1][1]:'Temayı bitir')+'</button>';q.firstChild.onclick=function(){if(v.t==='konu'||v.t==='acik')bitti(K+'.'+v.t);if(BL[ix+1]){v.t=BL[ix+1][0];v.m=null;ciz(1)}else geri()};b.appendChild(q)}
  if(v.t==='konu'){b.innerHTML='<div class="tk-konu">'+d.konu.map(function(s){return '<h3>'+E(s.b)+'</h3>'+s.i.map(function(x){return x.p?'<p>'+E(x.p)+'</p>':x.liste?'<ul>'+x.liste.map(function(l){return '<li>'+E(l)+'</li>'}).join('')+'</ul>':'<div class="tk-tb"><table>'+x.tablo.map(function(q,i){return '<tr>'+q.map(function(h){return i?'<td>'+E(h)+'</td>':'<th scope="col">'+E(h)+'</th>'}).join('')+'</tr>'}).join('')+'</table></div>'}).join('')}).join('')+'<h3>Anahtar kavramlar</h3><div class="tk-kv">'+d.kavram.map(function(x){return '<div><b>'+E(x[0])+'</b>'+E(x[1])+'</div>'}).join('')+'</div></div>';ileri('Devam: ');return}
  if(v.t==='metin'){
   if(v.m==null){b.innerHTML='<div class="tk-liste">'+d.metin.map(function(m,i){return '<button class="tk-kart tk-satir" data-em="'+i+'"><span><b>'+E(m.ad)+'</b><small>'+(m.tur==='dinleme'?'Dinleme · ':'Okuma · ')+E(m.cins)+'</small></span>'+tik(P.d[K+'.m'+i]!=null)+'</button>'}).join('')+'</div>';ileri('Devam: ');return}
   var m=d.metin[v.m],di=m.tur==='dinleme',ks=[];m.c.forEach(function(c){if(c.t&&ks.indexOf(c.k)<0)ks.push(c.k)});var cok=ks.length>1,bilinen=function(x){return SZ[x]};
   b.innerHTML='<div class="tk-mb"><button class="tk-dg" data-ml>← Metinler</button><h3>'+E(m.ad)+'<small>'+(di?'Dinleme · ':'Okuma · ')+E(m.cins)+'</small></h3></div><div class="oy"></div>'+(di?'<div class="tk-alt" style="margin:0 0 12px"><button class="tk-dg" data-mg>Metni göster</button></div><div class="tk-met tk-gizli">Önce dinle, sonra metni göster.</div>':'')+'<div class="tk-met duz'+(m.siir?' siir':' krt')+'">'+m.c.map(function(c,i){return c.t?'<div class="tk-c'+(m.siir?'':' tk-st s'+(cok?ks.indexOf(c.k)%2:0))+'" data-i="'+i+'">'+(m.siir?'':'<div class="u"><span class="k">'+(cok&&c.k?E(c.k):'')+'</span><button data-ss="'+i+'" aria-label="Paragrafı dinle">'+ic('vol')+'</button></div>')+'<div class="t" lang="tr">'+sozc(c.t,bilinen)+'</div></div>':m.siir?'<div class="bos"></div>':''}).join('')+'</div><details><summary>Metin tahlili</summary><div><dl>'+m.tahlil.map(function(x){return '<dt>'+E(x[0])+'</dt><dd>'+E(x[1])+'</dd>'}).join('')+'</dl></div></details><div class="tk-alt"><button class="tk-dg ana" data-bt>'+(d.metin[v.m+1]?'Tamamla ve sonrakine geç':'Tamamla')+'</button></div>';
   var pl=oynatici(b,m.c,b.querySelector('.oy'));puntoD(b);
   b.addEventListener('click',function(e){var q=e.target.closest('w');if(q){if(pl.cal)pl.dur();var x=SZ[low(q.textContent)];kart(q.textContent,x[0],x[1],'');q.classList.add('on');gorun(q);return}q=e.target.closest('[data-ss]');if(q)tek(m.c[+q.dataset.ss].t,pl.kim[ks.indexOf(m.c[+q.dataset.ss].k)]);else if(e.target.closest('[data-ml]')){v.m=null;v.ac=false;ciz(1)}});
   if(di){var gz=b.querySelector('.tk-gizli'),mt=b.querySelector('.tk-met.duz'),mg=b.querySelector('[data-mg]'),ac=function(x){v.ac=x;gz.hidden=x;mt.hidden=!x;mg.textContent=x?'Metni gizle':'Metni göster'};ac(!!v.ac);pl.metin=function(){ac(true)};mg.onclick=function(){ac(!v.ac)}}
   b.querySelector('[data-bt]').onclick=function(){bitti(K+'.m'+v.m);if(d.metin.every(function(_,i){return P.d[K+'.m'+i]!=null}))bitti(K+'.metin');if(d.metin[v.m+1]){v.m++;v.ac=false}else v.m=null;ciz(1)};return}
  if(v.t==='alis'){var A=[['esle','Eşleştirme'],['bosluk','Boşluk doldurma'],['dy','Doğru / Yanlış']];
   A.forEach(function(x){var s=document.createElement('div');b.appendChild(s);function kur(){s.innerHTML='<h3>'+x[1]+'</h3>';function son(y){bitti(K+'.a.'+x[0],y);if(A.every(function(q){return P.d[K+'.a.'+q[0]]!=null}))bitti(K+'.alis')}
    if(x[0]==='esle')esle(s,d.esle,0,son,kur);if(x[0]==='bosluk')sorular(s,kar(d.bosluk),0,son,kur);if(x[0]==='dy')sorular(s,dyList(kar(d.dogruYanlis)),0,son,kur)}kur()});ileri('Devam: ');return}
  if(v.t==='test'){sorular(b,kar(d.test),1,function(y){bitti(K+'.test',y)},ciz);ileri('Devam: ');return}
  d.acik.forEach(function(x,i){var yk=K+'.'+i,q=P.y[yk]||{t:'',z:[]},s=document.createElement('div');s.className='tk-s';
   s.innerHTML='<p>'+(i+1)+'. '+E(x.s)+'</p><textarea aria-label="Yanıtın" maxlength="4000" placeholder="Yanıtını buraya yaz">'+E(q.t)+'</textarea><details><summary>Örnek yanıt çerçevesi</summary><div>'+E(x.o)+'</div></details><div class="tk-oz"><b>Kendini değerlendir</b>'+x.z.map(function(z,n){return '<label><input type="checkbox" data-z="'+n+'"'+(q.z.indexOf(n)>-1?' checked':'')+'><span>'+E(z)+'</span></label>'}).join('')+'</div>';
   function kaydet(){P.y[yk]={t:s.querySelector('textarea').value,z:[].slice.call(s.querySelectorAll('[data-z]:checked')).map(function(c){return +c.dataset.z})};yaz()}s.addEventListener('change',kaydet);var zm;s.querySelector('textarea').addEventListener('input',function(){clearTimeout(zm);zm=setTimeout(kaydet,900)});b.appendChild(s)});ileri('')})};
function kaynak(r){r.innerHTML=ust(T('Kaynakça'),null,1)+'<div class="tk-liste tk-kn">'+IX.kaynakca.map(function(k){return '<div class="tk-kart"><b>'+E(k.ad)+'</b><small>'+E(k.kurum)+'</small><p>'+E(k.not)+'</p><a href="'+E(k.adres)+'" target="_blank" rel="noopener">'+E(k.adres.replace('https://','').split('/')[0])+'</a></div>'}).join('')+'<p class="tk-yon">'+E(IX.not)+'</p></div>'}
/* ---- cizim ve gezinme ---- */
var SY2=null,NO=0;
function kok(p){var pg=document.getElementById('page-'+p),r=pg.querySelector('.tk');if(!r){pg.innerHTML='<div class="tk"></div>';r=pg.firstChild;bagla(r,p)}return r}
function ciz(yukari){var p=SY2,no=++NO;if(!p)return;sus();kapat();var r=kok(p),tb=document.querySelector('.topbar');if(tb&&/sticky|fixed/.test(getComputedStyle(tb).position))r.style.setProperty('--tkt',tb.offsetHeight+'px');
 var e=document.createElement('div'),q;
 (IX?Promise.resolve():al('index').then(function(x){IX=x})).then(function(){return p==='turkce'?al('dil/'+P.dil+'/arayuz').then(function(x){UI=x}):0}).then(function(){if(no!==NO)return;q=G[p](e,V[p]);return q}).then(function(){if(no!==NO)return;r.innerHTML='';while(e.firstChild)r.appendChild(e.firstChild);var on=r.querySelector('.tk-sek .on');if(on)on.parentNode.scrollLeft=on.offsetLeft-on.parentNode.offsetLeft-40;if(yukari!=null)window.scrollTo(0,yukari===1?0:yukari)}).catch(function(x){if(no!==NO)return;if(window.console)console.warn(x);r.innerHTML='<p>Dersler yüklenemedi. İnternet bağlantını kontrol et.</p><div class="tk-alt"><button class="tk-dg" data-yn>Yeniden dene</button></div>'})}
function geri(){if(proKapa()||kapat())return true;var v=V[SY2];if(!v||v.s==='ev')return false;
 if(SY2==='edebiyat'&&v.t==='metin'&&v.m!=null&&!v.rf)v.m=null;else{V[SY2]={s:'ev'};if(v.s==='kit'||v.s==='tm'){ciz(v.s==='kit'?FK.y:FE.y);return true}}
 ciz(1);return true}
function bagla(r,p){
 r.addEventListener('change',function(e){if(e.target.classList.contains('tk-dil')){P.dil=e.target.value;yaz();ciz()}});
 r.addEventListener('click',function(e){var t=e.target.closest('button');if(!t)return;var v=V[p],d=t.dataset;
  if('geri' in d)return geri();if('yn' in d)return ciz();if('kay' in d){V[p]={s:'kaynak'};return ciz(1)}
  if(d.bol){FK.b=d.bol;return ciz()}
  if(d.dk){V[p]={s:'dk',n:+d.dk};return ciz(1)}
  if(d.kt){FK.y=window.scrollY;V[p]={s:'kit',id:+d.kt,t:'metin'};return ciz(1)}
  if(d.sek){v.t=d.sek;v.a=null;v.m=null;v.ac=false;var cu=r.querySelector('.tk-cubuk');return ciz(cu?Math.min(window.scrollY,cu.offsetTop+r.offsetTop-70):1)}
  if(d.eb){FE.b=d.eb;return ciz()}
  if(d.tm){FE.y=window.scrollY;V[p]={s:'tm',k:d.tk,n:+d.tm,t:d.em?'metin':'konu',m:d.em?+d.em:null,rf:!!d.em};return ciz(1)}
  if(d.em){v.m=+d.em;v.ac=false;return ciz(1)}})}
document.addEventListener('keydown',function(e){if(e.key==='Escape'&&!proKapa())kapat()});
document.addEventListener('visibilitychange',function(){if(document.hidden&&OK)OK.dur()});
window.eaTurkce={ac:function(p){if(SY2===p)return;SY2=p;yukle();ciz()},kapan:function(){if(!SY2)return;sus();kapat();proKapa();NO++;SY2=null},geri:geri,bas:function(p){V[p]={s:'ev'};if(SY2===p)ciz(1)}};
})();
