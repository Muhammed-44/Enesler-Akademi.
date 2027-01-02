/* Yalniz color-mix bilmeyen eski tarayicida yuklenir (akilli tahta, iOS 16.1 ve oncesi): renkleri cihazda hesaplar, tema degisince yeniden kurar. */
(function(){var D=document,KM='color-mix(',L=[],V,C,M,el,ins=!CSS.supports('inset','0');
function son(t,i){for(var d=0;i<t.length;i++){var c=t.charAt(i);if(c==='(')d++;else if(c===')'&&!--d)return i}return -1}
function bol(t){var o=[],d=0,a=0;for(var i=0;i<t.length;i++){var c=t.charAt(i);if(c==='(')d++;else if(c===')')d--;else if(c===','&&!d){o.push(t.slice(a,i));a=i+1}}o.push(t.slice(a));return o}
/* var(--x) degerleri govdeden okunur; yoksa yedegi, o da yoksa null */
function ac(t,n){if(n>12)return null;for(var i;(i=t.lastIndexOf('var('))>-1;){var j=son(t,i+3);if(j<0)return null;var p=bol(t.slice(i+4,j)),k=p[0].trim(),v=V[k];if(v===undefined)v=V[k]=C.getPropertyValue(k).trim();if(!v){if(p.length<2)return null;v=p.slice(1).join(',')}if(v.indexOf('var(')>-1&&(v=ac(v,n+1))===null)return null;t=t.slice(0,i)+v+t.slice(j+1)}return t}
function renk(t){t=t.trim();if(!t||/currentcolor|inherit/i.test(t))return null;if(t==='transparent')return [0,0,0,0];el.style.color='';el.style.color=t;if(!el.style.color)return null;var m=getComputedStyle(el).color.match(/[\d.]+/g);return m&&m.length>2?[+m[0],+m[1],+m[2],m[3]===undefined?1:+m[3]]:null}
function yuz(t){t=t.trim();if(/^[\d.]+%$/.test(t))return parseFloat(t);var x=t.replace(/calc/g,'').replace(/%/g,'');if(!/^[\d.\s+\-*\/()]+$/.test(x))return null;try{return +Function('return '+x)()}catch(e){return null}}
function parca(t){t=t.trim();var m=/^(.*?)\s+([\d.]+%|calc\(.*\))$/.exec(t);return m?[m[1],yuz(m[2])]:[t,undefined]}
function kar(t){if(t in M)return M[t];return M[t]=(function(){var x=ac(t,0);if(x===null)return null;x=cev(x,1);if(x===null)return null;var a=bol(x);if(a.length!==3)return null;var A=parca(a[1]),B=parca(a[2]),p=A[1],q=B[1],c=renk(A[0]),d=renk(B[0]);
if(!c||!d||p===null||q===null)return null;if(p===undefined)p=q===undefined?50:100-q;if(q===undefined)q=100-p;var s=p+q;if(!s)return null;var k=s<100?s/100:1;p/=s;q/=s;var al=c[3]*p+d[3]*q,r=[0,1,2].map(function(i){return al?Math.round((c[i]*c[3]*p+d[i]*d[3]*q)/al):0});return 'rgba('+r.join(',')+','+(+(al*k).toFixed(3))+')'})()}
/* yazi rengine bagli acik tonlar: zeminde ve cizgide esdeger gri konur (siyah ya da beyaz yazinin %5'i = grinin %10'u). color: satirina dokunulmaz, yazi rengini ustten alir */
function gri(t,i,x){var m=/^in srgb,\s*currentcolor\s+([\d.]+)%,\s*transparent$/i.exec(x.trim());if(!m)return null;var a=t.slice(Math.max(t.lastIndexOf(';',i),t.lastIndexOf('{',i))+1,i).replace(/\/\*[\s\S]*?\*\//g,'');return /^\s*(color|--[\w-]*)\s*:/i.test(a)?null:'rgba(127,127,127,'+Math.min(1,m[1]/50).toFixed(3)+')'}
/* ic ice karisimlar icten disa cozulur; cozulemeyen oldugu gibi kalir, tarayici o satiri atlar */
function cev(t,hep){var son0=t.length;for(var i;(i=t.lastIndexOf(KM,son0))>-1;){var j=son(t,i+KM.length-1);if(j<0)return hep?null:t;var r=kar(t.slice(i+KM.length,j));if(r===null&&!hep)r=gri(t,i,t.slice(i+KM.length,j));if(r===null){if(hep)return null}else t=t.slice(0,i)+r+t.slice(j+1);if(!i)break;son0=i-1}return t}
function yon(t){return t.replace(/([;{\s])inset:([^;}!]+)(!important)?/g,function(_,a,v,o){o=o||'';var p=v.trim().split(/\s+(?![^(]*\))/),b=p[1]||p[0];return a+'top:'+p[0]+o+';right:'+b+o+';bottom:'+(p[2]||p[0])+o+';left:'+(p[3]||b)+o})}
function al(s){if(s.__es||s.__ek)return;s.__es=1;
if(s.tagName==='STYLE'){var t=s.textContent;if(t.indexOf(KM)>-1||ins&&t.indexOf('inset:')>-1)L.push({s:s,t:ins?yon(t):t})}
else if(s.rel==='stylesheet'&&s.href.indexOf(location.origin)===0)fetch(s.href).then(function(r){return r.text()}).then(function(t){if(t.indexOf(KM)<0&&!(ins&&t.indexOf('inset:')>-1))return;var k=D.createElement('style'),y=s.href.replace(/[^\/]*$/,'');k.__ek=1;s.parentNode.insertBefore(k,s.nextSibling);t=t.replace(/url\((["']?)(?!data:|https?:|#|\/)/g,'url($1'+y);L.push({s:k,t:ins?yon(t):t,l:s});kur()},function(){})}
var ku=0;function kur(){if(ku)return;ku=1;Promise.resolve().then(function(){ku=0;if(!D.body)return;
L=L.filter(function(x){if(x.l&&!x.l.isConnected){x.s.remove();return false}return x.s.isConnected});
if(!el){el=D.createElement('i');el.hidden=true;D.body.appendChild(el)}
L.forEach(function(x){if(x.s.textContent!==x.t)x.s.textContent=x.t;if(x.l)x.s.media=x.l.media});V={};M={};C=getComputedStyle(D.body);
var y=L.map(function(x){return cev(x.t)});L.forEach(function(x,i){if(y[i]!==x.t)x.s.textContent=y[i]});
try{window.dispatchEvent(new Event('resize'))}catch(e){}})}
function bak(){var n=L.length;[].forEach.call(D.querySelectorAll('style,link[rel=stylesheet]'),al);if(L.length!==n)kur()}
function bas(){bak();kur();new MutationObserver(bak).observe(D.head,{childList:true});new MutationObserver(function(m){if(m.some(function(x){return [].some.call(x.addedNodes,function(n){return n.tagName==='STYLE'||n.tagName==='LINK'})}))bak()}).observe(D.body,{childList:true});
var son1='';function im(){var h=D.documentElement;return [h.dataset.tema,h.dataset.tm,h.dataset.t,h.classList.contains('tema-adc'),h.classList.contains('tema-akd'),h.className.replace(/\bea-\S+/g,'')].join()}son1=im();new MutationObserver(function(){var x=im();if(x!==son1){son1=x;kur()}}).observe(D.documentElement,{attributes:true})}
if(D.readyState==='loading')D.addEventListener('DOMContentLoaded',bas);else bas()})();
