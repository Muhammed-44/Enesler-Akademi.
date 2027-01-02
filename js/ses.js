/* Bilge'nin internetteki sesi (Leyla / Emre). index.html ilk konuşmada yükler.
   al(yazı): çalınacak ses adresi. Hizmet kapalıysa, günlük sınır dolduysa ya da gecikirse reddeder; o zaman cihazın sesi okur.
   oku(yazı): sayı, saat, kısaltma ve işaretleri söylendiği gibi yazar; hizmet bunları kendisi çevirmiyor. */
(function(){
var W=window,H='A-Za-zÇĞİÖŞÜçğıöşüÂÎÛâîû',N='(?!['+H+'])',dur=0,BEL={},SIR=[];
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
function erkek(){try{return localStorage.getItem('enesler_as_voice')=='m'}catch(e){return false}}
W.bilgeSes={oku:oku,
 /* cihazda seçilen kişiye uyan doğal ses varsa (Edge: Emel, Ahmet) internete gerek yok */
 uygun:function(v){var n=v?(v.name||'')+' '+(v.voiceURI||''):'';return !(Date.now()<dur||navigator.onLine===false||!W.EA_SB||/natural|neural/i.test(n)&&(erkek()?/ahmet/i:/emel/i).test(n))},
 al:function(t){var v=erkek()?'m':'f',y=oku(adsiz(String(t))),k=v+y;if(!y)return Promise.reject(new Error('boş'));if(BEL[k])return BEL[k];
  var w,p=Promise.race([W.EA_SB.functions.invoke('Qr',{body:{action:'ses',v:v,text:y}}),new Promise(function(r,j){w=setTimeout(function(){j(new Error('zaman aşımı'))},6500)})]).then(function(r){clearTimeout(w);
   if(r.error||!r.data||!(r.data.size>400)){var e=new Error('ses');e.st=r.error&&r.error.context&&r.error.context.status||0;throw e}
   return URL.createObjectURL(new Blob([r.data],{type:'audio/mpeg'}))});
  BEL[k]=p;SIR.push(k);if(SIR.length>24){var o=SIR.shift(),q=BEL[o];delete BEL[o];if(q)q.then(function(u){URL.revokeObjectURL(u)},function(){})}
  p.catch(function(e){clearTimeout(w);delete BEL[k];dur=Date.now()+(/^(400|404|503)$/.test(e.st)?864e5:e.st==429?36e5:12e4)});
  return p}};
})();
