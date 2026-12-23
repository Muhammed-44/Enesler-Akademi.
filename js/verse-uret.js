/* ENESLER VERSE: sayisal sorular her yarismada yeni sayilarla kurulur. QV_URET(ders,'sinif.donem',yap) -> soru kayitlari */
(function(){
function r(a,b){return a+Math.floor(Math.random()*(b-a+1))}
function sc(a){return a[r(0,a.length-1)]}
function s(x){return String(Math.round(x*1000)/1000).replace('.',',').replace('-','−')}
var US='⁰¹²³⁴⁵⁶⁷⁸⁹',ALT='₀₁₂₃₄₅₆₇₈₉';
function us(n){return String(n).split('').map(function(c){return US[+c]}).join('')}
function alt(n){return String(n).split('').map(function(c){return ALT[+c]}).join('')}
function art(n){return n<0?' − '+(-n):' + '+n}
function obeb(a,b){return b?obeb(b,a%b):a}
function kesir(a,b){var g=obeb(a,b);return b/g===1?String(a/g):a/g+'/'+b/g}
/* her kural: [ad, zorluk, f] ; f -> [soru, dogru, [olasi yanlislar], birim] */
var K={
'matematik-9.1':[
 ['us',1,function(){var a=r(2,5),n=r(2,a===2?6:3);return[a+us(n)+' kaçtır?',Math.pow(a,n),[a*n,Math.pow(a,n)+a,Math.pow(a,n-1),a+n]]}],
 ['usc',2,function(){var a=r(2,7),m=r(2,6),n=r(2,6);return[a+us(m)+' · '+a+us(n)+' işleminin sonucu hangisidir?',a+us(m+n),[a+us(m*n),a*a+us(m+n),a+us(Math.abs(m-n)+1),a*a+us(m*n)]]}],
 ['kok',1,function(){var a=r(4,15);return['√'+a*a+' kaçtır?',a,[a+1,a-1,a*2,a+2]]}],
 ['denk',1,function(){var a=r(2,9),x=r(-6,9),b=r(1,12);return[a+'x + '+b+' = '+s(a*x+b)+' ise x kaçtır?',x,[x+1,x-1,-x||2,x+3]]}],
 ['mut',2,function(){var a=r(1,9),b=r(2,9);return['∣x − '+a+'∣ = '+b+' denkleminin köklerinin toplamı kaçtır?',2*a,[2*b,a+b,a,0]]}],
 ['fon',1,function(){var a=r(2,6),b=r(1,9),x=r(2,7);return['f(x) = '+a+'x − '+b+' ise f('+x+') kaçtır?',a*x-b,[a*x+b,a*(x-b),a+x-b,a*x]]}],
 ['esit',3,function(){var a=r(2,5),x=r(2,8),b=r(1,9);return[a+'x − '+b+' < '+(a*x-b+1)+' eşitsizliğini sağlayan en büyük tam sayı kaçtır?',x,[x+1,x-1,x+2,x-2]]}]],
'matematik-9.2':[
 ['pis',2,function(){var u=sc([[3,4,5],[5,12,13],[8,15,17],[7,24,25]]),k=u[0]<6?r(1,4):1;return['Dik kenarları '+u[0]*k+' ve '+u[1]*k+' olan dik üçgenin hipotenüsü kaçtır?',u[2]*k,[u[2]*k+1,(u[0]+u[1])*k,u[2]*k-1,u[2]*k+3]]}],
 ['ort',1,function(){var o=r(5,15),a=r(1,4),b=r(1,4);return[[o-a,o+b,o+a,o-b].join(', ')+' sayılarının ortalaması kaçtır?',o,[o+1,o-1,o+2,o*2]]}],
 ['med',2,function(){var m=r(8,14),d=[m-r(4,6),m-r(1,3),m,m+r(1,3),m+r(4,6)];return[[d[3],d[0],d[4],d[2],d[1]].join(', ')+' veri grubunun ortancası (medyanı) kaçtır?',m,[d[1],d[3],d[4],d[0]]]}],
 ['ola',2,function(){var a=r(2,6),b=r(2,6);return['Torbada '+a+' kırmızı, '+b+' mavi bilye var. Çekilen bilyenin kırmızı olma olasılığı kaçtır?',kesir(a,a+b),[a===b?'1/4':kesir(b,a+b),'1/'+(a+b),'1/'+(a+b+1),(a+b)+'/'+(a+b+1)]]}],
 ['ben',3,function(){var k=r(2,5),a=r(2,9);return['Benzerlik oranı '+k+' olan iki üçgenden küçüğünün alanı '+a+' ise büyüğünün alanı kaçtır?',a*k*k,[a*k,a+k,a*k*k+a,a*k*2+1]]}]],
'matematik-10.1':[
 ['ebob',2,function(){var g=r(3,9),p=sc([[2,3],[3,4],[2,5],[3,5],[4,5]]);return[g*p[0]+" ve "+g*p[1]+' sayılarının en büyük ortak böleni kaçtır?',g,[g*2,g*p[0]*p[1],g+1,1]]}],
 ['ekok',2,function(){var g=r(2,6),p=sc([[2,3],[3,4],[2,5],[3,5]]);return[g*p[0]+" ve "+g*p[1]+' sayılarının en küçük ortak katı kaçtır?',g*p[0]*p[1],[g,g*g*p[0]*p[1],g*p[0]*p[1]*2,g*(p[0]+p[1])]]}],
 ['bol',3,function(){var a=r(2,4),b=r(1,2),n=Math.pow(2,a)*Math.pow(3,b);return[n+' sayısının kaç pozitif böleni vardır?',(a+1)*(b+1),[a*b,(a+1)*(b+1)-1,a+b,(a+1)*(b+1)+2]]}],
 ['alan',1,function(){var a=r(3,12)*2,h=r(3,11);return['Tabanı '+a+', yüksekliği '+h+' olan üçgenin alanı kaçtır?',a*h/2,[a*h,a+h,a*h/2+a,a*h/2-h]]}],
 ['sin',3,function(){var a=r(2,7)*2,b=r(2,7)*2;return['İki kenarı '+a+' ve '+b+', aralarındaki açı 30° olan üçgenin alanı kaçtır?',a*b/4,[a*b/2,a*b,a*b/4+2,a+b]]}]],
'matematik-10.2':[
 ['kom',2,function(){var n=r(5,9);return[n+' kişiden 2 kişi kaç farklı şekilde seçilir?',n*(n-1)/2,[n*(n-1),n*2,n*(n-1)/2+n,n*n]]}],
 ['per',2,function(){var n=r(3,5),f=[0,1,2,6,24,120];return[n+' farklı kitap bir rafa kaç farklı şekilde dizilir?',f[n],[n*n,f[n]*2,f[n]-n,n*2]]}],
 ['car',1,function(){var a=r(3,8),b=r(2,7);return[a+' gömlek ve '+b+' pantolonla kaç farklı kıyafet oluşturulur?',a*b,[a+b,a*b+1,a*b-b,a*a]]}],
 ['uz',2,function(){var u=sc([[3,4,5],[6,8,10],[5,12,13]]),x=r(0,4),y=r(0,4);return['A('+x+', '+y+') ve B('+(x+u[0])+', '+(y+u[1])+') noktaları arasındaki uzaklık kaçtır?',u[2],[u[2]+1,u[0]+u[1],u[2]-2,u[1]+1]]}],
 ['egim',2,function(){var m=r(2,6),x=r(0,4),d=r(1,4),y=r(0,5);return['('+x+', '+y+') ve ('+(x+d)+', '+(y+m*d)+') noktalarından geçen doğrunun eğimi kaçtır?',m,[-m,m+1,'1/'+m,m*2]]}],
 ['kar',3,function(){var a=r(1,6),b=r(1,6);return['x²'+art(-(a+b)).replace(/(\d+)$/,'$1x')+art(a*b)+' = 0 denkleminin köklerinin çarpımı kaçtır?',a*b,[a+b,-(a*b),a*b+1,a*b*2+1]]}]],
'matematik-11.1':[
 ['ic',1,function(){var n=r(5,12);return[n+' kenarlı çokgenin iç açılarının toplamı kaç derecedir?',(n-2)*180,[n*180,(n-1)*180,(n-3)*180,360]]}],
 ['kos',2,function(){var n=r(5,12);return[n+' kenarlı çokgenin köşegen sayısı kaçtır?',n*(n-3)/2,[n*(n-1)/2,n*(n-3),n*2,n-3]]}],
 ['yam',2,function(){var a=r(3,9),b=a+2*r(1,4),h=r(2,8);return['Tabanları '+a+' ve '+b+', yüksekliği '+h+' olan yamuğun alanı kaçtır?',(a+b)*h/2,[(a+b)*h,a*b,(a+b)*h/2+h,(a+b)+h]]}],
 ['rad',2,function(){var x=sc([[2,90],[3,60],[4,45],[6,30],[5,36],[9,20],[10,18],[12,15]]);return['π/'+x[0]+' radyan kaç derecedir?',x[1],[x[1]*2,x[1]+15,180-x[1],x[1]+10],'°']}],
 ['esk',2,function(){var a=r(2,8)*2,b=r(2,8)*2;return['Köşegenleri '+a+' ve '+b+' olan eşkenar dörtgenin alanı kaçtır?',a*b/2,[a*b,a+b,a*b/4,a*b/2+a]]}]],
'matematik-11.2':[
 ['log',1,function(){var a=sc([2,3,5]),n=r(2,a===2?7:4);return['log'+alt(a)+' '+Math.pow(a,n)+' kaçtır?',n,[n+1,n-1,a*n,n+2]]}],
 ['ust',2,function(){var a=r(2,5),n=r(3,5),b=r(1,2);return[a+'ˣ⁺'+us(b)+' = '+Math.pow(a,n)+' ise x kaçtır?',n-b,[n,n+b,n-b+1===n?n+3:n-b+1,n+4]]}],
 ['bil',2,function(){var a=r(2,5),b=r(1,7),x=r(2,6);return['f(x) = x + '+b+' ve g(x) = '+a+'x ise (f∘g)('+x+') kaçtır?',a*x+b,[a*(x+b),a*x-b,a+x+b,a*x]]}],
 ['bak',3,function(){var n=r(3,6),b=r(1,5)*100;return['Her saat ikiye bölünen '+b+' bakteri '+n+' saat sonra kaç olur?',b*Math.pow(2,n),[b*2*n,b*Math.pow(2,n-1),b*Math.pow(2,n+1),b*n]]}]],
'matematik-12.1':[
 ['ar',2,function(){var a=r(2,9),d=r(2,7),n=r(8,15);return['İlk terimi '+a+', ortak farkı '+d+' olan aritmetik dizinin '+n+'. terimi kaçtır?',a+(n-1)*d,[a+n*d,a+(n-2)*d,a*d+n,n*d]]}],
 ['ge',2,function(){var a=r(1,5),q=r(2,3),n=r(4,5);return['İlk terimi '+a+', ortak çarpanı '+q+' olan geometrik dizinin '+n+'. terimi kaçtır?',a*Math.pow(q,n-1),[a*Math.pow(q,n),a*Math.pow(q,n-2),a+q*(n-1),a*q*n]]}],
 ['top',3,function(){var n=r(10,40);return['1 + 2 + 3 + … + '+n+' toplamı kaçtır?',n*(n+1)/2,[n*(n-1)/2,n*n,n*(n+1),n*(n+1)/2+n+1]]}],
 ['pol',1,function(){var a=r(2,7),b=r(1,9),x=r(1,4);return['P(x) = x² + '+a+'x − '+b+' ise P('+x+') kaçtır?',x*x+a*x-b,[x*x+a*x+b,x*x-a*x-b,a*x-b,x*x+a*x]]}],
 ['cev',1,function(){var a=r(3,8)*20;return[a+'° merkez açının gördüğü yayı gören çevre açı kaç derecedir?',a/2,[a,180-a/2,a/2+10,a/2-10],'°']}]],
'matematik-12.2':[
 ['tur',2,function(){var n=r(2,4),x=r(1,3);if(x===1&&n===2)x=4;return['f(x) = x'+us(n)+" ise f'("+x+') kaçtır?',n*Math.pow(x,n-1),[Math.pow(x,n)+(n===x?1:0),n*x+1,n*Math.pow(x,n),n*Math.pow(x,n-1)+2]]}],
 ['tur2',2,function(){var a=r(2,6),b=r(2,9),x=r(1,4);return['f(x) = '+a+'x² + '+b+"x ise f'("+x+') kaçtır?',2*a*x+b,[a*x+b,2*a*x,a*x*x+b*x,2*a*x+b+1]]}],
 ['lim',1,function(){var a=r(2,8),b=r(1,9);return['x, '+a+"’e yaklaşırken x + "+b+' ifadesinin limiti kaçtır?'.replace('’e','’e'),a+b,[a*b+1,b,a,a+b+2]]}],
 ['lim2',3,function(){var a=r(2,9);return['x, '+a+' sayısına yaklaşırken (x² − '+a*a+')/(x − '+a+') ifadesinin limiti kaçtır?',2*a,[a,0,a*a,2*a+1]]}],
 ['sil',2,function(){var a=r(2,6),h=r(2,9);return['Yarıçapı '+a+', yüksekliği '+h+' olan silindirin hacmi kaçtır?',a*a*h+'π',[2*a*h+'π',a*h+'π',a*a*h*2+'π',(a*a*h+a)+'π']]}]],
'fizik-9.1':[
 ['bil',1,function(){var a=r(3,15),b=r(2,a-1);return['Zıt yönlü '+a+' N ve '+b+' N büyüklüğündeki iki kuvvetin bileşkesi kaç N’dur?',a-b,[a+b,a,b+1,a-b+2]]}],
 ['dik',2,function(){var u=sc([[3,4,5],[6,8,10],[5,12,13],[9,12,15],[8,15,17]]);return['Birbirine dik '+u[0]+' N ve '+u[1]+' N büyüklüğündeki iki kuvvetin bileşkesi kaç N’dur?',u[2],[u[0]+u[1],u[1]-u[0],u[2]+1,u[2]+3]]}]],
'fizik-9.2':[
 ['bas',2,function(){var a=r(2,9),p=r(3,12)*5;return[a*p+' N ağırlığındaki cisim '+a+' m² yüzeye oturuyor. Yaptığı basınç kaç Pa’dır?',p,[a*p,p+a,a*p*a,p*2]]}],
 ['isi',3,function(){var m=r(1,6),d=r(1,5)*10;return[m+' kg suyun sıcaklığını '+d+' °C artırmak için kaç kcal ısı gerekir? (c = 1 kcal/kg·°C)',m*d,[d,m+d,m*d*2,m*d+10]]}]],
'fizik-10.1':[
 ['yol',1,function(){var v=r(3,30),t=r(3,12);return[v+' m/s sabit hızla giden araç '+t+' saniyede kaç metre yol alır?',v*t,[v+t,v*t+v,v*t-t,v*t*2]]}],
 ['hiz',2,function(){var a=r(2,6),t=r(3,9);return['Durgun hâlden '+a+' m/s² ivmeyle hızlanan aracın '+t+' saniye sonraki hızı kaç m/s’dir?',a*t,[a+t,a*t*t/2,a*t+a,a*t*2]]}],
 ['cev',2,function(){var k=r(2,8)*5;return[s(k*3.6)+' km/h kaç m/s’dir?',k,[k*3.6,k*2,k+5,k-5]]}],
 ['is',1,function(){var f=r(4,25),x=r(2,9);return[f+' N’luk kuvvet cismi kuvvet yönünde '+x+' m götürürse kaç joule iş yapar?',f*x,[f+x,f*x*2,f*x+f,f*x-x]]}],
 ['kin',3,function(){var m=r(1,6)*2,v=r(2,9);return['Kütlesi '+m+' kg, hızı '+v+' m/s olan cismin kinetik enerjisi kaç J’dür?',m*v*v/2,[m*v,m*v*v,m*v/2,m*v*v/2+m]]}]],
'fizik-10.2':[
 ['ohm',1,function(){var i=r(2,9),d=r(2,9);return[i*d+' V’luk üretece bağlı '+d+' Ω’luk dirençten kaç A akım geçer?',i,[i*d*d,i+1,d+i*d,i+3]]}],
 ['ser',1,function(){var a=r(2,20),b=r(2,20);return[a+' Ω ve '+b+' Ω’luk dirençler seri bağlanırsa eş değer direnç kaç Ω olur?',a+b,[a*b,Math.abs(a-b)+1,a+b+2,a+b-1]]}],
 ['par',3,function(){var p=sc([[3,6,2],[4,12,3],[6,12,4],[10,15,6],[5,20,4],[8,24,6],[20,30,12]]);return[p[0]+' Ω ve '+p[1]+' Ω’luk dirençler paralel bağlanırsa eş değer direnç kaç Ω olur?',p[2],[p[0]+p[1],p[1]-p[0],p[2]+1,p[0]*p[1]]]}],
 ['dal',2,function(){var l=r(2,9),f=r(2,12);return['Dalga boyu '+l+' m, frekansı '+f+' Hz olan dalganın hızı kaç m/s’dir?',l*f,[l+f,l*f+l,l*f*2,l*f-f]]}]],
'fizik-11.1':[
 ['iv',1,function(){var m=r(2,9),a=r(2,9);return[m+' kg kütleli cisme '+m*a+' N net kuvvet etki ederse ivmesi kaç m/s² olur?',a,[a+1,m*a*m,a+m,a*2+1]]}],
 ['ser',2,function(){var t=r(2,8);return['Durgun hâlden serbest bırakılan cismin '+t+' saniye sonraki hızı kaç m/s’dir? (g = 10 m/s²)',10*t,[5*t*t+(t===2?5:0),5*t,10*t+10,10+t]]}],
 ['yuk',3,function(){var t=r(1,6);return[5*t*t+' m yükseklikten serbest bırakılan cisim kaç saniyede yere düşer? (g = 10 m/s²)',t,[t+1,t*2+1,t*5+2,t+3]]}]],
'fizik-11.2':[
 ['tra',2,function(){var k=r(2,6),n=r(2,8)*50,v=r(2,12)*10;return['Primeri '+n*k+', sekonderi '+n+' sarımlı transformatöre '+v*k+' V verilirse çıkış gerilimi kaç V olur?',v,[v*k*k,v*k,v+10,v*2+5]]}],
 ['el',3,function(){var q=r(2,6),e=r(3,12)*10;return['Elektrik alanı '+e+' N/C olan noktadaki '+q+' C’luk yüke etki eden kuvvet kaç N’dur?',q*e,[q+e,e,q*e+e,q*e*2]]}]],
'fizik-12.1':[
 ['mom',1,function(){var m=r(2,12),v=r(2,12);return['Kütlesi '+m+' kg, hızı '+v+' m/s olan cismin momentumu kaç kg·m/s’dir?',m*v,[m+v,m*v*v+1,m*v+m,m*v-v]]}],
 ['tor',1,function(){var f=r(4,25),d=r(2,6);return[f+' N’luk kuvvet dönme eksenine '+d+' m uzaktan dik uygulanırsa tork kaç N·m olur?',f*d,[f+d,f*d*d+1,f*d+f,f*d-d]]}],
 ['ver',2,function(){var a=sc([100,200,400,500]),y=r(3,9)*10;return[a+' J enerji alıp '+a*y/100+' J yararlı iş yapan makinenin verimi yüzde kaçtır?',y,[100-y===y?y+5:100-y,y+10,y-10,y+3]]}],
 ['itm',2,function(){var f=r(5,20),t=r(2,8);return[f+' N’luk kuvvet '+t+' s etki ederse itme kaç N·s olur?',f*t,[f+t,f*t+t,f*t*2,f*t-f]]}]],
'fizik-12.2':[
 ['yar',3,function(){var n=r(2,4),m=r(1,5)*Math.pow(2,n+1),t=r(2,9);return['Yarılanma süresi '+t+' gün olan '+m+' g maddeden '+t*n+' gün sonra kaç gram kalır?',m/Math.pow(2,n),[m/2,m/n===m/Math.pow(2,n)?m/n+1:Math.round(m/n)+1,m/Math.pow(2,n+1),m/Math.pow(2,n)+3]]}]],
'kimya-9.1':[
 ['not',1,function(){var p=r(6,30),n=p+r(0,6);return['Atom numarası '+p+', kütle numarası '+(p+n)+' olan atomun nötron sayısı kaçtır?',n,[p===n?p+1:p,p+n,n+2,n-3]]}],
 ['iyon',2,function(){var p=sc([[11,'Na⁺',10],[12,'Mg²⁺',10],[13,'Al³⁺',10],[17,'Cl⁻',18],[16,'S²⁻',18],[19,'K⁺',18],[20,'Ca²⁺',18],[8,'O²⁻',10],[9,'F⁻',10]]);return['Atom numarası '+p[0]+' olan '+p[1]+' iyonunun elektron sayısı kaçtır?',p[2],[p[0],p[2]+3,p[2]-2,p[2]+5]]}]],
'kimya-10.1':[
 ['mol',2,function(){var m=sc([['H₂O',18],['CO₂',44],['CH₄',16],['NaOH',40],['O₂',32],['NH₃',17]]),n=r(2,6);return[n*m[1]+' g '+m[0]+' kaç moldür? ('+m[0]+': '+m[1]+' g/mol)',n,[n+1,n*2+1,n-1,n+4]]}],
 ['kut',2,function(){var m=sc([['H₂O',18],['CO₂',44],['CH₄',16],['NaOH',40],['O₂',32],['NH₃',17]]),n=r(2,5);return[n+' mol '+m[0]+' kaç gramdır? ('+m[0]+': '+m[1]+' g/mol)',n*m[1],[m[1],n+m[1],n*m[1]*2,n*m[1]+m[1]]]}],
 ['boy',3,function(){var k=r(2,4),v=r(1,6),p=r(1,4);return['Sabit sıcaklıkta '+p+' atm basınçta '+k*v*2+' L olan gazın basıncı '+p*k+' atm yapılırsa hacmi kaç L olur?',v*2,[k*v*2,v*2*k*k,v*2+1,v*2+3]]}]],
'kimya-10.2':[
 ['mol',2,function(){var m=sc([.5,1,2,3,4]),v=r(2,6);return[s(m*v)+' mol madde içeren '+v+' litre çözeltinin derişimi kaç M’dir?',m,[m*v===m?m+2:m*v,m*2+.5,m+1,v+m*2]]}],
 ['yuz',2,function(){var y=r(1,8)*5,t=r(1,5)*100;return[t+' g çözeltide '+t*y/100+' g tuz varsa çözelti kütlece yüzde kaçlıktır?',y,[y*2,y+10,100-y,y+3]]}]],
'kimya-11.2':[
 ['ph',2,function(){var n=r(1,5);return[(n===1?'0,1':'0,'+Array(n).join('0')+'1')+' M HCl çözeltisinin pH değeri kaçtır?',n,[14-n,n+1,n+2,7]]}],
 ['poh',1,function(){var n=r(1,6);return['25 °C’de pH değeri '+n+' olan çözeltinin pOH değeri kaçtır?',14-n,[n,7,14+n,13-n===7?12:13-n]]}]],
'kimya-12.1':[['pil',3,function(){var a=sc([['Zn',-.76],['Fe',-.44],['Ni',-.25]]),c=sc([['Cu',.34],['Ag',.8]]);return['İndirgenme potansiyelleri '+a[0]+': '+s(a[1])+' V, '+c[0]+': '+s(c[1])+' V ise bu iki metalle kurulan pilin gerilimi kaç V’tur?',c[1]-a[1],[c[1]+a[1],a[1],c[1]-a[1]+.5,c[1]]]}]],
'kimya-12.2':[
 ['alk',2,function(){var n=r(2,9);return['Yapısında '+n+' karbon bulunan alkanın hidrojen sayısı kaçtır?',2*n+2,[2*n,2*n-2,n+2,4*n]]}],
 ['ake',2,function(){var n=r(3,9);return['Yapısında '+n+' karbon ve bir ikili bağ bulunan alkenin hidrojen sayısı kaçtır?',2*n,[2*n+2,2*n-2,n+1,4*n]]}]],
'biyoloji-10.2':[['en',2,function(){var a=r(1,9)*1000;return['Üreticilerde '+a+' kcal enerji varsa ikincil tüketicilere yaklaşık kaç kcal aktarılır (%10 kuralı)?',a/100,[a/10,a/1000,a/2,a/20]]}]],
'biyoloji-12.1':[
 ['mit',2,function(){var n=r(2,7);return['Bir hücre art arda '+n+' mitoz geçirirse kaç hücre oluşur?',Math.pow(2,n),[2*n+(n===2?2:0),Math.pow(2,n+1),n*n+1,Math.pow(2,n)-1]]}],
 ['kro',1,function(){var n=r(4,30);return['2n = '+2*n+' olan canlının gametinde kaç kromozom bulunur?',n,[2*n,4*n,n+2,n-1]]}]],
'biyoloji-12.2':[
 ['gam',3,function(){var h=sc([['AaBB',2],['AaBb',4],['AABbCc',4],['AaBbCc',8],['AABB',1],['AaBbCcDd',16],['AabbCc',4]]);return[h[0]+' genotipli birey kaç çeşit gamet oluşturur (genler bağımsız)?',h[1],[1,2,4,8,16,3].filter(function(x){return x!==h[1]})]}],
 ['dna',2,function(){var t={A:'T',T:'A',G:'C',C:'G'},d=[],i;for(i=0;i<5;i++)d.push(sc(['A','T','G','C']));function z(f){return d.map(f).join('')}return['DNA’nın bir zinciri '+d.join('')+' ise karşı zinciri hangisidir?',z(function(c){return t[c]}),[d.join(''),d.slice().reverse().join(''),z(function(c){return t[c]==='T'?'U':t[c]}),z(function(c){return{A:'G',G:'A',T:'C',C:'T'}[c]})]]}]]
};
window.QV_URET=function(d,b,yap){return(K[d+'-'+b]||[]).map(function(x){var k='u'+d[0]+b+x[0];return{id:k+':'+d,k:k,z:x[1],kd:'',cok:1,mk:function(){for(var n=0;n<9;n++){var q=x[2](),bi=q[3]||'';function y(v){return(typeof v==='number'?s(v):v)+bi}var c=[y(q[1])];q[2].sort(function(){return Math.random()-.5}).forEach(function(v){v=y(v);if(c.length<4&&c.indexOf(v)<0)c.push(v)});if(c.length===4)return yap(k+':'+d,k,x[1],'',q[0],c,'')}return null}}})};
window.QV_URET.K=K})();
