/* ENESLER VERSE karakterleri: resimler verse/k (araclar/verse_karakter.py), kullanicinin kendi cizimleri.
   numara = 100 + karakter + 24*(baslik + 24*(aksesuar + 12*zemin)); 0-47 = karakter + 16*zemin */
(function(W){
/* resmin sayfadaki yeri: x, y, en, boy */
var K=[[55,52,183,199],[304,80,173,171],[541,64,186,187],[782,67,189,184],[59,308,175,182],[305,310,171,180],[555,304,158,186],[767,315,220,175],[54,552,185,181],[310,525,162,208],[532,558,204,175],[793,542,173,191],[60,781,173,192],[302,799,177,174],[550,775,169,198],[796,789,161,184]],
A=[[52,86,188,141],[299,65,182,182],[535,119,199,76],[781,77,195,160],[62,321,169,77],[330,307,121,181],[532,324,205,146],[790,322,176,152],[49,561,175,151],[292,577,196,126],[542,587,184,97],[777,564,202,145],[69,790,155,168],[299,795,182,157],[536,832,197,84],[803,790,153,169]],
/* orta x, tepe y, baslik eni, goz y, goz arasi, cene y, goz orta x, alt y */
C=[[147,90,124,156,61,214],[391,82,104,112,89,204],[635,82,126,150,68,205],[877,92,122,157,65,212],[147,322,128,384,62,452],[390,328,122,390,70,446],[634,324,122,391,67,455],[877,328,122,396,61,452],[147,570,134,638,60,700],[391,602,108,658,57,706],[634,562,126,625,60,700],[866,574,92,620,64,694],[146,812,118,880,60,934],[390,806,130,872,63,934],[634,820,132,880,60,928],[877,800,122,877,62,934]],
KA=['Tilki','Kurbağa','Penguen','Kedi','Ayı','Baykuş','Ördek','Koala','Kızıl Panda','Tavşan','Köpek','Dinozor','Kurt','Kaplan','Robot','Tembel Hayvan'],
/* baslik: ad, resim, tutma noktasi x y, olcu eni, oran, tepeden asagi */
H=[['Yok'],['Taç',0,147,208,140,.86,16],['Kulaklık',1,390,67,0,0,0],['Sihirbaz şapkası',3,878,212,100,.7,17],['Kedi kulağı',4,147,350,132,.98,3],['Parti şapkası',5,390,474,118,.62,13],['Korsan',6,635,400,142,1,0],['Fiyonk',7,878,392,172,.68,3],['Pervaneli şapka',8,140,690,132,1,27],['Çiçek tacı',9,390,640,168,.98,14],['Dedektif şapkası',11,868,684,132,1.02,27],['Bere',12,147,936,142,1.05,30],['Silindir şapka',13,390,926,122,.72,15]],
F=[['Yok'],['Güneş gözlüğü',2,635,158,92,1.1],['Kahraman maskesi',10,634.5,641,81,1.08],['Yuvarlak gözlük',14,635,873,96,1.08],['Atkı',15,876,826,0,0]],
Z=[['Mor','#a78bfa','#5b21b6'],['Mavi','#7cc4ff','#1d4ed8'],['Altın','#ffe27a','#e08a00'],['Turkuaz','#7ff0dd','#0f766e'],['Yeşil','#b5f07a','#2f8f3a'],['Turuncu','#ffc08a','#dd4b1a'],['Pembe','#ffc2da','#c81e6b'],['Kırmızı','#ff9d9d','#a3122f'],['Gece','#5b6cb8','#0f1633'],['Gün batımı','#ffd23f','#ff4d8d'],['Buz','#f4fbff','#7fb6de'],['Kömür','#7b8494','#15181f']];
function coz(n){n=+n||0;if(n<100){n%=48;return[n%16,0,0,Math.floor(n/16)]}n-=100;var a=[n%24,Math.floor(n/24)%24,Math.floor(n/576)%12,Math.floor(n/6912)%12];return[a[0]%16,a[1]%H.length,a[2]%F.length,a[3]]}
function kur(a){return 100+a[0]+24*(a[1]+24*(a[2]+12*a[3]))}
function g(n){return Math.round(n*100)/100}
function res(i,px,py,ax,ay,sx,sy){var r=A[i];return '<image href="verse/k/s'+i+'.webp" x="'+g(px+(r[0]-ax)*sx)+'" y="'+g(py+(r[1]-ay)*sy)+'" width="'+g(r[2]*sx)+'" height="'+g(r[3]*sy)+'" preserveAspectRatio="none"/>'}
/* resmin bir parcasi: sayfadaki kutu -> hedef kutu */
function prc(i,a,b,w,h,x,y,W2,H2){var r=A[i];return '<svg x="'+g(x)+'" y="'+g(y)+'" width="'+g(W2)+'" height="'+g(H2)+'" viewBox="'+a+' '+b+' '+w+' '+h+'" preserveAspectRatio="none"><image href="verse/k/s'+i+'.webp" x="'+r[0]+'" y="'+r[1]+'" width="'+r[2]+'" height="'+r[3]+'"/></svg>'}
/* kulaklik: iki yan yuzun kenarina, bant basin uzerine */
var KY=[82,86,76,73,78,79,73,76,83,72,76,50,74,79,80,80];
function kulak(k){var c=C[k],o=.8,ust=c[1]-(k===1?-8:9),sy=(Math.max(c[3]+16,c[1]+80)-ust)/120,e=KY[k],m=e-57*o+12*o,y=ust-2*sy,t='';
 if(k!==11)t+=prc(1,297,65,81,160,c[0]-m-81*o,y,81*o,160*sy);
 if(k===11)t='<circle cx="'+g(c[0]-m)+'" cy="'+g(y+9*sy)+'" r="6.5" fill="#8a5fb5" stroke="#2f1d4a" stroke-width="2.2"/>';
 return t+prc(1,378,65,24,60,c[0]-m-.6,y,2*m+1.2,60*sy)+prc(1,402,65,81,182,c[0]+m,y,81*o,182*sy)+prc(1,384,222,18,25,c[0]+m-18*o,y+157*sy,18*o+.5,25*sy)}
function bas(k,h){var c=C[k],x=H[h],s;if(!h)return'';if(x[1]===1)return kulak(k);
 /* kurbaga: gozler tepede, sapka gozlerin ustune oturur */
 if(k===1&&x[1]!==6){s=122*x[5]/x[4];return res(x[1],391,[0,93,0,96,86,92,0,85,95,87,98,97,94][h],x[2],x[3],s,s)}
 s=c[2]*x[5]/x[4];if(x[1]===6)return k===1?prc(6,530,322,210,94,391-108,94-80,216,97)+prc(6,634,420,56,54,435-30,112-27,60,56):res(6,c[0],c[3]-47*s,x[2],x[3],s,s);return res(x[1],c[0],c[1]+x[6]*c[2]/124,x[2],x[3],s,s)}
function yuz(k,f){var c=C[k],x=F[f],s;if(!f)return'';if(x[1]===15)return res(15,c[0],c[5]-3,x[2],843,.9,.8);s=c[4]*x[5]/x[4];return res(x[1],k===11?861:c[0],c[3]+1,x[2],x[3],s,s)}
/* karakter daireyi doldurur; sapka varsa tepesi cerceveden az tasacak kadar kuculur */
function boy(k,h){var r=K[k],t=r[1],m,x=/ y="(-?[\d.]+)"/g,yari=Math.max(C[k][0]-r[0],r[0]+r[2]-C[k][0]);while(m=x.exec(h.replace(/<image[^>]*><\/svg>/g,'')))t=Math.min(t,+m[1]);var H=r[1]+r[3]-t;return Math.max(.86,Math.min(1.2,122/yari,(h?262:226)/H))}
var sn=0;
/* s: kenar (px); 64 ve ustu katmanli ve hareketli cizilir */
function ciz(n,s){var a=coz(n),k=K[a[0]],z=Z[a[3]],i='qa'+(++sn),d=s>=64,cx=C[a[0]][0],alt=k[1]+k[3],V='<svg viewBox="0 0 256 256" aria-hidden="true">',SY=yuz(a[0],a[2]),S2=bas(a[0],a[1]),o=boy(a[0],S2),G='<g transform="translate(128 '+(o>1.02?251:252)+') scale('+g(o)+') translate('+-cx+' '+-alt+')">',
 KL='<clipPath id="'+i+'"><path d="M-60-90h376v218h-68a120 120 0 0 1-240 0h-68z"/></clipPath><g clip-path="url(#'+i+')">'+G,
 KR='<image href="verse/k/k'+a[0]+'.webp" x="'+k[0]+'" y="'+k[1]+'" width="'+k[2]+'" height="'+k[3]+'"/>',
 ST=a[2]===4?SY:'',S1=ST?'':SY,B='<i class="az" style="background:radial-gradient(circle at 34% 24%,'+z[1]+','+z[2]+' 88%)"></i>';
 return '<span class="av'+(d?' a3':'')+'" style="width:'+s+'px;height:'+s+'px'+(d?';--g:-'+(n*7%50)/10+'s':'')+'">'+(d?'<span class="a3i">'+B+'<span class="ak">'+V+KL+KR+ST+'</g></g></svg></span>'+(S1||S2?'<span class="as">'+V+G+S1+S2+'</g></svg></span>':'')+'</span>':B+V+KL+KR+ST+'</g></g>'+G+S1+S2+'</g></svg>')+'</span>'}
function r(n){return Math.floor(Math.random()*n)}
W.QV_AV={ciz:ciz,coz:coz,kur:kur,ad:[KA,H.map(function(x){return x[0]}),F.map(function(x){return x[0]}),Z.map(function(x){return x[0]})],kac:[16,H.length,F.length,Z.length],rast:function(){return kur([r(16),Math.random()<.85?1+r(H.length-1):0,Math.random()<.45?1+r(F.length-1):0,r(12)])}};
})(window);
