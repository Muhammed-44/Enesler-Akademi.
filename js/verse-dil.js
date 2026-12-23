/* ENESLER VERSE: dil bilgisi sorulari her yarismada kurallardan yeniden kurulur (Turkce ekler, Ingilizce fiiller, Arapca cekimler).
   QV_DIL(dil,seviye,yap) -> soru kayitlari; ayni kural bir yarismada en cok iki kez gelir */
(function(){
function r(a,b){return a+Math.floor(Math.random()*(b-a+1))}
function sc(a){return a[r(0,a.length-1)]}
function kar(a){a=a.slice();for(var i=a.length-1;i>0;i--){var j=r(0,i),t=a[i];a[i]=a[j];a[j]=t}return a}
function L(s){return s.trim().split(/\s*;\s*/).map(function(x){return x.split(',').map(function(y){return y.trim()})})}
/* ---------- Turkce ---------- */
var UN='aeıioöuü',INCE='eiöü',YUV='oöuü',SERT='fstkçşhp';
function sonU(w){for(var i=w.length-1;i>=0;i--)if(UN.indexOf(w[i])>=0)return w[i]}
function iki(w){return INCE.indexOf(sonU(w))>=0?'e':'a'}
function dort(w){var u=sonU(w),n=INCE.indexOf(u)>=0,y=YUV.indexOf(u)>=0;return n?(y?'ü':'i'):(y?'u':'ı')}
function un(w){return UN.indexOf(w[w.length-1])>=0}
function se(w){return SERT.indexOf(w[w.length-1])>=0}
/* isim, unlu ek alinca govde */
var TI=L('ev;okul;kalem;masa;kapı;araba;bahçe;göz;gül;yol;köy;deniz;dağ;kuş;kedi;köpek,köpeğ;ağaç,ağac;kitap,kitab;çocuk,çocuğ;dolap,dolab;sokak,sokağ;ekmek,ekmeğ;balık,balığ;çiçek,çiçeğ;defter;silgi;sınıf;arkadaş;öğretmen;otobüs;tren;uçak,uçağ;telefon;bilgisayar;pencere;sandalye;yatak,yatağ;köprü;soru;kutu;orman;park;ders;iş;süt;yüz;baş;kız;gün;renk,reng;mutfak,mutfağ;tabak,tabağ;bardak,bardağ;çanta;hastane;market;mevsim;yıldız;güneş;yağmur');
/* fiil govdesi, -iyor bicimi, genis zaman */
var TF=L('yaz,yazıyor,yazar;gel,geliyor,gelir;git,gidiyor,gider;oku,okuyor,okur;bekle,bekliyor,bekler;başla,başlıyor,başlar;gör,görüyor,görür;al,alıyor,alır;ver,veriyor,verir;iç,içiyor,içer;ye,yiyor,yer;koş,koşuyor,koşar;uyu,uyuyor,uyur;dinle,dinliyor,dinler;söyle,söylüyor,söyler;çalış,çalışıyor,çalışır;otur,oturuyor,oturur;sev,seviyor,sever;bil,biliyor,bilir;bul,buluyor,bulur;düşün,düşünüyor,düşünür;konuş,konuşuyor,konuşur;anla,anlıyor,anlar;gül,gülüyor,güler;ağla,ağlıyor,ağlar;yürü,yürüyor,yürür;sor,soruyor,sorar;aç,açıyor,açar;çiz,çiziyor,çizer;yıka,yıkıyor,yıkar');
var BIR=['','bir','iki','üç','dört','beş','altı','yedi','sekiz','dokuz'],ON=['','on','yirmi','otuz','kırk','elli','altmış','yetmiş','seksen','doksan'];
function say(n){var a=[];if(n>=100){if(n>=200)a.push(BIR[Math.floor(n/100)]);a.push('yüz');n%=100}if(n>=10)a.push(ON[Math.floor(n/10)]);if(n%10)a.push(BIR[n%10]);return a.join(' ')}
function digerS(n){return n<20?[n+1,n>10?n-1:n+2,n+10]:[Math.floor(n/100)*100+(n%10||1)*10+Math.floor(n%100/10),n+10>999?n-10:n+10,n+1]}
function kel(e){return function(w){return w+e}}
var DORT=['ı','i','u','ü'];
function ekS(q,w,dog,yan){return[q,dog,kar(yan)]}
var TR={
A0:[['cog',1,function(){var w=sc(TI)[0],e=iki(w)==='e'?'ler':'lar',k=e==='ler'?'lar':'ler';return['“'+w+'” kelimesinin çoğulu hangisidir?',w+e,[w+k,w+(e==='ler'?'lır':'lır'),w+'lur']]}],
 ['say',1,function(){var n=r(11,99);return['“'+n+'” sayısı nasıl okunur?',say(n),digerS(n).concat(n+2>99?98:n+2).map(say)]}],
 ['unl',2,function(){var w=sc(TI)[0],n=w.split('').filter(function(c){return UN.indexOf(c)>=0}).length;return['“'+w+'” kelimesinde kaç hece vardır?',String(n),['1','2','3','4','5'].filter(function(x){return x!==String(n)})]}]],
A1:[['bul',1,function(){var w=sc(TI)[0],s=se(w)?'t':'d',v=iki(w),d=s+v;return['“'+w+'” kelimesine “nerede?” sorusunun eki gelince hangisi olur?',w+d,['da','de','ta','te'].filter(function(x){return x!==d}).map(kel('').bind(null)).map(function(x){return w+x})]}],
 ['ayr',1,function(){var w=sc(TI)[0],d=(se(w)?'t':'d')+iki(w)+'n';return['“'+w+'” kelimesine “nereden?” sorusunun eki gelince hangisi olur?',w+d,['dan','den','tan','ten'].filter(function(x){return x!==d}).map(function(x){return w+x})]}],
 ['bel',2,function(){var a=sc(TI),w=a[0],g=a[1]||w,v=dort(w),o=(un(w)?w+'y':g)+v;return['“'+w+'” kelimesinin belirtme (-ı, -i, -u, -ü) hâli hangisidir?',o,DORT.filter(function(x){return x!==v}).map(function(x){return(un(w)?w+'y':g)+x})]}],
 ['yon',2,function(){var a=sc(TI),w=a[0],g=a[1]||w,v=iki(w),o=(un(w)?w+'y':g)+v,y=[(un(w)?w+'y':g)+(v==='e'?'a':'e'),(un(w)?w+'n':g)+dort(w),w+(se(w)?'t':'d')+v];return['“'+w+'” kelimesine “nereye?” sorusunun eki gelince hangisi olur?',o,y]}],
 ['sim',2,function(){var f=sc(TF),k=sc([['Ben','um'],['Sen','sun'],['Biz','uz'],['Siz','sunuz']]),y=[['um'],['sun'],['uz'],['sunuz']].filter(function(x){return x[0]!==k[1]});return['“'+k[0]+' … (şimdi, '+f[0]+'-)” Boşluğa hangisi gelir?',f[1]+k[1],y.map(function(x){return f[1]+x[0]})]}],
 ['gec',2,function(){var f=sc(TF)[0],v=dort(f),t=se(f)?'t':'d',k=sc([['Ben','m'],['Sen','n'],['Biz','k']]);return['“'+k[0]+' dün … ('+f+'-)” Boşluğa hangisi gelir?',f+t+v+k[1],DORT.filter(function(x){return x!==v}).map(function(x){return f+t+x+k[1]})]}]],
A2:[['gel',2,function(){var f=sc(TF.filter(function(x){return !un(x[0])&&x[0]!=='git'}))[0],e=iki(f)==='e',o=f+(e?'ecek':'acak');return['“O yarın … ('+f+'-)” Boşluğa hangisi gelir?',o,[f+(e?'acak':'ecek'),f+(se(f)?'t':'d')+dort(f),f+'m'+dort(f)+'ş']]}],
 ['mis',2,function(){var f=sc(TF)[0],v=dort(f);return['“'+f+'-” fiilinin duyulan geçmiş zamanı (o) hangisidir?',f+'m'+v+'ş',DORT.filter(function(x){return x!==v}).map(function(x){return f+'m'+x+'ş'})]}],
 ['gen',2,function(){var f=sc(TF);return['“O her gün … ('+f[0]+'-)” Boşluğa hangisi gelir?',f[2],[f[1],f[0]+'m'+dort(f[0])+'ş',f[0]+(se(f[0])?'t':'d')+dort(f[0])]]}],
 ['iye',2,function(){var a=sc(TI),w=a[0],g=a[1]||w,v=dort(w),k=sc([['Benim','m'],['Senin','n']]),o=un(w)?w+k[1]:g+v+k[1];return['“'+k[0]+' … ('+w+')” Boşluğa hangisi gelir?',o,un(w)?[w+(k[1]==='m'?'n':'m'),w+'s'+v,w+'m'+v+'z']:[g+v+(k[1]==='m'?'n':'m'),g+v,g+v+'m'+v+'z']]}],
 ['meli',2,function(){var f=sc(TF)[0],e=iki(f)==='e';return['“O … ('+f+'-, gereklilik)” Boşluğa hangisi gelir?',f+(e?'meli':'malı'),[f+(e?'malı':'meli'),f+(e?'mali':'melı'),f+'m'+dort(f)+'ş']]}]],
B1:[['sif',2,function(){var f=sc(TF.filter(function(x){return !un(x[0])&&x[0]!=='git'}))[0],a=iki(f);return['“'+f+'-” fiilinin sıfat-fiil (-an/-en) biçimi hangisidir?',f+a+'n',[f+(a==='e'?'an':'en'),f+a+'r'+a+'k',f+'m'+a+'k']]}],
 ['zar',2,function(){var f=sc(TF.filter(function(x){return !un(x[0])&&x[0]!=='git'}))[0],v=dort(f);return['“'+f+'-” fiilinin “-ınca” zarf-fiili hangisidir?',f+v+'nc'+iki(f),DORT.filter(function(x){return x!==v}).map(function(x){return f+x+'nc'+(INCE.indexOf(x)>=0?'e':'a')})]}]]
};
/* ---------- Ingilizce: yalin,2. hal,3. hal,anlam ---------- */
var EF=L('go,went,gone,gitmek;see,saw,seen,görmek;eat,ate,eaten,yemek yemek;write,wrote,written,yazmak;take,took,taken,almak;give,gave,given,vermek;come,came,come,gelmek;speak,spoke,spoken,konuşmak;drink,drank,drunk,içmek;swim,swam,swum,yüzmek;begin,began,begun,başlamak;break,broke,broken,kırmak;choose,chose,chosen,seçmek;drive,drove,driven,araba sürmek;fly,flew,flown,uçmak;know,knew,known,bilmek;forget,forgot,forgotten,unutmak;buy,bought,bought,satın almak;bring,brought,brought,getirmek;think,thought,thought,düşünmek;teach,taught,taught,öğretmek;catch,caught,caught,yakalamak;find,found,found,bulmak;make,made,made,yapmak;meet,met,met,buluşmak;sleep,slept,slept,uyumak;tell,told,told,anlatmak;sing,sang,sung,şarkı söylemek;wear,wore,worn,giymek;win,won,won,kazanmak;leave,left,left,ayrılmak;keep,kept,kept,saklamak;send,sent,sent,göndermek;spend,spent,spent,harcamak;build,built,built,inşa etmek;feel,felt,felt,hissetmek;hear,heard,heard,duymak;hold,held,held,tutmak;lose,lost,lost,kaybetmek;pay,paid,paid,ödemek;run,ran,run,koşmak;sell,sold,sold,satmak;stand,stood,stood,ayakta durmak;understand,understood,understood,anlamak;steal,stole,stolen,çalmak;grow,grew,grown,büyümek');
function edli(f){return f+(/e$/.test(f)?'d':'ed')}
function esli(f){return /(o|s|sh|ch|x)$/.test(f)?f+'es':/[^aeiou]y$/.test(f)?f.slice(0,-1)+'ies':f+'s'}
var IKI={swim:1,win:1,run:1,begin:1,forget:1};
function ing(f){return IKI[f]?f+f[f.length-1]+'ing':/[^e]e$/.test(f)?f.slice(0,-1)+'ing':f+'ing'}
var EC=L('child,children,çocuk;man,men,adam;woman,women,kadın;foot,feet,ayak;tooth,teeth,diş;mouse,mice,fare;city,cities,şehir;baby,babies,bebek;box,boxes,kutu;bus,buses,otobüs;knife,knives,bıçak;leaf,leaves,yaprak;story,stories,hikâye;watch,watches,saat;potato,potatoes,patates;person,people,kişi;country,countries,ülke;glass,glasses,bardak;wife,wives,eş;dish,dishes,tabak');
var ES=L('big,bigger,the biggest,büyük;small,smaller,the smallest,küçük;hot,hotter,the hottest,sıcak;easy,easier,the easiest,kolay;happy,happier,the happiest,mutlu;good,better,the best,iyi;bad,worse,the worst,kötü;fast,faster,the fastest,hızlı;heavy,heavier,the heaviest,ağır;long,longer,the longest,uzun;expensive,more expensive,the most expensive,pahalı;beautiful,more beautiful,the most beautiful,güzel;difficult,more difficult,the most difficult,zor;interesting,more interesting,the most interesting,ilginç;cheap,cheaper,the cheapest,ucuz;old,older,the oldest,yaşlı;young,younger,the youngest,genç;thin,thinner,the thinnest,ince');
var E1=['','one','two','three','four','five','six','seven','eight','nine','ten','eleven','twelve','thirteen','fourteen','fifteen','sixteen','seventeen','eighteen','nineteen'],E10=['','','twenty','thirty','forty','fifty','sixty','seventy','eighty','ninety'];
function es_(n){return n===100?'one hundred':n>100?'one hundred and '+es_(n-100):n<20?E1[n]:E10[Math.floor(n/10)]+(n%10?'-'+E1[n%10]:'')}
var EN={
A0:[['say',1,function(){var n=r(11,99);return['“'+n+'” İngilizcede nasıl yazılır?',es_(n),digerS(n).concat(n+2>99?98:n+2).map(es_)]}],
 ['cog',2,function(){var w=sc(EC),y=[w[0]+'s',w[0]+'es',w[0]+'ies',w[0]+"'s"].filter(function(x){return x!==w[1]});return['“'+w[0]+'” ('+w[2]+') kelimesinin çoğulu hangisidir?',w[1],y]}],
 ['be',1,function(){var k=sc([['I','am'],['She','is'],['He','is'],['We','are'],['They','are'],['You','are'],['My father','is'],['The books','are'],['Ali and Veli','are'],['It','is']]),s=sc(['at home','happy','in Ankara','ready','here','late']);return[k[0]+' ___ '+s+'.',k[1],['am','is','are','be'].filter(function(x){return x!==k[1]})]}]],
A1:[['3s',1,function(){var f=sc(EF)[0],k=sc(['She','He','My brother','The teacher','Ayşe']);return[k+' ___ every day. ('+f+')',esli(f),[f,ing(f),'to '+f]]}],
 ['ing',2,function(){var f=sc(EF.filter(function(x){return !/^(know|understand|hear|forget)$/.test(x[0])}))[0],k=sc([['They','are'],['She','is'],['I','am'],['We','are']]);return[k[0]+' ___ now. ('+f+')',k[1]+' '+ing(f),[k[1]+' '+f,esli(f),(k[1]==='is'?'are':'is')+' '+ing(f)]]}],
 ['neg',2,function(){var k=sc([['She',"doesn't"],['He',"doesn't"],['They',"don't"],['We',"don't"],['I',"don't"],['My mother',"doesn't"]]),f=sc(EF)[0];return[k[0]+' ___ '+f+' on Sundays.',k[1],[k[1]==="don't"?"doesn't":"don't","isn't","aren't"]]}],
 ['v2',2,function(){var f=sc(EF);return['“'+f[0]+'” ('+f[3]+') fiilinin geçmiş zamanı (2. hâli) hangisidir?',f[1],[edli(f[0]),f[2]===f[1]?f[0]:f[2],ing(f[0]),esli(f[0])]]}]],
A2:[['v3',2,function(){var f=sc(EF.filter(function(x){return x[2]!==x[1]}));return['I have ___ . ('+f[0]+')',f[2],[f[1],f[0]===f[2]?ing(f[0]):f[0],edli(f[0]),esli(f[0])]]}],
 ['kar',1,function(){var w=sc(ES),a=w[0];return['“'+w[0]+'” ('+w[3]+') sıfatının karşılaştırma biçimi hangisidir?',w[1],/^more/.test(w[1])?[a+'er','most '+a,'more '+a+'er']:['more '+a,w[2],'more '+w[1]]]}],
 ['ust',1,function(){var w=sc(ES),a=w[0];return['“En '+w[3]+'” nasıl söylenir? ('+a+')',w[2],/^the most/.test(w[2])?['the '+a+'est','more '+a,'the more '+a]:['the most '+a,'the '+w[1],w[1]]]}],
 ['did',2,function(){var f=sc(EF);return["She didn't ___ yesterday. ("+f[0]+')',f[0],[f[1]===f[0]?edli(f[0]):f[1],ing(f[0]),esli(f[0]),edli(f[0])]]}]],
B1:[['ed',2,function(){var n=sc([['The letter','send'],['The house','build'],['The car','sell'],['The cake','eat'],['The window','break'],['The book','write'],['The song','sing'],['The bike','steal'],['The keys','find'],['The money','spend']]),f=EF.filter(function(x){return x[0]===n[1]})[0],b=/(keys)$/.test(n[0])?'were':'was';return[n[0]+' ___ yesterday. ('+f[0]+', edilgen)',b+' '+f[2],[f[1],b+' '+ing(f[0]),b+' '+f[0],'has '+f[2]]]}],
 ['had',2,function(){var f=sc(EF);return['When I arrived, they had already ___. ('+f[0]+')',f[2],[f[1]===f[2]?f[0]:f[1],ing(f[0]),esli(f[0]),edli(f[0])]]}],
 ['if2',2,function(){var f=sc(EF);return['If she ___, I would be happy. ('+f[0]+')',f[1],['will '+f[0],esli(f[0]),'would '+f[0]]]}]],
B2:[['if3',3,function(){var f=sc(EF);return['If they had ___, everything would have been different. ('+f[0]+')',f[2],[f[1]===f[2]?f[0]:f[1],ing(f[0]),esli(f[0]),'been '+f[0]]]}],
 ['mod',3,function(){var f=sc(EF);return['She should have ___ earlier. ('+f[0]+')',f[2],[f[1]===f[2]?'to '+f[0]:f[1],ing(f[0]),esli(f[0]),'be '+f[0]]]}]],
C1:[['inv',3,function(){var f=sc(EF),y=f[2];return['Had she ___, I would have told you. ('+f[0]+')',y,[f[1]===y?f[0]:f[1],ing(f[0]),esli(f[0]),'been '+f[0]]]}]]
};
/* ---------- Arapca: uc harf, mazi orta hareke, muzari orta hareke, anlam, gecisli ---------- */
var A='َ',I='ِ',U='ُ',S='ْ';
var AF=L('ك,ت,ب,a,u,yazmak,1;د,ر,س,a,u,ders çalışmak,1;ذ,ه,ب,a,a,gitmek,0;ج,ل,س,a,i,oturmak,0;ف,ت,ح,a,a,açmak,1;د,خ,ل,a,u,girmek,0;خ,ر,ج,a,u,çıkmak,0;ش,ر,ب,i,a,içmek,1;ف,ه,م,i,a,anlamak,1;ل,ع,ب,i,a,oynamak,0;س,م,ع,i,a,işitmek,1;ض,ح,ك,i,a,gülmek,0;ر,ج,ع,a,i,dönmek,0;غ,س,ل,a,i,yıkamak,1;ط,ب,خ,a,u,pişirmek,1;ح,ف,ظ,i,a,ezberlemek,1;ع,م,ل,i,a,çalışmak,0;ر,ك,ب,i,a,binmek,1;ح,م,ل,a,i,taşımak,1;ج,م,ع,a,a,toplamak,1;ض,ر,ب,a,i,vurmak,1;ن,ظ,ر,a,u,bakmak,0;ق,ط,ف,a,i,koparmak,1').map(function(x){return{h:x.slice(0,3),m:x[3]==='a'?A:I,z:{a:A,i:I,u:U}[x[4]],t:x[5],g:x[6]==='1'}});
function maz(f,e){return f.h[0]+A+f.h[1]+f.m+f.h[2]+e}
function muz(f,p,e){return p+A+f.h[0]+S+f.h[1]+f.z+f.h[2]+e}
var ZM=[['أَنَا','ْتُ','أ',U],['أَنْتَ','ْتَ','ت',U],['أَنْتِ','ْتِ','ت','ِينَ'],['هُوَ',A,'ي',U],['هِيَ','َتْ','ت',U],['نَحْنُ','ْنَا','ن',U],['هُمْ','ُوا','ي','ُونَ'],['أَنْتُمْ','ْتُمْ','ت','ُونَ'],['هُنَّ','ْنَ','ي','ْنَ']];
var TZ={'أَنَا':'ben','أَنْتَ':'sen (erkek)','أَنْتِ':'sen (kadın)','هُوَ':'o (erkek)','هِيَ':'o (kadın)','نَحْنُ':'biz','هُمْ':'onlar (erkek)','أَنْتُمْ':'siz (erkek)','هُنَّ':'onlar (kadın)'};
var AI=L('كِتَاب,kitap,m;بَيْت,ev,m;قَلَم,kalem,m;بَاب,kapı,m;دَفْتَر,defter,m;كُرْسِيّ,sandalye,m;مَسْجِد,mescit,m;قَمَر,ay,m;سَيَّارَة,araba,f;مَدْرَسَة,okul,f;طَاوِلَة,masa,f;حَقِيبَة,çanta,f;غُرْفَة,oda,f;شَجَرَة,ağaç,f;زَهْرَة,çiçek,f;سَاعَة,saat,f');
var IY=[['ِي','benim'],['ُكَ','senin (erkek)'],['ُكِ','senin (kadın)'],['ُهُ','onun (erkek)'],['ُهَا','onun (kadın)'],['ُنَا','bizim'],['ُكُمْ','sizin'],['ُهُمْ','onların']];
function cek(gz,f,n){return gz?maz(f,ZM[n][1]):muz(f,ZM[n][2],ZM[n][3])}
function ceS(gz){return function(){var f=sc(AF),n=r(0,8),d=cek(gz,f,n),y=kar([0,1,2,3,4,5,6,7,8]).map(function(i){return cek(gz,f,i)}).filter(function(x){return x!==d});return['“'+maz(f,A)+'” ('+f.t+') fiilinin “'+ZM[n][0]+'” ('+TZ[ZM[n][0]]+') ile '+(gz?'mâzî (geçmiş)':'muzâri (şimdiki/geniş)')+' çekimi hangisidir?',d,y]}}
function emr(f){return(f.z===U?'اُ':'اِ')+f.h[0]+S+f.h[1]+f.z+f.h[2]+S}
var AR={
A0:[['isa',1,function(){var w=sc(AI),d=w[2]==='m'?'هَذَا':'هَذِهِ';return['“Bu bir '+w[1]+'” demek için boşluğa hangisi gelir? ___ '+w[0]+'ٌ',d,[w[2]==='m'?'هَذِهِ':'هَذَا','هَؤُلَاءِ','أَيْنَ']]}],
 ['cin',1,function(){var w=sc(AI);return['“'+w[0]+'ٌ” ('+w[1]+') kelimesinin cinsiyeti nedir?',w[2]==='m'?'Müzekker (eril)':'Müennes (dişil)',[w[2]==='m'?'Müennes (dişil)':'Müzekker (eril)','Cinsiyeti yoktur','İkisi de olur']]}],
 ['bel',2,function(){var w=sc(AI);return['“'+w[0]+'ٌ” ('+w[1]+') kelimesinin “الـ” takılı hâli hangisidir?','ال'+w[0]+'ُ',['ال'+w[0]+'ٌ',w[0]+'ُ',w[0]+'ٍ']]}]],
A1:[['muz',2,ceS(0)],
 ['iye',1,function(){var w=sc(AI.filter(function(x){return x[2]==='m'&&x[0].indexOf('ّ')<0})),n=r(0,7),d=IY[n];return['“'+w[0]+d[0]+'” ('+w[1]+') kelimesindeki zamir kime aittir?',d[1],kar(IY).map(function(x){return x[1]}).filter(function(x){return x!==d[1]})]}],
 ['iy2',2,function(){var w=sc(AI.filter(function(x){return x[2]==='m'&&x[0].indexOf('ّ')<0})),n=r(0,7);return['“'+w[1]+'” kelimesine “'+IY[n][1]+'” anlamı veren hangisidir?',w[0]+IY[n][0],kar(IY).filter(function(x){return x!==IY[n]}).map(function(x){return w[0]+x[0]})]}]],
A2:[['maz',2,ceS(1)],
 ['zam',2,function(){var f=sc(AF),n=r(0,8);return['“'+cek(1,f,n)+'” fiilinin öznesi hangi zamirdir?',ZM[n][0],kar(ZM).map(function(x){return x[0]}).filter(function(x){return x!==ZM[n][0]})]}],
 ['gel',2,function(){var f=sc(AF),k=muz(f,'أ',U);return['“'+maz(f,A)+'” ('+f.t+') fiilinden gelecek zaman (ben) hangisidir?','سَ'+k,['لَا '+k,maz(f,'ْتُ'),'مَا '+maz(f,'ْتُ')]]}]],
B1:[['emr',2,function(){var f=sc(AF);return['“'+maz(f,A)+'” ('+f.t+') fiilinin emri (sen, erkek) hangisidir?',emr(f),[muz(f,'ت',U),muz(f,'ي',S),maz(f,'ْتَ')]]}],
 ['lem',2,function(){var f=sc(AF);return['“لَمْ” edatından sonra hangisi gelir? ('+f.t+', o)',muz(f,'ي',S),[muz(f,'ي',U),muz(f,'ي',A),maz(f,A)]]}],
 ['len',2,function(){var f=sc(AF);return['“لَنْ” edatından sonra hangisi gelir? ('+f.t+', o)',muz(f,'ي',A),[muz(f,'ي',U),muz(f,'ي',S),maz(f,A)]]}],
 ['neh',2,function(){var f=sc(AF);return['“'+maz(f,A)+'” ('+f.t+') fiilinin yasaklama (sen, erkek) biçimi hangisidir?','لَا '+muz(f,'ت',S),['لَا '+muz(f,'ت',U),'لَمْ '+muz(f,'ت',S),'مَا '+maz(f,'ْتَ')]]}]],
B2:[['fai',2,function(){var f=sc(AF),h=f.h,d=h[0]+'َا'+h[1]+I+h[2]+'ٌ',m='مَ'+h[0]+S+h[1]+'ُو'+h[2]+'ٌ';return['“'+maz(f,A)+'” ('+f.t+') fiilinin ism-i fâili hangisidir?',d,[m,muz(f,'ي',U),maz(f,'ْتَ')]]}],
 ['mef',2,function(){var f=sc(AF.filter(function(x){return x.g})),h=f.h,d='مَ'+h[0]+S+h[1]+'ُو'+h[2]+'ٌ';return['“'+maz(f,A)+'” ('+f.t+') fiilinin ism-i mef’ûlü hangisidir?',d,[h[0]+'َا'+h[1]+I+h[2]+'ٌ',muz(f,'ي',U),emr(f)]]}],
 ['mec',3,function(){var f=sc(AF.filter(function(x){return x.g})),h=f.h,d=h[0]+U+h[1]+I+h[2]+A;return['“'+maz(f,A)+'” ('+f.t+') fiilinin mâzî meçhulü (edilgeni) hangisidir?',d,['يُ'+h[0]+S+h[1]+A+h[2]+U,muz(f,'ي',U),h[0]+'َا'+h[1]+I+h[2]+'ٌ']]}],
 ['me2',3,function(){var f=sc(AF.filter(function(x){return x.g})),h=f.h,d='يُ'+h[0]+S+h[1]+A+h[2]+U;return['“'+muz(f,'ي',U)+'” ('+f.t+') fiilinin muzâri meçhulü hangisidir?',d,[h[0]+U+h[1]+I+h[2]+A,muz(f,'ن',U),muz(f,'ي',S)]]}]],
C1:[['cf',3,function(){var f=sc(AF),n=r(0,8),g=r(0,1),d=cek(g,f,n);return['Hangisi “'+ZM[n][0]+'” zamirine uygun '+(g?'mâzî':'muzâri')+' fiildir? ('+f.t+')',d,kar(ZM.map(function(x,i){return cek(g,f,i)})).filter(function(x){return x!==d})]}],
 ['nem',3,function(){var f=sc(AF);return['“Onlar (erkek) yapmadı” anlamında “لَمْ” ile hangisi doğrudur? ('+f.t+')','لَمْ '+muz(f,'ي','ُوا'),['لَمْ '+muz(f,'ي','ُونَ'),'لَمْ '+maz(f,'ُوا'),'لَمْ '+muz(f,'ي',U)]]}]]
};
var K={ar:AR,turkce:TR,ingilizce:EN};
window.QV_DIL=function(d,l,yap){var o=[];(K[d][l]||[]).forEach(function(x){[1,2].forEach(function(n){var k='g'+d[0]+l+x[0]+n;o.push({id:k+':'+d,k:k,z:x[1],kd:'',cok:1,mk:function(){for(var t=0;t<12;t++){var q=x[2](),c=[q[1]];q[2].forEach(function(v){if(v&&c.length<4&&c.indexOf(v)<0)c.push(v)});if(c.length===4)return yap(k+':'+d,k,x[1],'',q[0],c,'')}return null}})})});return o};
window.QV_DIL.K=K})();
