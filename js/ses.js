/* Doğal sesler: Bilge, Çeviri, diyaloglar ve İngilizce metinler. Sesi ilk kez okurken yüklenir; Leyla, cihazın Emre'si ve öteki eski sesler buraya uğramaz.
   al(yazı, ses): çalınacak ses adresi. Hizmet kapalıysa, günlük sınır dolduysa ya da gecikirse reddeder; çağıran yer eski sesle okur.
   oku(yazı): sayı, saat, kısaltma ve işaretleri söylendiği gibi yazar; hizmet Türkçede bunları kendisi çevirmiyor. */
(function(){
var W=window,H='A-Za-zÇĞİÖŞÜçğıöşüÂÎÛâîû',N='(?!['+H+'])',dur=0,DST=0,SON={},BEL={},SIR=[];
var B=' bir iki üç dört beş altı yedi sekiz dokuz'.split(' '),O=' on yirmi otuz kırk elli altmış yetmiş seksen doksan'.split(' '),G=['','bin','milyon','milyar','trilyon'],
 AY=' Ocak Şubat Mart Nisan Mayıs Haziran Temmuz Ağustos Eylül Ekim Kasım Aralık'.split(' '),
 SR={'sıfır':'sıfırıncı',bir:'birinci',iki:'ikinci','üç':'üçüncü','dört':'dördüncü','beş':'beşinci','altı':'altıncı',yedi:'yedinci',sekiz:'sekizinci',dokuz:'dokuzuncu',on:'onuncu',yirmi:'yirminci',otuz:'otuzuncu','kırk':'kırkıncı',elli:'ellinci','altmış':'altmışıncı','yetmiş':'yetmişinci',seksen:'sekseninci',doksan:'doksanıncı','yüz':'yüzüncü',bin:'bininci',milyon:'milyonuncu',milyar:'milyarıncı',trilyon:'trilyonuncu'},
 KS={'Hz':'Hazreti','Dr':'Doktor','Prof':'Profesör','Doç':'Doçent','Sn':'Sayın','vb':'ve benzeri','vs':'vesaire','örn':'örneğin','Örn':'Örneğin','bkz':'bakınız','Bkz':'Bakınız','yy':'yüzyıl'},
 KD={'s.a.v':'sallallahu aleyhi ve sellem','s.a.s':'sallallahu aleyhi ve sellem','a.s':'aleyhisselam','r.a':'radıyallahu anh','c.c':'celle celalühü','M.Ö':'milattan önce','M.S':'milattan sonra'},
 BR={km:'kilometre',cm:'santimetre',mm:'milimetre',m:'metre',kg:'kilogram',mg:'miligram',gr:'gram',g:'gram',lt:'litre',L:'litre',ml:'mililitre',dk:'dakika',sn:'saniye'},
 HR={A:'a',B:'be',C:'ce','Ç':'çe',D:'de',E:'e',F:'fe',G:'ge','Ğ':'yumuşak ge',H:'he',I:'ı','İ':'i',J:'je',K:'ke',L:'le',M:'me',N:'ne',O:'o','Ö':'ö',P:'pe',Q:'kü',R:'re',S:'se','Ş':'şe',T:'te',U:'u','Ü':'ü',V:'ve',W:'dabılyu',X:'iks',Y:'ye',Z:'ze'},
 RM={I:1,V:5,X:10,L:50,C:100},
 BU='Sınıf|Ünite|Tema|Yüzyıl|Ders|Dünya|Haçlı|Cüz|Sure|Ayet|Hafta|Dönem|Bölüm|Mehmed|Mehmet|Selim|Murad|Murat|Ahmed|Ahmet|Mahmud|Mahmut|Abdülhamid|Abdülhamit|Bayezid|Osman|Mustafa|Kılıç|Alaeddin';
function R(s,f){return new RegExp(s,f||'g')}
function sayi(s){s=String(s).replace(/^0+(?=\d)/,'');if(s==='0')return 'sıfır';if(s.length>15)return s.split('').map(function(x){return B[+x]||'sıfır'}).join(' ');
 var o=[],i=0;while(s){var p=+s.slice(-3),y=Math.floor(p/100),k=p%100;s=s.slice(0,-3);if(p)o.unshift((i==1&&p==1?'':(y?(y>1?B[y]+' ':'')+'yüz ':'')+O[Math.floor(k/10)]+' '+B[k%10]+' ')+G[i]);i++}
 return o.join(' ').replace(/\s+/g,' ').trim()}
function sira(s){var a=sayi(s).split(' '),z=a.pop();a.push(SR[z]||z);return a.join(' ')}
function kesir(a,b){return sayi(a)+' virgül '+b.replace(/^0+(?=\d)/,function(z){return z.replace(/0/g,'sıfır ')}).replace(/\d+$/,sayi)}
function rum(s){var t=0;for(var i=0;i<s.length;i++){var a=RM[s[i]],b=RM[s[i+1]]||0;t+=a<b?-a:a}return t}
function oku(t){
 t=' '+String(t).replace(/[’‘ʼ]/g,"'").replace(/["“”«»]/g,'').replace(/https?:\/\/\S+/g,' bağlantı ').replace(/…/g,'...')+' ';
 Object.keys(KD).forEach(function(k){t=t.replace(R('(^|[^'+H+'.])'+k.replace(/\./g,'\\.')+'\\.?'+N),'$1'+KD[k])});
 t=t.replace(R('(^|[^'+H+'])('+Object.keys(KS).join('|')+')\\.'+N+'(\\s+[A-ZÇĞİÖŞÜ]|\\s*$)?'),function(m,a,k,z){return a+KS[k]+(z&&/^(vb|vs|yy)$/.test(k)?'.':'')+(z||'')});
 t=t.replace(/(^|[^A-Za-zÇĞİÖŞÜçğıöşü])M([ÖS])\s+(?=\d)/g,function(m,a,k){return a+(k=='Ö'?'milattan önce ':'milattan sonra ')});
 t=t.replace(/(^|\D)(0?[1-9]|[12]\d|3[01])[.\/](0?[1-9]|1[0-2])[.\/](\d{4})(?!\d)/g,function(m,a,g,y,z){return a+sayi(g)+' '+AY[+y]+' '+sayi(z)});
 t=t.replace(/(^|[^\d:])([01]?\d|2[0-3]):([0-5]\d)(?![\d:])/g,function(m,a,s,d){return a+sayi(s)+(d==='00'?'':' '+(d[0]==='0'?'sıfır '+B[+d[1]]:sayi(d)))});
 t=t.replace(/(\d+):(\d+)/g,function(m,a,b){return sayi(a)+', '+sayi(b)});
 t=t.replace(/\d{1,3}(?:\.\d{3})+(?!\d)/g,function(m){return m.replace(/\./g,'')});
 t=t.replace(/%\s?(\d+(?:[.,]\d+)?)|(\d+(?:[.,]\d+)?)\s?%/g,function(m,a,b){return 'yüzde '+(a||b)});
 t=t.replace(/(\d+),(\d+)/g,function(m,a,b){return kesir(a,b)}).replace(/(\d+)\.(\d+)/g,function(m,a,b){return sayi(a)+' nokta '+sayi(b)});
 t=t.replace(R('(\\d)\\s?(km|cm|mm|m)([²³])'),function(m,a,b,c){return a+' '+BR[b]+(c==='²'?'kare':'küp')}).replace(R('(\\d)\\s?('+Object.keys(BR).join('|')+')'+N),function(m,a,b){return a+' '+BR[b]});
 t=t.replace(/°\s?C?/g,' derece ').replace(/²/g,' kare ').replace(/³/g,' küp ').replace(/√/g,' karekök ').replace(/₺/g,' lira ').replace(/\$/g,' dolar ').replace(/€/g,' avro ').replace(/&/g,' ve ').replace(/~\s*(?=\d)/g,' yaklaşık ');
 t=t.replace(/(\d)\s*[-−–]\s*(?=\d+\s*=)/g,'$1 eksi ').replace(/(\d)\s*[-−–]\s*(?=\d)/g,'$1 ile ').replace(/(\d)\s*[x×*]\s*(?=\d)/g,'$1 çarpı ').replace(/(\d)\s*[÷\/]\s*(?=\d)/g,'$1 bölü ').replace(/\s*\+\s*(?=[\dA-Za-z])/g,' artı ').replace(/\s*=\s*/g,' eşittir ').replace(/\s*(?:->|→|⇒)\s*/g,', ');
 t=t.replace(R('(^|[^'+H+'\\d])([IVXLC]+)\\.(?=\\s+[A-ZÇĞİÖŞÜa-zçğıöşü])'),function(m,a,r){return a+sira(rum(r))});
 t=t.replace(R('(\\d+)\\.(?=\\s+(?:[a-zçğıöşüâîû]|'+BU+'))'),function(m,a){return sira(a)});
 t=t.replace(R('(^|[^'+H+'\\d])([A-Z])(\\d{1,2})(?!\\d)'),function(m,a,h,n){return a+(HR[h]||h)+' '+sayi(n)});
 t=t.replace(R("(\\d+)(?:'?(?:inci|ıncı|uncu|üncü|nci|ncı|ncu|ncü))"+N),function(m,a){return sira(a)}).replace(/(\d+)'([a-zçğıöşü]+)/g,function(m,a,e){return sayi(a)+e}).replace(/\d+/g,function(m){return ' '+sayi(m)+' '});
 t=t.replace(R('(^|[^'+H+"])([A-E])\\)"),function(m,a,h){return a+HR[h]+','});
 t=t.replace(R('(^|[^'+H+"])([BCÇDFGĞHJKLMNPQRSŞTVWXYZ]{2,5})(?:'([a-zçğıöşü]+))?"+N),function(m,a,k,e){return a+k.split('').map(function(x){return HR[x]}).join(' ')+(e||'')});
 return t.replace(/([a-zçğıöşü])-([ıiuü])(?=\s+[A-ZÇĞİÖŞÜa-zçğıöşü])/g,'$1$2').replace(R('(['+H+"])'(?=["+H+'])'),'$1').replace(/'/g,' ').replace(/[()\[\]{}]/g,', ').replace(/\s*[–—]\s*/g,', ').replace(/[\/|\\<>^_~]/g,' ').replace(/\s+/g,' ').replace(/\s+([,.!?;:])/g,'$1').replace(/,(?:\s*,)+/g,',').replace(/,\s*([.!?;:])/g,'$1').replace(/([.!?;:])\s*,/g,'$1').replace(/^[\s,.;:]+/,'').trim()}
/* öğrencinin adı seslendirme hizmetine gitmez: “Merhaba Ahmet!” -> “Merhaba!” (yalnız hitap yerinde) */
function adsiz(t){var a='';try{a=typeof CURNAME!='undefined'&&CURNAME&&CURNAME!='Öğrenci'?String(CURNAME):''}catch(e){}
 [a].concat(a.split(/\s+/)).forEach(function(x){if(x.length>1)t=t.replace(R('(^|[^'+H+'])'+x.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')+'(?=\\s*(?:[,.!?;:]|$))'),'$1')});
 return t.replace(/\s+([,.!?;:])/g,'$1').replace(/(^|[.!?]\s*)[,;:]\s*/g,'$1')}
/* Çeviri'deki öteki dillerin kadın ve erkek sesi. Arapça konuşan ses yok. Yeni ses eklenirse Qr işlevindeki SESLER listesine de yazılmalı */
var DV={en:['hannah','cole'],zh:['zhen','haoran'],hi:['divya','arjun'],es:['carmen','jaime'],fr:['camille','arnaud'],bn:['sumaiya','sabbir'],pt:['claudia','leandro'],ru:['natalia','andrei'],ur:['ambreen','usman']};
/* Chrome ailesi sesi inerken çalar. Öbür tarayıcılar parçanın tamamını bekler; onlara ilk parçalar kısa verilir */
var AK=!!(/Chrom(e|ium)\/\d/.test(navigator.userAgent)&&W.MediaSource&&MediaSource.isTypeSupported('audio/mpeg')&&W.ReadableStream);
function hata(st){var e=new Error('ses');e.st=st;return e}
function adres(P){return URL.createObjectURL(new Blob(P,{type:'audio/mpeg'}))}
/* ilk ses doğal olduğu için bu yazıyı seçim yapmamış olanlar da görür: her neden için 10 dakikada bir */
function uyar(st){var n=Date.now(),k=st==-1||st==429?st:0;if(n-(SON[k]||0)<6e5||!W.toast)return;SON[k]=n;W.toast(st==-1?'İnternet yok. Eski sesle okunuyor.':st==429?'Bugünlük doğal ses hakkı doldu. Eski sesle okunuyor.':'Doğal sese şu an ulaşılamıyor. Eski sesle okunuyor.')}
function iste(v,y){return W.EA_SB.auth.getSession().then(function(r){var s=r&&r.data&&r.data.session;if(!s)throw hata(401);
 return fetch(W.EA_SB.supabaseUrl+'/functions/v1/Qr',{method:'POST',headers:{apikey:W.EA_SB.supabaseKey,Authorization:'Bearer '+s.access_token,'Content-Type':'application/json'},body:JSON.stringify({action:'ses',v:v,text:y})})}).then(function(r){if(!r.ok)throw hata(r.status);return r})}
/* yazıyı cümlelerden, en çok 230 harflik parçalara böler. Türkçede Arapça kısımlar ayrı parça olur; 14:30, “3. sınıf”, “Hz. Ömer” bölünmez */
function bol(t,dil){var o=[],c='',tr=dil=='tr';
 function en(){var k=o.length;return AK||k>1?230:k?140:70}
 function at(){if(/[\p{L}\p{N}]/u.test(c))o.push(c.trim());c=''}
 function cum(s){if(!tr)return s.match(/[\s\S]+?(?:[.!?;:]+(?=\s|$)|[。！？।]|\n|$)/g)||[];
  var r=[];(s.match(/[\s\S]+?(?:[.!?;:]+(?=\s+[^a-zçğıöşü\s]|\s*$)|$)/g)||[s]).forEach(function(x){var l=r[r.length-1];if(l&&/(^|\s)(Hz|Dr|Prof|Doç|Sn|[IVX]+|\d+)\.$/.test(l))r[r.length-1]=l+x;else r.push(x)});return r}
 (tr?String(t).match(/[\u0600-\u06FF][\u0600-\u06FF\u064B-\u065F\u0670 ،؟]*|[^\u0600-\u06FF]+/g)||[]:[String(t)]).forEach(function(s){if(tr&&/[\u0600-\u06FF]/.test(s)){at();return o.push(s.trim())}
  cum(s).forEach(function(x){for(;;){var n=en();if((c+x).length<=n){c+=x;return}if(c.trim()){at();continue}
   var y=x.slice(0,n),i=Math.max(y.lastIndexOf(', '),y.lastIndexOf('; '),y.lastIndexOf('，'))+1;if(i<n*.35)i=y.lastIndexOf(' ');if(i<1)i=n;c='';o.push(x.slice(0,i).trim());x=x.slice(i)}})});
 at();return o}
/* Arapça yazıyı Türkçe sese hazırlar: durakta son hareke söylenmez; sükûn ve uzatmadan önceki hareke sesi şaşırttığı için kalkar */
function hrk(t){var M='[\\u064B-\\u0652\\u0670]',S='(?=[،.؟!؛:\\s»]*$)';
 return (String(t).match(/[^،.؟!؛:]+[،.؟!؛:]*\s*/g)||[String(t)]).map(function(p){return p.replace(R('[\\u064C-\\u0650]+'+S),'').replace(R('ة'+M+'*'+S),'ة')}).join('').replace(/\u0652/g,'').replace(R('\\u064E(?=ا)|\\u064F(?=و(?!'+M+'))|\\u0650(?=ي(?!'+M+'))'),'')}
W.bilgeSes={oku:oku,ak:AK,bol:bol,hrk:hrk,
 /* ad: seçilen Türkçe ses; başka dilde aynı cinsiyetten o dilin sesi */
 id:function(ad,dil){return dil=='tr'?ad+'-tr':DV[dil]?DV[dil][/^(emre|mehmet)$/.test(ad)?1:0]+'-'+dil:''},
 al:function(t,v){var y=(/-tr$/.test(v)?oku(adsiz(String(t))):String(t).replace(/\s+/g,' ').trim()).slice(0,600),k=v+y,e=BEL[k];if(!y||!v)return Promise.reject(hata(0));if(e)return e.a?e.t:e.p;
  if(navigator.onLine===false||Date.now()<dur||!W.EA_SB){uyar(navigator.onLine===false?-1:DST);return Promise.reject(hata(-1))}
  e=BEL[k]={a:0};e.t=new Promise(function(ok,no){e.ok=ok;e.no=no});e.t.catch(function(){});
  e.p=new Promise(function(ok,no){var P=[],i=0,son=0,ms,sb,rd,w=setTimeout(function(){no(hata(0))},AK?6500:4000+y.length*70);
   function ver(){if(sb&&!sb.updating&&ms.readyState=='open')try{if(i<P.length)sb.appendBuffer(P[i++]);else if(son)ms.endOfStream()}catch(x){}}
   function bitir(tam){if(son)return;son=1;clearTimeout(w);ver();try{rd.cancel()}catch(x){}if(!P.length)return no(hata(0));if(!tam){if(BEL[k]==e)delete BEL[k];return e.no(hata(0))}var u=adres(P);e.a=0;e.p=Promise.resolve(u);e.ok(u)}
   function cek(){rd.read().then(function(x){if(son)return;if(x.done)return bitir(1);clearTimeout(w);w=setTimeout(bitir,7000);P.push(x.value);if(P.length==1)ok(URL.createObjectURL(ms));ver();cek()},function(){bitir()})}
   iste(v,y).then(function(r){if(!AK||!r.body)return r.arrayBuffer().then(function(b){clearTimeout(w);if(b.byteLength<400)throw hata(0);ok(adres([b]))});
    ms=new MediaSource();ms.addEventListener('sourceopen',function(){e.a=1;i=0;sb=ms.addSourceBuffer('audio/mpeg');sb.addEventListener('updateend',ver);ver()});rd=r.body.getReader();cek()}).catch(function(x){clearTimeout(w);no(x)})});
  var p=e.p;SIR.push(k);if(SIR.length>24){var o=SIR.shift(),q=BEL[o];delete BEL[o];if(q&&q!=e)q.p.then(function(u){URL.revokeObjectURL(u)},function(){})}
  p.catch(function(x){if(BEL[k]==e)delete BEL[k];e.no(x);DST=x.st;dur=Date.now()+(/^(400|404|503)$/.test(x.st)?36e5:x.st==429?36e5:6e4);uyar(x.st)});
  return p}};
})();
