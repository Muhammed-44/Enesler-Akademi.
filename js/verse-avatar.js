/* ENESLER VERSE karakterleri: resimler verse/k (araclar/verse_karakter.py), kullanicinin kendi cizimleri.
   numara = 100 + karakter + 24*(baslik + 24*(aksesuar + 12*zemin)); 0-47 = karakter + 16*zemin */
(function(W){
/* resmin sayfadaki yeri: x, y, en, boy */
var K=[[55,52,183,199],[304,80,173,171],[541,64,186,187],[782,67,189,184],[59,308,175,182],[305,310,171,180],[555,304,158,186],[767,315,220,175],[54,552,185,181],[310,525,162,208],[532,558,204,175],[793,542,173,191],[60,781,173,192],[302,799,177,174],[550,775,169,198],[796,789,161,184]],
A=[[52,86,188,141],[299,65,182,182],[535,119,199,76],[781,77,195,160],[62,321,169,77],[330,307,121,181],[532,324,205,109],[790,322,176,152],[49,561,175,151],[292,577,196,126],[542,587,184,97],[777,564,202,145],[69,790,155,168],[299,795,182,157],[536,832,197,84],[803,790,153,169]],
/* bas olcusu (resimden olculdu): orta x, tepe y, yarim en, goz y, goz arasi, cene y */
C=[[147,90,78,156,61,214],[391,84,74,112,89,204],[635,82,76,150,68,205],[877,91,79,157,65,212],[147,320,76,384,62,452],[390,330,80,390,70,446],[634,320,70,391,67,455],[877,328,76,396,61,452],[147,570,80,638,60,700],[391,600,64,658,57,706],[634,560,70,625,60,700],[869,574,62,620,64,694],[146,814,77,880,60,934],[390,806,79,872,63,934],[634,820,74,880,60,928],[877,799,80,877,62,934]],
KA=['Tilki','Kurbağa','Penguen','Kedi','Ayı','Baykuş','Ördek','Koala','Kızıl Panda','Tavşan','Köpek','Dinozor','Kurt','Kaplan','Robot','Tembel Hayvan'],
/* baslik: ad, resim, oturma noktasi x y, olcu eni, basin neresinde (0 tepe, 1 goz), oranin basa gore eni */
H=[['Yok'],['Taç',0,147,208,140,.3,.94],['Kulaklık',1],['Sihirbaz şapkası',3,878,209,195,.34,1.5],['Kedi kulağı',4,147,350,132,.05,0],['Parti şapkası',5,390,474,118,.24,.8],['Korsan',6,634,415,127,.4,.96],['Fiyonk',7,878,392,172,.04,0],['Pervaneli şapka',8,140,690,150,.42,1.04],['Çiçek tacı',9,390,693,196,.52,1.22,.6],['Dedektif şapkası',11,866,682,143,.36,.98],['Bere',12,147,934,142,.42,1.04],['Silindir şapka',13,390,924,182,.3,1.36]],
F=[['Yok'],['Güneş gözlüğü',2,635,158,92,1.1],['Kahraman maskesi',10,634.5,641,81,1.08],['Yuvarlak gözlük',14,635,873,96,1.08],['Atkı',15,876,826,0,0]],
Z=[['Mor','#a78bfa','#5b21b6'],['Mavi','#7cc4ff','#1d4ed8'],['Altın','#ffe27a','#e08a00'],['Turkuaz','#7ff0dd','#0f766e'],['Yeşil','#b5f07a','#2f8f3a'],['Turuncu','#ffc08a','#dd4b1a'],['Pembe','#ffc2da','#c81e6b'],['Kırmızı','#ff9d9d','#a3122f'],['Gece','#5b6cb8','#0f1633'],['Gün batımı','#ffd23f','#ff4d8d'],['Buz','#f4fbff','#7fb6de'],['Kömür','#7b8494','#15181f']];
function coz(n){n=+n||0;if(n<100){n%=48;return[n%16,0,0,Math.floor(n/16)]}n-=100;var a=[n%24,Math.floor(n/24)%24,Math.floor(n/576)%12,Math.floor(n/6912)%12];return[a[0]%16,a[1]%H.length,a[2]%F.length,a[3]]}
function kur(a){return 100+a[0]+24*(a[1]+24*(a[2]+12*a[3]))}
function g(n){return Math.round(n*100)/100}
function res(i,px,py,ax,ay,sx,sy){var r=A[i];return '<image href="verse/k/s'+i+'.webp?2" x="'+g(px+(r[0]-ax)*sx)+'" y="'+g(py+(r[1]-ay)*sy)+'" width="'+g(r[2]*sx)+'" height="'+g(r[3]*sy)+'" preserveAspectRatio="none"/>'}
/* resmin bir parcasi: sayfadaki kutu -> hedef kutu */
function prc(i,a,b,w,h,x,y,W2,H2){var r=A[i];return '<svg x="'+g(x)+'" y="'+g(y)+'" width="'+g(W2)+'" height="'+g(H2)+'" viewBox="'+a+' '+b+' '+w+' '+h+'" preserveAspectRatio="none"><image href="verse/k/s'+i+'.webp?2" x="'+r[0]+'" y="'+r[1]+'" width="'+r[2]+'" height="'+r[3]+'"/></svg>'}
/* kulaklik: yastiklar yuzun iki yanina, bant basin egrisine */
var KY=[78,82,76,78,78,82,70,78,82,64,72,52,77,79,82,80];
function kulak(k){var c=C[k],e=KY[k],o=.66,y=c[3]+(k===1?34:9),m=e-5,R=m+10,ust=c[1]-(k===1?2:5),d='M'+g(c[0]-R)+' '+g(y-20)+'C'+g(c[0]-R)+' '+g(ust-(y-ust)*.26)+' '+g(c[0]+R)+' '+g(ust-(y-ust)*.26)+' '+g(c[0]+R)+' '+g(y-20),
 b=function(r,w){return '<path d="'+d+'" fill="none" stroke="'+r+'" stroke-width="'+w+'" stroke-linecap="round"/>'},t=b('#2f1d4a',11.5)+b('#7d56b0',7.5)+'<path d="'+d+'" fill="none" stroke="#b48fe0" stroke-width="2" transform="translate(0 -1.6)"/>';
 if(k!==11)t+=prc(1,298,130,67,96,c[0]-m-33*o,y-48*o,67*o,96*o);else t+='<circle cx="'+g(c[0]-R)+'" cy="'+g(y-18)+'" r="6.5" fill="#8a5fb5" stroke="#2f1d4a" stroke-width="2.2"/>';
 return t+prc(1,384,130,99,120,c[0]+m-65*o,y-48*o,99*o,120*o)}
/* basin t derinligindeki yarim eni */
function yen(c,t){return c[2]*Math.sqrt(1-(1-t)*(1-t))}
function bas(k,h){var c=C[k],x=H[h],s,y;if(!h)return'';if(x[1]===1)return kulak(k);
 /* kurbaga: gozler tepede, sapka gozlerin ustune oturur */
 if(k===1){s=[0,92,0,116,156,66,122,64,108,132,108,112,122][h]/x[4];return res(x[1],391,[0,94,0,95,74,93,92,90,94,98,91,87,94][h],x[2],x[3],s,s*(x[7]||1))}
 if(!x[6])s=c[2]*(h===4?1.62:1.15)/x[4];else s=2*yen(c,x[5])*x[6]/x[4];
 return res(x[1],c[0],c[1]+x[5]*(c[3]-c[1]),x[2],x[3],s,s*(x[7]||1))}
function yuz(k,f){var c=C[k],x=F[f],s;if(!f)return'';if(x[1]===15)return res(15,c[0],c[5]-3,x[2],843,.9,.8);s=c[4]*x[5]/x[4];return res(x[1],k===11?861:c[0],c[3]+1,x[2],x[3],Math.min(s,(k===1?168:c[2]*2.04)/A[x[1]][2]),s)}
/* karakter daireyi doldurur; sapka varsa tepesi cerceveden az tasacak kadar kuculur */
function boy(k,h){var r=K[k],t=r[1],m,x=/ y="(-?[\d.]+)"/g,yari=Math.max(C[k][0]-r[0],r[0]+r[2]-C[k][0]);while(m=x.exec(h.replace(/<image[^>]*><\/svg>/g,'')))t=Math.min(t,+m[1]);var H=r[1]+r[3]-t;return Math.max(.86,Math.min(1.2,122/yari,(h?262:226)/H))}
var sn=0;
/* s: kenar (px); 64 ve ustu katmanli ve hareketli cizilir */
function ciz(n,s){var a=coz(n),k=K[a[0]],z=Z[a[3]],i='qa'+(++sn),d=s>=64,cx=C[a[0]][0],alt=k[1]+k[3],V='<svg viewBox="0 0 256 256" aria-hidden="true">',SY=yuz(a[0],a[2]),S2=bas(a[0],a[1]),o=boy(a[0],S2),G='<g transform="translate(128 '+(o>1.02?251:252)+') scale('+g(o)+') translate('+-cx+' '+-alt+')">',
 KL='<clipPath id="'+i+'"><path d="M-60-90h376v218h-68a120 120 0 0 1-240 0h-68z"/></clipPath><g clip-path="url(#'+i+')">'+G,
 KR='<image href="verse/k/k'+a[0]+'.webp?2" x="'+k[0]+'" y="'+k[1]+'" width="'+k[2]+'" height="'+k[3]+'"/>',
 ST=a[2]===4?SY:'',S1=ST?'':SY,B='<i class="az" style="background:radial-gradient(circle at 34% 24%,'+z[1]+','+z[2]+' 88%)"></i>';
 return '<span class="av'+(d?' a3':'')+'" style="width:'+s+'px;height:'+s+'px'+(d?';--g:-'+(n*7%50)/10+'s':'')+'">'+(d?'<span class="a3i">'+B+'<span class="ak">'+V+KL+KR+ST+'</g></g></svg></span>'+(S1||S2?'<span class="as">'+V+G+S1+S2+'</g></svg></span>':'')+'</span>':B+V+KL+KR+ST+'</g></g>'+G+S1+S2+'</g></svg>')+'</span>'}
function r(n){return Math.floor(Math.random()*n)}
W.QV_AV={ciz:ciz,coz:coz,kur:kur,ad:[KA,H.map(function(x){return x[0]}),F.map(function(x){return x[0]}),Z.map(function(x){return x[0]})],kac:[16,H.length,F.length,Z.length],rast:function(){return kur([r(16),Math.random()<.85?1+r(H.length-1):0,Math.random()<.45?1+r(F.length-1):0,r(12)])}};
})(window);
