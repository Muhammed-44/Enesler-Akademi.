/* Doğal sesler: kullanıcının kendi Deepgram ya da ElevenLabs anahtarıyla (Profil ve Ayarlar, API Keyler). Anahtarı ve seçimi index.html'deki EA_API bilir.
   Seçim "Otomatik" iken bu dosya yüklenmez; hazır kayıtlar ve cihazın sesi okur. Ses gelmezse al/ses reddeder, çağıran yer otomatik sesle okur.
   oku(yazı): sayı, saat, kısaltma ve işaretleri söylendiği gibi yazar; hizmetler Türkçede bunları kendisi çevirmiyor. */
(function(){
var W=window,H='A-Za-zÇĞİÖŞÜçğıöşüÂÎÛâîû',N='(?!['+H+'])',DUR={},SON={},BEL={},SIR=[];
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
/* Deepgram sesleri. DV: Çeviri'deki öteki diller (kadın, erkek). Arapça konuşan sesi yok: DA'daki Türkçe sesler Arapçayı hrk() ile okur */
var DV={en:['hannah','cole'],zh:['zhen','haoran'],hi:['divya','arjun'],es:['carmen','jaime'],fr:['camille','arnaud'],bn:['sumaiya','sabbir'],pt:['claudia','leandro'],ru:['natalia','andrei'],ur:['ambreen','usman']},
 DA={m:['emre','mehmet'],f:['gizem','zeynep','ecem','dilek'],cm:['emre'],cf:['ecem'],em:['mehmet'],ef:['dilek']},DE={f:['florence','hannah'],m:['sean','cole']},
/* ElevenLabs ses kimlikleri (kadın, erkek); tr: Gizem'e ve Emre'ye en yakın Türkçe sesler. Ses kaldırılırsa hizmet 404 der, otomatik ses okur */
 EV={tr:['NNn9dv8zq2kUo7d3JSGG','GLHtjkeLJ9Rxcv9JhLmh'],en:['OZ0L6eISlOejga3XjDFt','6WwXjDDEMyNmFG95zycZ'],zh:['ByhETIclHirOlWnWKhHc','BWN0mOtkGHghA3CYFzFK'],hi:['diwmCoikrXSjiTKbIHz9','zT03pEAEi0VHKciJODfn'],es:['kcQkGnn0HAT2JRDQ4Ljp','dlGxemPxFMTY7iXagmOj'],fr:['YxrwjAKoUKULGd0g8K9Y','aQROLel5sQbj1vuIVi6B'],bn:['mV9jDxgRGUlieEE0cGSs','7PQ3ZU3VrV7ztRHM5ME7'],pt:['RGymW84CSmfVugnA5tvA','CstacWqMhJQlnfLPxRG4'],ru:['ymDCYd8puC7gYjxIamPt','ogi2DyUAKJb7CEdqqvlU'],ur:['UT6USLtoAlXHj5k4sOLY','3T5Zbv3ekfwIvj6wyRNC']},
 EA={m:['rPNcQ53R703tTmtue1AT','QRq5hPRAKf5ZhSlTBH6r'],f:['w4LX7bK479eHGM1k15Em','qi4PkV9c01kb869Vh7Su'],cm:['A9ATTqUUQ6GHu0coCz8t'],cf:['XTa3iQyMA6f1qrI4F6kZ'],em:['MI88rOZjXbH22N8KHXUo'],ef:['mRdG9GYEjJmIzqbYTidv']},EE={f:['BFd5oBc2DDna33pSi4Gf','OZ0L6eISlOejga3XjDFt'],m:['6WwXjDDEMyNmFG95zycZ','8dEUmyPMdDdK91vboYih']};
/* seçime göre ses. dil: tr ar en zh…; k: konuşan (m f, çocuk cm cf, yaşlı em ef); n: aynı türden kaçıncı kişi; g: seçim kümesi (tr ar en dg). '' = otomatik */
function sec(dil,k,n,g){g=g||(/^(tr|ar|en)$/.test(dil)?dil:'dg');var s=W.EA_API.ses(g),d=s.charAt(0)=='d',a=s.slice(2),T=function(L){return L[(n||0)%L.length]};if(s=='oto')return '';
 if(a=='ozel')return 'e:'+W.EA_API.kim(g)+':'+dil;k=k||'m';
 if(g=='ar')return d?'d:flux-'+T(DA[k]||DA.m)+'-tr':'e:'+T(EA[k]||EA.m)+':ar';
 if(g=='en')return d?'d:flux-'+T(DE[k]||DE.m)+'-en':'e:'+T(EE[k]||EE.m)+':en';
 if(g=='tr')return d?'d:flux-'+a+'-tr':'e:'+EV.tr[a=='gizem'?0:1]+':tr';
 var i=a=='m'?1:0;return d?(DV[dil]?'d:flux-'+DV[dil][i]+'-'+dil:''):EV[dil]?'e:'+EV[dil][i]+':'+dil:''}
/* Chrome ailesi sesi inerken çalar. Öbür tarayıcılar parçanın tamamını bekler; onlara ilk parçalar kısa verilir */
var AK=!!(/Chrom(e|ium)\/\d/.test(navigator.userAgent)&&W.MediaSource&&MediaSource.isTypeSupported('audio/mpeg')&&W.ReadableStream);
function hata(st,q,h){var e=new Error('ses'),S=h=='d'?'Deepgram':'ElevenLabs';e.st=st;q=String(q||'').toLowerCase();
 e.mesaj=st==-1?'İnternet yok.':/paid_plan|free users|upgrade/.test(q)?'Bu ses ElevenLabs’in ücretli planını istiyor.':st==402||/quota|insufficient|credit/.test(q)?S+' kredin bitmiş.':/voice_not_found|voice.*not.*found|invalid.*voice/.test(q)||st==404?'Bu ses '+S+'’ta bulunamadı.':st==401&&!/permission/.test(q)?S+' anahtarın geçersiz. API Keyler bölümünden yenile.':st==401||st==403?S+' anahtarının seslendirme izni yok.':st==429?S+' şu an çok istek aldı.':S+' sesine ulaşılamadı.';
 e.kal=st==402||st==401||st==403||st==404||/quota|paid_plan/.test(q);return e}
function adres(P){return URL.createObjectURL(new Blob(P,{type:'audio/mpeg'}))}
/* aynı nedeni üç dakikada bir söyler */
function uyar(e){var n=Date.now();if(!e||!e.mesaj||n-(SON[e.mesaj]||0)<18e4||!W.toast)return;SON[e.mesaj]=n;W.toast(e.mesaj+' Otomatik sesle okunuyor.')}
function iste(v,y){var p=v.split(':'),d=p[0]=='d',K=W.EA_API.al(d?'deepgram':'eleven'),bn=/^(bn|ur)$/.test(p[2]);if(!K)return Promise.reject(hata(401,'',p[0]));
 return fetch(d?'https://api.deepgram.com/v2/speak?model='+p[1]+'&encoding=mp3&bit_rate=48000&mip_opt_out=true':'https://api.elevenlabs.io/v1/text-to-speech/'+p[1]+(AK?'/stream':'')+'?output_format=mp3_44100_64',
  {method:'POST',headers:d?{Authorization:'Token '+K,'Content-Type':'application/json'}:{'xi-api-key':K,'Content-Type':'application/json'},body:JSON.stringify(d?{text:y}:{text:y,model_id:bn?'eleven_v3':'eleven_multilingual_v2'})}).then(function(r){if(r.ok)return r;
   return r.text().catch(function(){return ''}).then(function(t){throw hata(r.status,t,p[0])})},function(){throw hata(navigator.onLine===false?-1:0,'',p[0])})}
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
/* seçilen sesle okur: çalınacak adres döner. Otomatik seçiliyse ya da ses gelmezse reddeder */
function ses(t,dil,k,n,g){var v=sec(dil,k,n,g);if(!v)return Promise.reject(hata(0));return al(dil=='ar'&&v.charAt(0)=='d'?hrk(t):t,v)}
function al(t,v){var h=v.charAt(0),y=(/(-|:)tr$/.test(v)?oku(adsiz(String(t))):String(t).replace(/\s+/g,' ').trim()).slice(0,600),k=v+y,e=BEL[k];if(!y||!v)return Promise.reject(hata(0));if(e)return e.a?e.t:e.p;
  var B=DUR[v]||DUR[h];if(navigator.onLine===false||B&&Date.now()<B.z){B=navigator.onLine===false?hata(-1):B.e;uyar(B);return Promise.reject(B)}
  e=BEL[k]={a:0};e.t=new Promise(function(ok,no){e.ok=ok;e.no=no});e.t.catch(function(){});
  e.p=new Promise(function(ok,no){var P=[],i=0,son=0,ms,sb,rd,w=setTimeout(function(){no(hata(0,'',h))},AK?8000:5000+y.length*70);
   function ver(){if(sb&&!sb.updating&&ms.readyState=='open')try{if(i<P.length)sb.appendBuffer(P[i++]);else if(son)ms.endOfStream()}catch(x){}}
   function bitir(tam){if(son)return;son=1;clearTimeout(w);ver();try{rd.cancel()}catch(x){}if(!P.length)return no(hata(0,'',h));if(!tam){if(BEL[k]==e)delete BEL[k];return e.no(hata(0,'',h))}var u=adres(P);e.a=0;e.p=Promise.resolve(u);e.ok(u)}
   function cek(){rd.read().then(function(x){if(son)return;if(x.done)return bitir(1);clearTimeout(w);w=setTimeout(bitir,7000);P.push(x.value);if(P.length==1)ok(URL.createObjectURL(ms));ver();cek()},function(){bitir()})}
   iste(v,y).then(function(r){if(!AK||!r.body)return r.arrayBuffer().then(function(b){clearTimeout(w);if(b.byteLength<400)throw hata(0,'',h);ok(adres([b]))});
    ms=new MediaSource();ms.addEventListener('sourceopen',function(){e.a=1;i=0;sb=ms.addSourceBuffer('audio/mpeg');sb.addEventListener('updateend',ver);ver()});rd=r.body.getReader();cek()}).catch(function(x){clearTimeout(w);no(x)})});
  var p=e.p;SIR.push(k);if(SIR.length>24){var o=SIR.shift(),q=BEL[o];delete BEL[o];if(q&&q!=e)q.p.then(function(u){URL.revokeObjectURL(u)},function(){})}
  /* geçersiz anahtar, biten kredi gibi kalıcı nedende on dakika, öbürlerinde yirmi saniye beklenir; 404 yalnız o sesi durdurur. Ayar değişince sıfırlanır */
  p.catch(function(x){if(BEL[k]==e)delete BEL[k];e.no(x);if(!x.mesaj)x=hata(0,'',h);DUR[x.st==404||/ücretli plan/.test(x.mesaj)?v:h]={z:Date.now()+(x.kal?6e5:2e4),e:x};uyar(x)});
  return p}
document.addEventListener('ea-anahtar',function(){DUR={};SON={}});
W.bilgeSes={oku:oku,ak:AK,bol:bol,hrk:hrk,sec:sec,ses:ses,al:al};
})();
