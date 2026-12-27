// 8 palet: Adacayi'nin renklerini yalniz tarayicida cevirir, dosyalara dokunmaz. node pal.js 0,1
const {chromium}=require('playwright'),fs=require('fs');const F=fs.readFileSync('fakeP.js','utf8');
const P=[['Bordo – Şeftali','#500B0D','#A0A091','#E9C6A9','#F2EDE3'],['Zeytin – Krem','#46513A','#A6A58F','#E5DCC5','#F5F0E5'],['Lacivert – Bej','#182C45','#82909A','#E5D4B8','#F5F1E9'],['Kahverengi – Kum','#593D2B','#A58A70','#E4CFB3','#F4EBDD'],['Koyu Yeşil – Fildişi','#244638','#829487','#DCCFB6','#F4F1E8'],['Kiremit – Krem','#913F2D','#B99A83','#E8D1B9','#F6F0E7'],['Antrasit – Gri','#343638','#858585','#D6D1C9','#F1EFEB'],['Mürdüm – Pudra','#563746','#A68B91','#E5CFCB','#F5EEEA']];
const rgb=h=>[1,3,5].map(i=>parseInt(h.slice(i,i+2),16)/255),hx=a=>'#'+a.map(x=>Math.round(Math.min(1,Math.max(0,x))*255).toString(16).padStart(2,'0')).join('');
const hls=a=>{const M=Math.max(...a),m=Math.min(...a),l=(M+m)/2,d=M-m;if(!d)return[0,l,0];const s=l>.5?d/(2-M-m):d/(M+m);let h=M===a[0]?(a[1]-a[2])/d+(a[1]<a[2]?6:0):M===a[1]?(a[2]-a[0])/d+2:(a[0]-a[1])/d+4;return[h*60,l,s]};
const un=(h,l,s)=>{const f=n=>{const k=(n+h/30)%12,a=s*Math.min(l,1-l);return l-a*Math.max(-1,Math.min(k-3,9-k,1))};l=Math.min(1,Math.max(0,l));return hx([f(0),f(8),f(4)])},mix=(a,b,t)=>hx(rgb(a).map((x,i)=>x*(1-t)+rgb(b)[i]*t));
const kal=new Set(['#9c1c1c','#b42318','#b91c1c','#991b1b','#be123c','#7f1d1d','#9a2a1f','#e0242b']);
const cev=(c,p)=>{const x=c.slice(0,7).toLowerCase(),al=c.slice(7);if(kal.has(x))return c;const [h,l,s]=hls(rgb(x)),A=hls(rgb(p[1])),B=hls(rgb(p[2])),C=hls(rgb(p[3]));let r;
 if(h>60&&h<330)return c;
 if(h>=40&&s<.2)r=l<.4?un(B[0],l*.8,Math.min(.2,B[2]+.05)):un(B[0],B[1]+(l-.561),B[2]);
 else if(l>=.62&&h>=10)r=l>.9?p[4]:l>.782?mix(p[3],p[4],(l-.782)/.17):un(C[0],C[1]+(l-.782),C[2]);
 else if((h>330||h<10)&&s>=.7&&l>=.13)r=un(A[0],Math.max(A[1]*.75,A[1]+(l-.173)*(l>.173?.2:.9)),A[2]);
 else if(l<.3)r=un(A[0],l,Math.min(s,A[2]*.9));
 else r=mix(p[1],p[3],Math.min(.75,(l-.17)/.62));
 return r+al};
const say=new Set((fs.readFileSync('/home/user/enesler-akademi./js/tema-adacayi.css','utf8')+' #b5b4a7 #a09f92 #8a1a1c #3a0304 #3a0f0d #b1b0a4').match(/#[0-9a-f]{6}(?![0-9a-f])/gi).map(x=>x.toLowerCase()).filter(x=>{const [h,l,s]=hls(rgb(x));return s>.02&&!kal.has(x)}));
const boya=(t,p,hep)=>t.replace(/(#|%23)([0-9a-f]{6})([0-9a-f]{2})?(?![0-9a-f])/gi,(m,o,c,a)=>hep||say.has('#'+c.toLowerCase())?o+cev('#'+c+(a||''),p).slice(1):m);
const kon=(a,b)=>{const L=h=>rgb(h).map(x=>x<=.03928?x/12.92:((x+.055)/1.055)**2.4).reduce((t,x,i)=>t+x*[.2126,.7152,.0722][i],0),x=L(a),y=L(b);return((Math.max(x,y)+.05)/(Math.min(x,y)+.05)).toFixed(1)};
setTimeout(()=>{console.log('SURE');process.exit()},56000);
(async()=>{const b=await chromium.launch();await Promise.all(process.argv[2].split(',').map(async i=>{const p=P[i];console.log(p[0],'baslik/zemin',kon(p[1],p[2]),'yazi/zemin',kon(cev('#2c0e0d',p),p[2]),'acik yazi/dugme',kon(cev('#f0dccb',p),p[1]));
 for(const [W,H,G] of [[390,844,['dashboard','oyunlar','MENU']],[1366,768,['dashboard']]]){const c=await b.newContext({viewport:{width:W,height:H},deviceScaleFactor:W<700?2:1.5,serviceWorkers:'block',hasTouch:W<700,isMobile:W<700}),q=await c.newPage();q.setDefaultTimeout(9000);
 await c.route(/localhost:8765\/(\?.*)?$|tema-adacayi\.css|logo-bordo\.svg/,async r=>{const x=await r.fetch();return r.fulfill({response:x,body:boya(await x.text(),p,/tema-adacayi|logo-bordo/.test(r.request().url()))})});
 await c.addInitScript('if(window===top){'+F+';localStorage.setItem("enesler_theme","adacayi");document.addEventListener("DOMContentLoaded",()=>{const s=document.createElement("style");s.textContent="#eaIntro,#eaGuide,.ea-delbar{display:none!important}";document.head.appendChild(s)})}');
 await q.goto('http://localhost:8765/');await q.waitForTimeout(1200);await q.evaluate(()=>{const e=document.getElementById('fxSplash');if(e)e.click()}).catch(()=>{});await q.waitForTimeout(4200);
 for(const g of G){await q.evaluate(g=>{if(g==='MENU')return toggleMenu();document.body.classList.remove('open');showPage(g);scrollTo(0,0)},g);await q.waitForTimeout(1300);await q.screenshot({path:'pal/'+i+'_'+W+'_'+g+'.png'})}await c.close()}}));await b.close();process.exit()})().catch(e=>{console.log('COKTU',e.message.slice(0,300));process.exit()})
