// "Kara Buz" avatar cercevesi (ozgun cizim): node araclar/cerceve_buz.js cikti.png -> sonra webp
const {chromium}=require('playwright');let t=7;const r=(a,b)=>{t=(t*16807)%2147483647;return a+(b-a)*t/2147483647};
const P=(a,c)=>`<path d="M${a.map(p=>p.join(' ')).join('L')}Z" class="${c}"/>`;
const fx=a=>a.map(([x,y])=>[512-x,y]),fy=a=>a.map(([x,y])=>[x,512-y]);
const buz=(x0,x1,y,h)=>{let d=`M${x0} ${y-5}`,x=x0;while(x<x1){const w=r(7,13),k=r(.3,1)*h;d+=`L${x} ${y+r(2,6)}L${x+w/2} ${y+k}`;x+=w}return `<path d="${d}L${x1} ${y+3}L${x1} ${y-5}Z" class="i"/>`};
let o='';const kose=[[34,150],[34,78],[78,34],[206,34],[188,70],[96,70],[70,96],[70,168]];
for(const f of [a=>a,fx])for(const g of [a=>a,fy])o+=P(g(f(kose)),'k');
const plaka=[[34,166],[70,186],[70,226],[52,244],[34,226]],orta=[[34,240],[50,256],[34,272]];
for(const f of [a=>a,fx]){for(const g of [a=>a,fy])o+=P(g(f(plaka)),'i');o+=P(f(orta),'k')}
const ic=[[84,190],[84,104],[104,84],[196,84],[190,98],[110,98],[98,110],[98,204]];
for(const f of [a=>a,fx])for(const g of [a=>a,fy])o+=P(g(f(ic)),'i');
const yan=[[84,206],[98,220],[98,292],[84,306]];for(const f of [a=>a,fx])o+=P(f(yan),'k');
o+=buz(112,190,99,24)+buz(322,400,99,24)+buz(84,190,478,28)+buz(322,428,478,28);
o+=`<text x="256" y="72" text-anchor="middle" textLength="104" lengthAdjust="spacingAndGlyphs" class="y">Enesler</text>`;
const yz=(R,q)=>[...Array(16)].map((_,i)=>{const a=i*Math.PI/8-Math.PI/2,k=i%2?R*q:R;return[256+k*Math.cos(a),446+k*Math.sin(a)]});
o+=P(yz(60,.78),'k')+P(yz(48,.78),'i')+P(yz(27,.78),'k')+P([[256,430],[268,446],[256,462],[244,446]],'i');
for(let i=0;i<20;i++){const x=r(6,30),y=r(120,400),z=r(2,6),a=r(0,6);const p=[0,1.9,3.1,4.6].map((q,j)=>[x+z*(j%2?.55:1.3)*Math.cos(a+q),y+z*(j%2?.55:1.3)*Math.sin(a+q)]);o+=P(p,'i')+P(fx(p),'i')}
const svg=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="1024" height="1024"><defs>
<linearGradient id="gi" x1="0" y1="0" x2=".4" y2="1"><stop offset="0" stop-color="#dff6ff"/><stop offset=".45" stop-color="#7fd0f7"/><stop offset="1" stop-color="#2f93d4"/></linearGradient>
<linearGradient id="gk" x1="0" y1="0" x2=".5" y2="1"><stop offset="0" stop-color="#4a5661"/><stop offset=".5" stop-color="#262d34"/><stop offset="1" stop-color="#101418"/></linearGradient>
<filter id="k" color-interpolation-filters="sRGB" x="-10%" y="-10%" width="120%" height="130%"><feTurbulence type="fractalNoise" baseFrequency=".05 .09" numOctaves="4" seed="4" result="n"/><feDiffuseLighting in="n" surfaceScale="4" lighting-color="#fff" result="l"><feDistantLight azimuth="235" elevation="52"/></feDiffuseLighting><feComposite in="l" in2="SourceGraphic" operator="in" result="m"/><feBlend in="SourceGraphic" in2="m" mode="multiply" result="b"/><feDropShadow in="b" dx="0" dy="2" stdDeviation="1.6" flood-color="#000" flood-opacity=".6"/></filter>
<filter id="b" color-interpolation-filters="sRGB" x="-10%" y="-10%" width="120%" height="130%"><feTurbulence type="fractalNoise" baseFrequency=".03 .06" numOctaves="4" seed="9" result="n"/><feDiffuseLighting in="n" surfaceScale="3" lighting-color="#fff" result="l"><feDistantLight azimuth="225" elevation="60"/></feDiffuseLighting><feComposite in="l" in2="SourceGraphic" operator="in" result="m"/><feBlend in="SourceGraphic" in2="m" mode="multiply" result="b"/><feDropShadow in="b" dx="0" dy="1.5" stdDeviation="1.4" flood-color="#03202f" flood-opacity=".7"/></filter></defs>
<style>@font-face{font-family:B;src:url(data:font/woff2;base64,${require('fs').readFileSync(__dirname+'/../fonts/baslik.woff2','base64')})}.y{font:800 46px B;fill:url(#gi);stroke:#0b1014;stroke-width:3;paint-order:stroke;filter:url(#b)}.k{fill:url(#gk);stroke:#6b7a86;stroke-width:1.6;filter:url(#k)}.i{fill:url(#gi);stroke:#d4f3ff;stroke-width:1.3;filter:url(#b)}.w{fill:#fff;opacity:.75}</style>${o}</svg>`;
(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:1024,height:1024}});await p.setContent('<body style="margin:0">'+svg);await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(300);await p.screenshot({path:process.argv[2],omitBackground:true});await b.close()})();
