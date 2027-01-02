/* Bilge'nin anahtarsız cevapları: kelime anlamı, kelime ve cümle çevirisi, İngilizce dil bilgisi, düzensiz fiiller.
   Bilge'ye API anahtarı girilmemişse ilk soruda iner. cevap(soru) yazı ya da null verir; null gelirse index.html'deki hazır konulara (KB) bakılır.
   Kelimeler soz.json, ingilizce/sozluk.json ve basvuru.json'dan okunur; sözlükte olmayan kelime ve cümle Google Çeviri'ye sorulur. */
(function(){
var W=window,J={},C={},fold=W.ENAI.fold,
DIL={ar:'Arapça',en:'İngilizce',tr:'Türkçe'},
GUCLU=/^(demek|denir|deniyor|deriz|diyoruz|soylenir|soyleniyor|yazilir|cevir|cevirir|cevirisi|cevirin|ceviri|tercume|karsiligi|anlami|anlam|anlama|manasi)$/,
DOLGU=/^(ne|nedir|nasil|neydi|gelir|geliyor|gelmektedir|misin|et|eder|eder|lutfen|olarak|bana|soyle|soyler|acaba|peki|ki|mi|su|sunu|bu|bunu|bir)$/,
AD=/^(kelime|kelimesi|kelimesini|kelimesinin|sozcugu|sozcugunu|sozcugunun|sozu|cumle|cumlesi|cumlesini|cumlesinin|metni|metnini|fiili|fiilinin)$/,
GR=/\b(present|past|future|perfect|continuous|simple|passive|active|reported|speech|conditional|conditionals|relative|clauses?|gerunds?|infinitives?|modals?|articles?|prepositions?|pronouns?|adjectives?|adverbs?|comparatives?|superlatives?|countable|uncountable|phrasal|inversion|wish|tenses?|imperatives?|possessive|demonstratives?|quantifiers?|linking|participle|subjunctive|used to|going to|have got|has got|there is|there are|should|could|would|might|must|question tags?)\b/;
function al(u){return J[u]||(J[u]=fetch(u).then(function(r){if(!r.ok)throw 0;return r.json()}).catch(function(e){delete J[u];throw e}))}
function ing(a){return al('ingilizce/'+a+'.json?v='+W.EA_INV)}
function yal(t){return String(t).replace(/[\u064B-\u0652\u0670\u0640]/g,'').replace(/[أإآٱ]/g,'ا').replace(/ى/g,'ي').replace(/ة/g,'ه')}
function arMi(t){return /[\u0621-\u064A]/.test(t)}
/* Google Çeviri: aynı adresin türleri sırayla denenir (biri sık isteği geri çevirirse öbürü cevap verir) */
function cev(q,hedef,kaynak){var k=hedef+'|'+q,L=['single?client=dict-chrome-ex','single?client=gtx','single?client=at','t?client=gtx','t?client=at'];if(C[k])return Promise.resolve(C[k]);
 function dene(i){var b=new AbortController(),z=setTimeout(function(){b.abort()},8000);
  return fetch('https://translate.googleapis.com/translate_a/'+L[i]+'&sl='+(kaynak||'auto')+'&tl='+hedef+'&dt=t&q='+encodeURIComponent(q),{signal:b.signal}).then(function(r){if(!r.ok)throw 0;return r.json()}).then(function(j){clearTimeout(z);var t=(i>2?String([].concat(j[0])[0]||''):(j[0]||[]).map(function(x){return x&&x[0]||''}).join('')).trim();if(!t)throw 0;return C[k]=t}).catch(function(e){clearTimeout(z);if(i<4&&navigator.onLine!==false)return dene(i+1);throw e})}
 return dene(0)}
function sozler(){return al(W.EA_SOZ).then(function(z){return z.__s||(z.__s=String(z.l).split('\n').map(function(x){x=x.split('|');return {a:x[0],m:x[1]||'',t:z.t[+x[2]]||'',b:(' '+yal(x[3]||'')+' '),y:yal(x[0])}}).filter(function(x){return arMi(x.a)}))})}
function anlamlar(m){return m.replace(/\([^)]*\)/g,'').split(/[,;]/).map(function(x){return fold(x)})}
function yaz(x){return '**'+x.a+'**'+(x.t?' ('+x.t+')':'')+': '+x.m}
/* Arapça kelimenin anlamı */
function arAnlam(x){return sozler().then(function(S){function bul(w){var t=S.filter(function(s){return s.y==w});return t.length?t:S.filter(function(s){return s.b.indexOf(' '+w+' ')>-1})}
  var w=yal(x).trim(),t=/\s/.test(w)?[]:bul(w);if(!t.length&&/^ال/.test(w)&&w.length>4)t=bul(w.slice(2));return t.slice(0,4).map(yaz).join('\n')}).catch(function(){return ''}).then(function(t){return t||cev(x,'tr','ar').then(function(y){return '**'+x+'**: '+y})})}
/* Türkçe kelimenin sözlükte aranacak hâlleri: olduğu gibi, kesmeden önceki kısmı, -ın/-in eki atılmış hâli (kitabın > kitap) */
function halleri(x){var L=[x.replace(/[’'].*$/,'')],m=/^(.{2,}?)(n?[ıiuü]n)$/i.exec(L[0]);if(m){var k=m[1],s={b:'p',c:'ç',d:'t','ğ':'k'}[k.slice(-1)];if(s)L.push(k.slice(0,-1)+s);L.push(k)}return L}
function tersi(x,hedef){var H=halleri(x).map(fold);
 if(hedef=='ar')return sozler().then(function(S){for(var i=0;i<H.length;i++){var t=S.map(function(s){return [s,anlamlar(s.m).indexOf(H[i])]}).filter(function(y){return y[1]>-1}).sort(function(a,b){return a[1]-b[1]});if(t.length)return t.slice(0,3).map(function(y){return yaz(y[0])}).join('\n')}return ''});
 return ing('sozluk').then(function(S){var A=Object.keys(S);for(var i=0;i<H.length;i++){var t=A.map(function(k){return [k,anlamlar(S[k][0]).indexOf(H[i])]}).filter(function(y){return y[1]>-1}).sort(function(a,b){return a[1]-b[1]||a[0].length-b[0].length});if(t.length)return t.slice(0,4).map(function(y){return '**'+y[0]+'**: '+S[y[0]][0]}).join('\n')}return ''})}
function cevirMe(x,hedef){var tek=!/\s/.test(x);if(hedef=='tr')return arMi(x)?arAnlam(x):enAnlam(x).then(function(t){return t||cev(x,'tr').then(function(y){return '**'+x+'**: '+y})});
 return (tek&&!arMi(x)?tersi(x,hedef).catch(function(){return ''}):Promise.resolve('')).then(function(t){if(t)return '“'+halleri(x)[0]+'” '+DIL[hedef]+(hedef=='ar'?'da':'de')+':\n'+t;var y=tek?halleri(x)[0]:x;return cev(y,hedef,arMi(x)?'ar':'tr').then(function(z){return '“'+y+'” '+DIL[hedef]+(hedef=='ar'?'da':'de')+': **'+z+'**'})})}
function enAnlam(x){var k=x.toLowerCase().replace(/’/g,"'").trim();return ing('sozluk').then(function(S){var t=S[k]||S[k.replace(/^to /,'')];return t?'**'+k+'**: '+t[0]:''})}
/* düzensiz fiil: “go 2. ve 3. hâli” */
function fiil(T){return ing('basvuru').then(function(B){var x=B.fiil.filter(function(y){return T.indexOf(y[1])>-1})[0],d=!x&&B.duzenli.filter(function(y){return T.indexOf(y[0])>-1})[0];return x?'**'+x[1]+'** – **'+x[2]+'** – **'+x[3]+'**: '+x[4]+'\n\nDüzensiz bir fiildir. Hepsi Grammar sayfasının düzensiz fiiller listesinde.':d?'**'+d[0]+'** düzenli bir fiildir; 2. ve 3. hâli aynıdır: **'+d[1]+'** ('+d[3]+').':null})}
/* İngilizce dil bilgisi konusu: adı en çok uyan konunun kısa anlatımı */
function gramer(f){var T=f.split(' '),en=/\bingilizce/.test(f);return ing('index').then(function(X){var iyi=null,ip=0;
  X.s.forEach(function(s){var g=s.n.filter(function(n){return n[0]=='g'})[0];(g?g[1]:[]).forEach(function(k,i){var A=fold(k[0]).split(' ').concat(en?fold(k[1]).split(' '):[]).filter(function(w){return w.length>2&&!/^(the|and|with|for|not)$/.test(w)}),p=0,n=0;
   A.forEach(function(w){if(T.some(function(t){return t==w||t.length>5&&w.length>5&&t.slice(0,6)==w.slice(0,6)}))p+=w.length;else n++});p-=n*1.5;if(p>ip){ip=p;iyi=[s.k,i,k]}})});
  if(!iyi||ip<5)return null;
  return ing(iyi[0].toLowerCase()).then(function(D){var k=D.g[iyi[1]],o='**'+k.ad+'** ('+k.alt+')\n';k.b.forEach(function(b){if(b[0]=='p')o+=b[1]+'\n'});
   k.b.forEach(function(b){if(b[0]=='e')o+='\n**Örnekler**\n'+b.slice(1,4).map(function(x){return '- '+x[0]+' ('+x[1]+')'}).join('\n')+'\n';if(b[0]=='h')o+='\n**Sık yapılan yanlış**\n'+b.slice(1,3).map(function(x){return '- '+x[0]+' → **'+x[1]+'** '+x[2]}).join('\n')+'\n'});
   return o+'\nTamamı ve alıştırmaları Grammar sayfasında, '+iyi[0]+' düzeyinde.'})})}
function cevap(q){q=String(q).trim();var tir=/[“"«]([^”"»]+)[”"»]/.exec(q),O=q.replace(/[?!.,;:“”"«»()…]/g,' ').trim().split(/\s+/),F=O.map(function(x){return fold(x).replace(/ /g,'')}),f=F.join(' '),hedef='',ek=0,guc=0,ned=0,a=0,z=O.length;
 function bak(w){var m=/^(arapca|ingilizce|turkce)(si|sini|sinin|ya|ye|da|de|yi|dan|den)?$/.exec(w);if(m){hedef={a:'ar',i:'en',t:'tr'}[m[1].charAt(0)];if(m[2])ek=1;return 1}if(GUCLU.test(w))return guc=1;if(/^(ne|nedir)$/.test(w))ned=1;return DOLGU.test(w)||AD.test(w)}
 if(/\b(hali|halleri|halini|v2|v3|past participle|cekimi)\b/.test(f)&&/\b[a-z]+\b/.test(f)&&!arMi(q))return fiil(F).then(function(t){return t||(GR.test(f)?gramer(f):null)});
 if(GR.test(f)||/\bingilizce\b.*\b(zaman|gecmis|gelecek|edilgen|kosul|cumle|sifat|zarf|zamir|edat|soru)/.test(f))return gramer(f);
 while(z>a&&bak(F[z-1]))z--;while(a<z&&bak(F[a]))a++;
 var x=tir?tir[1].trim():O.slice(a,z).join(' ');if(!x)return Promise.resolve(null);
 if(arMi(x)&&!/[a-zçğıöşü]/i.test(x)){if(hedef=='en')return cevirMe(x,'en');return guc||ned||O.length==z-a?cevirMe(x,'tr'):Promise.resolve(null)}
 if(hedef&&(guc||ek&&ned))return cevirMe(x,hedef);
 if(guc&&!hedef)return enAnlam(x);
 return Promise.resolve(null)}
W.bilgeTemel={cevap:cevap,cev:cev};
})();
