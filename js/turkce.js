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
function sesYok(){return !SY||(sesler().length>0&&!trses().length)}
if(SY)sesler();
function soyle(t,o){o=o||{};var u=new SpeechSynthesisUtterance(t),v=trses();u.lang='tr-TR';u.rate=o.hiz||.85;if(v.length)u.voice=v[(o.n||0)%v.length];if(o.n&&v.length<2)u.pitch=1.25;u.onend=function(){if(o.son)o.son()};u.onerror=function(){if(o.hata)o.hata()};window.__tkU=u;SY.speak(u)}
function sus(){if(OK){OK.cal=0;OK.no++;OK=null}try{if(SY)SY.cancel()}catch(e){}}
function tek(t){if(sesYok()){if(window.toast)toast(T('Bu cihazda Türkçe ses yüklü değil. Metni okuyarak devam edebilirsin.'));return}var o=OK;if(o)o.dur();try{SY.cancel()}catch(e){}soyle(t)}
function bol(t){return (t.match(/[^.!?…]+[.!?…”"’)]*\s*/g)||[t]).map(function(x){return x.trim()}).filter(function(x){return /[^\W_]|[çğıöşüÇĞİÖŞÜ]/.test(x)})}
function oynatici(kok,cs,yeri){
 var kisi=[],q=[],yer=0,hiz=.85,o={cal:0,no:0};
 cs.forEach(function(c,i){if(!c.t)return;var k=c.k?kisi.indexOf(c.k):0;if(k<0){kisi.push(c.k);k=kisi.length-1}bol(c.t.replace(/^\s*[—–-]\s*/,'').replace(/\([^)]*\)/g,' ')).forEach(function(t){q.push({i:i,t:t,n:k})})});
 var b=document.createElement('div');b.className='tk-ses';
 b.innerHTML='<button class="tk-dg ana" data-o="c" aria-label="Dinle">'+CAL+'<span>'+T('Dinle')+'</span></button><button class="tk-dg" data-o="g" aria-label="Önceki cümle">'+GERI+'</button><button class="tk-dg" data-o="i" aria-label="Sonraki cümle"><span style="display:grid;transform:scaleX(-1)">'+GERI+'</span></button><button class="tk-dg" data-o="h" aria-label="Okuma hızı">'+T('Normal')+'</button>'+cub(0)+'<div class="tk-uy" hidden></div>';
 if(yeri)yeri.appendChild(b);else kok.insertBefore(b,kok.firstChild);
 var bc=b.querySelector('[data-o=c]'),cb=b.querySelector('.tk-cb i'),uy=b.querySelector('.tk-uy');
 function ciz(){bc.innerHTML=(o.cal?DUR:CAL)+'<span>'+T(o.cal?'Durdur':'Dinle')+'</span>';bc.setAttribute('aria-label',o.cal?'Durdur':'Dinle');cb.style.width=Math.round((o.cal||yer?yer+(o.cal?1:0):0)/q.length*100)+'%';
  kok.querySelectorAll('.tk-c.ok').forEach(function(x){x.classList.remove('ok')});if(o.cal){var s=kok.querySelector('.tk-c[data-i="'+q[yer].i+'"]');if(s){s.classList.add('ok');var r=s.getBoundingClientRect();if(r.bottom>innerHeight-90||r.top<80)s.scrollIntoView({block:'center',behavior:'smooth'})}}}
 function git(){var no=++o.no;try{SY.cancel()}catch(e){}ciz();soyle(q[yer].t,{hiz:hiz,n:q[yer].n,son:function(){if(no!==o.no||!o.cal)return;if(yer<q.length-1){yer++;git()}else{o.cal=0;yer=0;ciz();cb.style.width='100%'}},hata:function(){if(no!==o.no||!o.cal)return;o.dur();uy.hidden=false;uy.textContent=T('Ses çalınamadı. Metni okuyarak devam edebilirsin.');if(o.metin)o.metin()}})}
 o.dur=function(){o.cal=0;o.no++;try{SY&&SY.cancel()}catch(e){}ciz()};
 b.addEventListener('click',function(e){var t=e.target.closest('[data-o]');if(!t)return;var k=t.dataset.o;
  if(k==='h'){hiz=hiz===.85?.6:hiz===.6?1.05:.85;t.textContent=T(hiz===.6?'Yavaş':hiz===.85?'Normal':'Hızlı');if(o.cal)git();return}
  if(sesYok()){uy.hidden=false;uy.textContent=T('Bu cihazda Türkçe ses yüklü değil. Metni okuyarak devam edebilirsin.');if(o.metin)o.metin();return}
  uy.hidden=true;OK=o;
  if(k==='c'){if(o.cal)o.dur();else{o.cal=1;git()}return}
  yer=Math.max(0,Math.min(q.length-1,yer+(k==='g'?-1:1)));if(o.cal)git();else{o.cal=1;git()}});
 return o}
/* ---- kelime karti ---- */
function kapat(){var k=document.getElementById('tkKart');if(!k)return false;k.remove();document.documentElement.classList.remove('tk-ac');document.querySelectorAll('.tk w.on').forEach(function(x){x.classList.remove('on')});return true}
function kart(goster,kok,anlam,ornek,kisi){kapat();var u=dil().ui,k=document.createElement('div');k.id='tkKart';k.setAttribute('role','dialog');k.setAttribute('aria-label','Kelime anlamı');
 k.innerHTML='<div class="b"><b lang="tr">'+E(goster)+'</b><button data-ks aria-label="Dinle">'+ic('vol')+'</button><button data-kk aria-label="Kapat">'+ic('x')+'</button></div>'+
 (kok&&low(kok)!==low(goster)?'<small>'+T('Yalın hâli')+': <b lang="tr">'+E(kok)+'</b></small>':'')+'<div class="an"'+yon()+'>'+E(kisi?u.kisi:anlam)+'</div>'+
 (ornek?'<div class="or"><small>'+T('Örnek')+'</small><div lang="tr">'+E(ornek)+'</div></div>':'');
 k.addEventListener('click',function(e){if(e.target.closest('[data-kk]'))kapat();else if(e.target.closest('[data-ks]'))tek(goster)});
 document.body.appendChild(k);document.documentElement.classList.add('tk-ac')}
/* ---- seviye verisi ---- */
function sev(k){var f=k.toLowerCase();return al('seviye/'+f).then(function(s){return soz(s.sozluk).then(function(o){o.s=s;return o})})}
function soz(l){return Promise.all(l.map(function(x){return al('sozluk/'+x)}).concat(l.map(function(x){return al('dil/'+P.dil+'/'+x)}))).then(function(r){
 var n=l.length,o={kel:{},bic:{},an:{},cum:r[2*n-1].cumle};for(var i=0;i<n;i++){Object.assign(o.kel,r[i].kelime);Object.assign(o.bic,r[i].bicim);Object.assign(o.an,r[n+i].kelime)}return o})}
function sozc(t,o){return E(t).replace(/([A-Za-zÇĞİÖŞÜçğıöşüâîû]+(?:&#39;[A-Za-zçğıöşü]+)?)/g,function(m,a,i,s){if(/&[#a-z0-9]*$/.test(s.slice(Math.max(0,i-5),i))&&/^(amp|lt|gt|quot)$/.test(m))return m;return o&&!o.bic[low(m.replace(/&#39;/g,"'"))]?m:'<w>'+m+'</w>'})}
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
var ALT=['kelime','bosluk','dy','sirala','esle','test'];
function svY(z){if(!z.hazir)return 0;var L=z.metin.concat(ALT);return Math.round(L.filter(function(x){return P.d[z.k+'.'+x]!=null}).length/L.length*100)}
var BL=[['konu','Konu'],['metin','Metin'],['alis','Alıştırma'],['test','Test'],['acik','Açık Uçlu']];
function tmK(z,n){return z.k+'-'+(n+1)}
function tmY(z,n){return z.temalar[n].hazir?Math.round(BL.filter(function(b){return P.d[tmK(z,n)+'.'+b[0]]!=null}).length/5*100):0}
function snY(z){return Math.round(z.temalar.reduce(function(a,_,n){return a+tmY(z,n)},0)/z.temalar.length)}
/* ---- gorunumler ---- */
var G={};
G.turkce=function(r,v){
 if(v.s==='kaynak')return kaynak(r);
 if(v.s==='kit')return kitap(r,v);
 if(v.s==='dk')return konu(r,v);
 if(v.s==='ev'&&FK.b==='dk')return yol(r);
 if(v.s==='ev'&&FK.b==='kit')return raf(r);
 if(v.s==='ev'){r.innerHTML=bas(1)+'<div class="tk-sv">'+IX.seviyeler.map(function(z){var y=svY(z);return '<button class="tk-kart" data-sv="'+z.k+'"'+(z.hazir?'':' disabled')+'><span class="bk">'+z.k+'</span><b>'+E(T(z.ad))+'</b><small>'+(z.hazir?(y?T('%{n} tamamlandı',{n:y}):T('4 okuma, 2 dinleme')):T('Hazırlanıyor'))+'</small>'+(z.hazir?cub(y):'')+'</button>'}).join('')+'</div><div class="tk-alt"><button class="tk-dg" data-kay>'+T('Kaynakça')+'</button></div>';return}
 return sev(v.k).then(function(o){
  if(v.s==='metin')return metinT(r,v,o);
  var S=[['okuma','Okuma'],['dinleme','Dinleme'],['kelime','Kelimeler'],['alis','Alıştırma'],['test','Test']],b;
  r.innerHTML=ust(T('{n} Türkçe',{n:v.k}),null,1,1)+sekme(S,v.t)+'<div class="gv"></div>';b=r.querySelector('.gv');
  if(v.t==='okuma'||v.t==='dinleme'){b.innerHTML='<div class="tk-liste">'+o.s[v.t].map(function(m){return '<button class="tk-kart tk-satir" data-mt="'+m.id+'"><span><b>'+E(m.ad)+'</b><small>'+E(m.c.slice(0,2).map(function(c){return c.t}).join(' '))+'</small></span>'+tik(P.d[v.k+'.'+m.id]!=null)+'</button>'}).join('')+'</div>';return}
  if(v.t==='kelime'){bitti(v.k+'.kelime');b.innerHTML=yonerge('Kelimeye dokun; sesini dinle, örneğini gör.')+o.s.konu.map(function(g){return '<h3>'+E(T(g.ad))+'</h3><div class="tk-kl">'+g.k.map(function(k){return '<button data-kl="'+E(k)+'"><b lang="tr">'+E(ad(k))+'</b><span'+yon()+'>'+E(o.an[k])+'</span></button>'}).join('')+'</div>'}).join('');
   b.addEventListener('click',function(e){var t=e.target.closest('[data-kl]');if(t){var k=t.dataset.kl;kart(ad(k),'',o.an[k],o.kel[k].o)}});return}
  if(v.t==='test'){b.innerHTML=yonerge('Doğru cevabı seç.');sorular(b,kar(o.s.test),0,function(y){bitti(v.k+'.test',y)},ciz);return}
  var A=[['bosluk','Boşluk doldurma'],['dy','Doğru / Yanlış'],['sirala','Cümle kurma'],['esle','Eşleştirme']];
  if(!v.a){b.innerHTML='<div class="tk-liste">'+A.map(function(x){return '<button class="tk-kart tk-satir" data-al="'+x[0]+'"><span><b>'+T(x[1])+'</b></span>'+tik(P.d[v.k+'.'+x[0]]!=null)+'</button>'}).join('')+'</div>';return}
  var K=v.k+'.'+v.a,a=o.s.alistirma;
  if(v.a==='bosluk'){b.innerHTML=yonerge('Uygun kelimeyi seç.');sorular(b,kar(a.bosluk),0,function(y){bitti(K,y)},ciz)}
  if(v.a==='dy'){b.innerHTML=yonerge('Metinlere göre doğru mu, yanlış mı?');sorular(b,dyList(kar(a.dogruYanlis)),0,function(y){bitti(K,y)},ciz)}
  if(v.a==='sirala'){b.innerHTML=yonerge('Kelimeleri sıraya koyup cümle kur.');sirala(b,a.sirala,function(){bitti(K)})}
  if(v.a==='esle'){b.innerHTML=yonerge('Kelimeyi anlamıyla eşleştir.');var ks=[];o.s.konu.forEach(function(g){ks=ks.concat(g.k)});var L=[],gor={};kar(ks).forEach(function(k){if(L.length<6&&!gor[o.an[k]]){gor[o.an[k]]=1;L.push([ad(k),o.an[k]])}});esle(b,L,1,function(){bitti(K)},ciz)}
 })};
/* ---- okuma kutuphanesi: Arapca kutuphanedeki 92 metnin Turkcesi (araclar/turkce_kitap.py) ---- */
var FK={b:'kit',lv:'',q:'',c:'',y:0};
var BB=[['kit','Kütüphane','Türkçe Okuma Kütüphanesi'],['ders','Dersler','Türkçe Seviye Dersleri'],['dk','Dil Kuralları','Dil Kuralları']];
function bas(){return ust(T(BB.filter(function(x){return x[0]===FK.b})[0][2]),null,0,1)+'<div class="tk-sek" role="tablist">'+BB.map(function(x){return '<button role="tab" data-bol="'+x[0]+'" aria-selected="'+(FK.b===x[0])+'"'+(FK.b===x[0]?' class="on"':'')+'>'+T(x[1])+'</button>'}).join('')+'</div>'}
/* ---- dil kurallari: siralı konular; her konu %60 ile sonrakini acar, gunde bir konu onerilir ---- */
function gun(){var d=new Date();return d.getFullYear()+'-'+(d.getMonth()+1)+'-'+d.getDate()}
function kural(){return Promise.all(IX.kural.map(function(k){return Promise.all([al('kural/'+k),al('dil/'+P.dil+'/kural-'+k)])})).then(function(r){var o=[];r.forEach(function(x,i){x[0].forEach(function(k,n){o.push({k:'R.'+IX.kural[i]+'.'+n,lv:IX.kural[i].toUpperCase(),d:k,c:x[1][n]})})});return o})}
function gec(x){return P.d[x.k]!=null&&P.d[x.k]>=60}
function yol(r){return kural().then(function(L){var n=0;while(n<L.length&&gec(L[n]))n++;var x=L[n],bt=P.g===gun(),lv='';
 r.innerHTML=bas()+'<div class="tk-gun"'+yon()+'>'+(x?'<small>'+T(bt?'Bugünkü konu tamam. Yarının konusu hazır:':'Bugünün konusu')+'</small><b>'+E(x.c.ad)+'</b><span lang="tr">'+E(x.d.ad)+'</span><button class="tk-dg'+(bt?'':' ana')+'" data-dk="'+n+'">'+T(n?'Devam et':'Başla')+'</button>':'<b>'+T('Bütün konuları tamamladın.')+'</b>')+cub(Math.round(n/L.length*100))+'</div><ol class="tk-yol">'+L.map(function(x,i){var b='';if(x.lv!==lv){lv=x.lv;b='<li class="lv">'+lv+'</li>'}return b+'<li><button data-dk="'+i+'"'+(i>n?' disabled title="'+T('Önce önceki konuyu tamamla.')+'"':'')+' class="'+(i<n?'ok':i===n?'su':'')+'"><i>'+(i<n?'✓':i+1)+'</i><span><b'+yon()+'>'+E(x.c.ad)+'</b><small lang="tr">'+E(x.d.ad)+'</small></span></button></li>'}).join('')+'</ol>'})}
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
function punto(b){b.style.setProperty('--pt',P.pt||1)}
function kitap(r,v){var ar=P.dil==='ar';return Promise.all([al('kitap/liste'),al('kitap/'+v.id),soz(IX.sozluk)]).then(function(w){var L=w[0],c=w[1].c,o=w[2],n=0,m,ks=[];L.forEach(function(x,i){if(x.id===v.id)n=i});m=L[n];c.forEach(function(x){if(ks.indexOf(x.k)<0)ks.push(x.k)});
 r.innerHTML='<div class="tk-ust"><button class="tk-dg" data-geri>← '+T('Kütüphane')+'</button><span style="flex:1"></span>'+ust('','',0,1).match(/<select[\s\S]*<\/select>/)[0]+'</div><div class="tk-kapak"><img alt="" src="kapak/'+m.id+'.webp"><div><h2>'+E(m.ad)+'</h2><p class="bl"><i>'+m.lv+'</i> '+E(T(m.konu))+' · '+T('{n} kelime',{n:m.kel})+' · '+T('{n} satır',{n:m.sat})+'</p><p>'+E(m.oz)+'</p></div></div><div class="tk-cubuk">'+sekme([['metin','Metin'],['kelime','Kelimeler'],['alis','Alıştırma']],v.t)+'</div><div class="gv"></div>';
 var b=r.querySelector('.gv'),cb=r.querySelector('.tk-cubuk');
 function kl(e,at){var k=o.bic[low(e)];kart(e,ad(k),o.an[k],o.kel[k]&&o.kel[k].o)}
 if(v.t==='metin'){
  b.innerHTML=c.map(function(x,i){return '<div class="tk-c tk-st s'+ks.indexOf(x.k)%2+'" data-i="'+i+'"><div class="u"><span class="k">'+E(x.k)+'</span><button data-ss="'+i+'" aria-label="Satırı dinle">'+ic('vol')+'</button></div><div class="t" lang="tr">'+sozc(x.t,o)+'</div>'+(ar?'<div class="a" lang="ar" dir="rtl"'+(v.cv?'':' hidden')+'>'+E(x.ar)+'</div>':'')+'</div>'}).join('')+'<div class="tk-alt"><button class="tk-dg ana" data-bt>'+T(L[n+1]?'Tamamla ve sonrakine geç':'Tamamla')+'</button></div>';
  punto(b);var pl=oynatici(b,c,cb),se=cb.querySelector('.tk-ses'),h=se.querySelector('[data-o=h]');
  h.insertAdjacentHTML('afterend','<button class="tk-dg" data-pt="-1" aria-label="Yazıyı küçült">A−</button><button class="tk-dg" data-pt="1" aria-label="Yazıyı büyüt">A+</button>'+(ar?'<button class="tk-dg'+(v.cv?' on':'')+'" data-cv>'+T('Çeviri')+'</button>':''));
  se.addEventListener('click',function(e){var t=e.target.closest('[data-pt]');if(t){P.pt=Math.min(3,Math.max(.85,Math.round(((P.pt||1)+t.dataset.pt*.15)*100)/100));yaz();punto(b)}t=e.target.closest('[data-cv]');if(t){v.cv=!v.cv;t.classList.toggle('on',v.cv);b.querySelectorAll('.a').forEach(function(x){x.hidden=!v.cv})}});
  b.addEventListener('click',function(e){var q=e.target.closest('w');if(q){if(pl.cal)pl.dur();kl(q.textContent);q.classList.add('on');var k=document.getElementById('tkKart').getBoundingClientRect(),z=q.getBoundingClientRect();if(z.bottom>k.top-8)scrollBy({top:z.bottom-k.top+30,behavior:'smooth'});return}
   q=e.target.closest('[data-ss]');if(q){tek(c[+q.dataset.ss].t);return}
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
function metinT(r,v,o){var di=v.t==='dinleme',L=o.s[v.t],n=0,m;L.forEach(function(x,i){if(x.id===v.m)n=i});m=L[n];var cv=o.cum[m.id]||[];
 r.innerHTML=ust(m.ad,v.k+' · '+T(di?'Dinleme':'Okuma'),1,1)+'<div class="gv"><div class="tk-alt" style="margin:0 0 12px">'+(di?'<button class="tk-dg" data-mg>'+T('Metni göster')+'</button>':'')+'<button class="tk-dg'+(v.cv?' on':'')+'" data-cv aria-pressed="'+!!v.cv+'">'+T('Çeviri')+'</button></div>'+(di?'<div class="tk-met tk-gizli">'+T('Önce dinle, sonra metni göster.')+'</div>':'')+'<div class="tk-met"'+(di&&!v.ac?' hidden':'')+'>'+m.c.map(function(c,i){return '<div class="tk-c" data-i="'+i+'">'+(c.k?'<div class="k">'+E(c.k)+'</div>':'')+'<div class="t" lang="tr">'+sozc(c.t)+'</div><div class="a"'+yon()+(v.cv?'':' hidden')+'>'+E(cv[i])+'</div></div>'}).join('')+'</div><div class="tk-alt"><button class="tk-dg ana" data-bt>'+T(L[n+1]?'Tamamla ve sonrakine geç':'Tamamla')+'</button></div></div>';
 var b=r.querySelector('.gv'),pl=oynatici(b,m.c),gz=b.querySelector('.tk-gizli'),mt=b.querySelector('.tk-met:not(.tk-gizli)'),mg=b.querySelector('[data-mg]');
 function ac(x){if(!di)return;v.ac=x;gz.hidden=x;mt.hidden=!x;mg.textContent=T(x?'Metni gizle':'Metni göster')}ac(!!v.ac);pl.metin=function(){ac(true)};
 b.addEventListener('click',function(e){var w=e.target.closest('w');
  if(w){var f=low(w.textContent),k=o.bic[f];if(pl.cal)pl.dur();if(k)kart(w.textContent,ad(k),o.an[k],o.kel[k]&&o.kel[k].o);else kart(w.textContent,'','','',1);w.classList.add('on');var q=document.getElementById('tkKart').getBoundingClientRect(),z=w.getBoundingClientRect();if(z.bottom>q.top-8)scrollBy({top:z.bottom-q.top+30,behavior:'smooth'});return}
  if(e.target.closest('[data-mg]'))ac(!v.ac);
  var c=e.target.closest('[data-cv]');if(c){v.cv=!v.cv;c.classList.toggle('on',v.cv);c.setAttribute('aria-pressed',v.cv);b.querySelectorAll('.tk-c .a').forEach(function(x){x.hidden=!v.cv});if(v.cv)ac(true)}
  if(e.target.closest('[data-bt]')){bitti(v.k+'.'+m.id);if(L[n+1]){v.m=L[n+1].id;v.ac=false;ciz(1)}else geri()}})}
G.edebiyat=function(r,v){
 if(v.s==='kaynak')return kaynak(r);
 if(v.s==='ev'){r.innerHTML=ust('Edebiyat','Türkiye Yüzyılı Maarif Modeli')+'<div class="tk-liste">'+IX.siniflar.map(function(z){var a=v.ac===z.k;return '<div><button class="tk-kart" data-sn="'+z.k+'" aria-expanded="'+a+'"><b>'+E(z.ad)+'</b><small>'+(z.temalar[0].hazir?'%'+snY(z)+' tamamlandı':'4 tema · içerik hazırlanıyor')+'</small>'+cub(snY(z))+'</button>'+(a?'<div class="tk-tema">'+z.temalar.map(function(t,n){return '<button class="tk-kart tk-satir" data-tm="'+n+'"><span><b>'+(n+1)+'. '+E(t.ad)+'</b><small>'+E(t.okuma)+'</small></span>'+(t.hazir?tik(tmY(z,n)===100):'')+'</button>'}).join('')+'</div>':'')+'</div>'}).join('')+'</div><div class="tk-alt"><button class="tk-dg" data-kay>Kaynakça</button></div>';return}
 var z=IX.siniflar.filter(function(x){return x.k===v.k})[0],t=z.temalar[v.n],K=tmK(z,v.n);
 if(!t.hazir){r.innerHTML=ust(t.ad,z.ad+' · '+(v.n+1)+'. tema',1)+'<p class="tk-yon">Bu temanın dersleri hazırlanıyor. Öğretim programına göre temada şunlar işlenir:</p><div class="tk-tb"><table>'+[['Okuma',t.okuma],['Dinleme / İzleme',t.dinleme],['Konuşma',t.konusma],['Yazma',t.yazma],['Anahtar kavramlar',t.kavram.join(', ')]].map(function(x){return '<tr><th scope="row">'+x[0]+'</th><td>'+E(x[1])+'</td></tr>'}).join('')+'</table></div>';return}
 return al('edebiyat/'+K).then(function(d){
  r.innerHTML=ust(t.ad,z.ad+' · '+(v.n+1)+'. tema',1)+sekme(BL,v.t)+'<div class="gv"></div>';var b=r.querySelector('.gv'),ix=0;BL.forEach(function(x,i){if(x[0]===v.t)ix=i});
  function ileri(ad2){var q=document.createElement('div');q.className='tk-alt';q.innerHTML='<button class="tk-dg ana">'+(BL[ix+1]?ad2+BL[ix+1][1]:'Temayı bitir')+'</button>';q.firstChild.onclick=function(){if(v.t==='konu'||v.t==='acik')bitti(K+'.'+v.t);if(BL[ix+1]){v.t=BL[ix+1][0];v.m=null;ciz(1)}else geri()};b.appendChild(q)}
  if(v.t==='konu'){b.innerHTML='<div class="tk-konu">'+d.konu.map(function(s){return '<h3>'+E(s.b)+'</h3>'+s.i.map(function(x){return x.p?'<p>'+E(x.p)+'</p>':x.liste?'<ul>'+x.liste.map(function(l){return '<li>'+E(l)+'</li>'}).join('')+'</ul>':'<div class="tk-tb"><table>'+x.tablo.map(function(q,i){return '<tr>'+q.map(function(h){return i?'<td>'+E(h)+'</td>':'<th scope="col">'+E(h)+'</th>'}).join('')+'</tr>'}).join('')+'</table></div>'}).join('')}).join('')+'<h3>Anahtar kavramlar</h3><div class="tk-kv">'+d.kavram.map(function(x){return '<div><b>'+E(x[0])+'</b>'+E(x[1])+'</div>'}).join('')+'</div></div>';ileri('Devam: ');return}
  if(v.t==='metin'){
   if(v.m==null){b.innerHTML='<div class="tk-liste">'+d.metin.map(function(m,i){return '<button class="tk-kart tk-satir" data-em="'+i+'"><span><b>'+E(m.ad)+'</b><small>'+(m.tur==='dinleme'?'Dinleme · ':'Okuma · ')+E(m.cins)+'</small></span>'+tik(P.d[K+'.m'+i]!=null)+'</button>'}).join('')+'</div>';ileri('Devam: ');return}
   var m=d.metin[v.m],di=m.tur==='dinleme',ks={};m.c.forEach(function(c){if(c.k)ks[c.k]=1});var cok=Object.keys(ks).length>1;
   b.innerHTML='<h3 style="margin:0 0 12px">'+E(m.ad)+' <small style="font-weight:400;color:var(--muted)">'+E(m.cins)+'</small></h3>'+(di?'<div class="tk-alt" style="margin:0 0 12px"><button class="tk-dg" data-mg>Metni göster</button></div><div class="tk-met tk-gizli">Önce dinle, sonra metni göster.</div>':'')+'<div class="tk-met duz'+(m.siir?' siir':'')+'">'+m.c.map(function(c,i){return c.t?'<div class="tk-c" data-i="'+i+'">'+(cok&&c.k?'<div class="k">'+E(c.k)+'</div>':'')+'<div class="t">'+E(c.t)+'</div></div>':'<div class="bos"></div>'}).join('')+'</div><details><summary>Metin tahlili</summary><div><dl>'+m.tahlil.map(function(x){return '<dt>'+E(x[0])+'</dt><dd>'+E(x[1])+'</dd>'}).join('')+'</dl></div></details><div class="tk-alt"><button class="tk-dg ana" data-bt>'+(d.metin[v.m+1]?'Tamamla ve sonrakine geç':'Tamamla')+'</button></div>';
   var pl=oynatici(b,m.c);if(di){var gz=b.querySelector('.tk-gizli'),mt=b.querySelector('.tk-met.duz'),mg=b.querySelector('[data-mg]'),ac=function(x){v.ac=x;gz.hidden=x;mt.hidden=!x;mg.textContent=x?'Metni gizle':'Metni göster'};ac(!!v.ac);pl.metin=function(){ac(true)};mg.onclick=function(){ac(!v.ac)}}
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
function geri(){if(kapat())return true;var v=V[SY2];if(!v||v.s==='ev')return false;
 if(v.s==='metin'){v.s='sv';v.m=null;v.ac=false}else if(v.a)v.a=null;else if(SY2==='edebiyat'&&v.t==='metin'&&v.m!=null)v.m=null;else{V[SY2]={s:'ev',ac:v.k||v.ac};if(v.s==='kit'){ciz(FK.y);return true}}
 ciz(1);return true}
function bagla(r,p){
 r.addEventListener('change',function(e){if(e.target.classList.contains('tk-dil')){P.dil=e.target.value;yaz();ciz()}});
 r.addEventListener('click',function(e){var t=e.target.closest('button');if(!t)return;var v=V[p],d=t.dataset;
  if('geri' in d)return geri();if('yn' in d)return ciz();if('kay' in d){V[p]={s:'kaynak',ac:v.ac};return ciz(1)}
  if(d.bol){FK.b=d.bol;return ciz()}
  if(d.dk){V[p]={s:'dk',n:+d.dk};return ciz(1)}
  if(d.kt){FK.y=window.scrollY;V[p]={s:'kit',id:+d.kt,t:'metin'};return ciz(1)}
  if(d.sv){V[p]={s:'sv',k:d.sv,t:'okuma'};return ciz(1)}
  if(d.sek){v.t=d.sek;v.a=null;v.m=null;v.ac=false;var cu=r.querySelector('.tk-cubuk');return ciz(cu?Math.min(window.scrollY,cu.offsetTop+r.offsetTop-70):1)}
  if(d.mt){v.s='metin';v.m=d.mt;v.ac=false;return ciz(1)}
  if(d.al){v.a=d.al;return ciz(1)}
  if(d.sn){v.ac=v.ac===d.sn?null:d.sn;return ciz()}
  if(d.tm){V[p]={s:'tm',k:v.ac,n:+d.tm,t:'konu'};return ciz(1)}
  if(d.em){v.m=+d.em;v.ac=false;return ciz(1)}})}
document.addEventListener('keydown',function(e){if(e.key==='Escape')kapat()});
document.addEventListener('visibilitychange',function(){if(document.hidden&&OK)OK.dur()});
window.eaTurkce={ac:function(p){if(SY2===p)return;SY2=p;yukle();ciz()},kapan:function(){if(!SY2)return;sus();kapat();NO++;SY2=null},geri:geri,bas:function(p){V[p]={s:'ev'};if(SY2===p)ciz(1)}};
})();
