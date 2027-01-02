/* API Keyler: Profil ve Ayarlar'daki bölümün ekranı, anahtar denemeleri ve Bilge'nin yapay zekâ istekleri.
   Anahtarları index.html'deki EA_API saklar; yalnız bu cihazda durur. İstekler tarayıcıdan doğrudan hizmete gider, bizim sunucuya uğramaz.
   İlk gerektiğinde yüklenir: bölüm açılınca ya da Bilge'ye anahtarla soru sorulunca. */
(function(){
var W=window,A=W.EA_API,D=document,
H={gemini:{ad:'Gemini',al:'aistudio.google.com/apikey',u:'https://aistudio.google.com/apikey',n:'Ücretsiz kullanım hakkı var.',s:['Adresi aç, Google hesabınla gir.','“Create API key” düğmesine dokun ve çıkan anahtarı kopyala.']},
 chatgpt:{ad:'ChatGPT',al:'platform.openai.com/api-keys',u:'https://platform.openai.com/api-keys',n:'Ücretlidir. ChatGPT aboneliği bunu kapsamaz, hesaba kredi yüklemek gerekir.',s:['Adresi aç, hesabınla gir.','“Create new secret key” düğmesine dokun ve çıkan anahtarı kopyala.']},
 claude:{ad:'Claude',al:'platform.claude.com/keys/api-keys',u:'https://platform.claude.com/keys/api-keys',n:'Ücretlidir. Claude aboneliği bunu kapsamaz, hesaba kredi yüklemek gerekir.',s:['Adresi aç, hesabınla gir.','“Create key” düğmesine dokun ve çıkan anahtarı kopyala.']},
 deepgram:{ad:'Deepgram',al:'console.deepgram.com',u:'https://console.deepgram.com',n:'Türkçede Emre ve Gizem, İngilizcede konuşana göre ses. Yeni hesaba deneme kredisi verilir.',s:['Adresi aç, hesabınla gir.','“API Keys” sayfasında “Create a New API Key” düğmesine dokun ve çıkan anahtarı kopyala.']},
 eleven:{ad:'ElevenLabs',al:'elevenlabs.io/app/settings/api-keys',u:'https://elevenlabs.io/app/settings/api-keys',n:'Türkçe, Arapça, İngilizce ve Çeviri’deki bütün diller. Hazır sesler ücretli plan ister; ücretsiz hesapta yalnız kendi oluşturduğun sesler çalışır.',s:['Adresi aç, hesabınla gir.','“Create API Key” düğmesine dokun. İzinlerden “Text to Speech” açık olsun.','Çıkan anahtarı kopyala.']}},
YZ=['gemini','chatgpt','claude'],SE=['deepgram','eleven'],
DIL={tr:['Türkçe','Bilge, tanıtım ve Çeviri','Merhaba, ben Bilge. Birlikte çalışmaya hazır mısın?'],ar:['Arapça','Diyaloglar ve Çeviri','مَرْحَبًا، كَيْفَ حَالُكَ الْيَوْمَ؟'],en:['İngilizce','İngilizce dersleri','Hello! Are you ready for today’s lesson?'],dg:['Öteki diller','Çeviri','Hello, nice to meet you.']},
LST={},ACIK='',root=null;
function E(t){return String(t==null?'':t).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})}
function hata(tur,m){var e=new Error(m);e.tur=tur;return e}
/* ---- istek: yanıt json olarak döner; hata sade Türkçe söylenir ---- */
function iste(h,u,o,ms){var c=W.AbortController?new AbortController():null,z=setTimeout(function(){if(c)c.abort()},ms||20000),ad=H[h].ad;o=o||{};if(c)o.signal=c.signal;
 return fetch(u,o).then(function(r){return r.text().then(function(t){clearTimeout(z);var j=null;try{j=JSON.parse(t)}catch(x){}if(r.ok&&j)return j;throw cozHata(ad,r.status,j)})},function(){clearTimeout(z);
  throw navigator.onLine===false?hata('ag','İnternet yok. Bağlantını kontrol edip yeniden dene.'):hata('ag',ad+' cevap vermedi. Biraz sonra yeniden dene.')})}
function cozHata(ad,st,j){var d=j&&(j.error||j.detail||j)||{},q=(typeof d=='string'?d:[d.status,d.code,d.type,d.message].join(' ')).toLowerCase(),e;
 if(/api key not valid|api_key_invalid|invalid x-api-key|authentication_error|incorrect api key|invalid_api_key/.test(q)||st==401&&!/permission/.test(q))e=hata('anahtar',ad+' bu anahtarı kabul etmedi. Anahtarı yeniden kopyalayıp dene.');
 else if(st==402||/insufficient_quota|billing|credit balance|quota_exceeded/.test(q))e=hata('kredi',ad+' hesabında kredi kalmamış ya da ödeme yöntemi eklenmemiş.');
 else if(st==403||/permission/.test(q))e=hata('izin',ad+' anahtarının bu işe izni yok. Anahtarı bütün izinlerle yeniden oluştur.');
 else if(st==429)e=hata('yogun',ad+' şu an için hakkının dolduğunu söylüyor. Biraz sonra yeniden dene.');
 else if(st==404)e=hata('model',ad+' seçili modeli bulamadı. API Keyler bölümünden “Otomatik”i seç.');
 else if(st>=500)e=hata('yogun',ad+' şu an çok yoğun. Biraz sonra yeniden dene.');
 else e=hata('istek',ad+' isteği kabul etmedi ('+st+').');
 e.st=st;return e}
function bas(h,k){return h=='gemini'?{'x-goog-api-key':k}:h=='chatgpt'?{Authorization:'Bearer '+k}:{'x-api-key':k,'anthropic-version':'2026-10-21','anthropic-dangerous-direct-browser-access':'true'}}
/* ---- modeller: hizmetin kendi listesinden okunur, burada model adı yazılı değildir ---- */
function modeller(h,k){var K=k||A.al(h);if(LST[h]&&!k)return Promise.resolve(LST[h]);
 var u={gemini:'https://generativelanguage.googleapis.com/v1beta/models?pageSize=200',chatgpt:'https://api.openai.com/v1/models',claude:'https://api.anthropic.com/v1/models?limit=100'}[h];
 return iste(h,u,{headers:bas(h,K)},15000).then(function(j){var L;
  if(h=='gemini')L=(j.models||[]).filter(function(m){return (m.supportedGenerationMethods||[]).indexOf('generateContent')>-1}).map(function(m){return {id:String(m.name).replace('models/',''),ad:m.displayName||m.name}});
  else if(h=='chatgpt')L=(j.data||[]).map(function(m){return {id:m.id,ad:m.id,z:m.created||0}}).sort(function(a,b){return b.z-a.z});
  else L=(j.data||[]).map(function(m){var c=m.capabilities||{};return {id:m.id,ad:m.display_name||m.id,ef:!!(c.effort&&c.effort.supported)}});
  L.hepsi=L.slice();var S=L.filter(function(m){return h=='gemini'?/^gemini-/.test(m.id)&&!/image|tts|audio|live|embedding|robotics|computer|exp|preview|\d{3}$/.test(m.id):h=='chatgpt'?/^gpt-\d/.test(m.id)&&!/audio|realtime|search|tts|transcribe|image|instruct|codex|preview|-pro|\d{4}-\d{2}-\d{2}/.test(m.id):true});
  S.hepsi=L.hepsi;return LST[h]=S})}
function oto(h,L){var S=function(r){return L.filter(function(m){return r.test(m.id)})[0]};
 if(h=='gemini')return (S(/^gemini-flash-latest$/)||S(/flash(?!-lite)/)||L[0]||{id:'gemini-flash-latest'}).id;
 if(h=='chatgpt')return (S(/^gpt-\d+(\.\d+)?$/)||L[0]||{}).id||'';
 return (S(/opus/)||L[0]||{}).id||''}
/* ---- soru: o = {s: değişmeyen yönerge, n: o ana özel yönerge, h: [{r:'user'|'model',t}], m: soru, g: görsel (data:), ms} ---- */
function sor(o){var h=A.bilge();if(!h)return Promise.reject(hata('yok','Anahtar yok'));var K=A.al(h),L=null,ms=o.ms||(o.g?60000:45000);
 return modeller(h).catch(function(e){if(/anahtar|ag|kredi/.test(e.tur))throw e;return []}).then(function(x){L=x;var m=A.model(h);if(m&&L.length&&!L.some(function(y){return y.id==m})){A.model(h,'');m=''}m=m||oto(h,L);if(!m)throw hata('model',H[h].ad+' model listesini vermedi. Anahtarı bütün izinlerle yeniden oluştur.');
  return gonder(m,0).catch(function(e){if(e.tur=='istek')return gonder(m,1);if(e.tur=='yogun'){var y=h=='gemini'&&L.filter(function(z){return /flash-lite-latest|flash-lite$/.test(z.id)})[0];return new Promise(function(r){setTimeout(r,1200)}).then(function(){return gonder(y?y.id:m,1)})}throw e})});
 /* sade=1: hizmet isteği beğenmezse ek ayarlar olmadan yeniden gönderilir */
 function gonder(m,sade){var g=o.g&&o.g.split(','),tip=g&&(/data:([^;]+)/.exec(g[0])||[])[1]||'image/jpeg',G=(o.h||[]).slice(),B,u,b=bas(h,K);b['Content-Type']='application/json';while(G.length&&G[0].r!='user')G.shift();
  if(h=='gemini'){B={contents:G.map(function(x){return {role:x.r,parts:[{text:x.t}]}}).concat([{role:'user',parts:(g?[{inlineData:{mimeType:tip,data:g[1]}}]:[]).concat([{text:o.m}])}]),generationConfig:{maxOutputTokens:8192}};if(o.s||o.n)B.systemInstruction={parts:[{text:(o.s||'')+(o.n||'')}]};
   u='https://generativelanguage.googleapis.com/v1beta/models/'+encodeURIComponent(m)+':generateContent'}
  else if(h=='chatgpt'){B={model:m,messages:(o.s||o.n?[{role:'system',content:(o.s||'')+(o.n||'')}]:[]).concat(G.map(function(x){return {role:x.r=='user'?'user':'assistant',content:x.t}}),[{role:'user',content:g?[{type:'text',text:o.m},{type:'image_url',image_url:{url:o.g}}]:o.m}])};if(!sade){B.max_completion_tokens=8192;B.reasoning_effort='low'}
   u='https://api.openai.com/v1/chat/completions'}
  else{B={model:m,max_tokens:16000,messages:G.map(function(x){return {role:x.r=='user'?'user':'assistant',content:x.t}}).concat([{role:'user',content:g?[{type:'image',source:{type:'base64',media_type:tip,data:g[1]}},{type:'text',text:o.m}]:o.m}])};
   if(o.s||o.n)B.system=(o.s?[sade?{type:'text',text:o.s}:{type:'text',text:o.s,cache_control:{type:'ephemeral'}}]:[]).concat(o.n?[{type:'text',text:o.n}]:[]);
   if(!sade){b['anthropic-beta']='server-side-fallback-2026-07-01';B.fallbacks='default';if((L.filter(function(y){return y.id==m})[0]||{}).ef)B.output_config={effort:'low'}}
   u='https://api.anthropic.com/v1/messages'}
  return iste(h,u,{method:'POST',headers:b,body:JSON.stringify(B)},ms).then(function(j){var t='';
   if(h=='gemini')t=(((j.candidates||[])[0]||{}).content||{}).parts||[],t=t.filter(function(p){return !p.thought}).map(function(p){return p.text||''}).join('');
   else if(h=='chatgpt')t=((((j.choices||[])[0]||{}).message)||{}).content||'';
   else t=(j.content||[]).filter(function(p){return p.type=='text'}).map(function(p){return p.text}).join('');
   t=String(t).trim();if(!t)throw hata('bos',j.stop_reason=='refusal'?H[h].ad+' bu soruyu cevaplamadı. Başka türlü sorabilirsin.':H[h].ad+' boş cevap verdi. Yeniden dene.');return t})}}
/* ---- görsel: Gemini ve ChatGPT resim üretir, Claude çizim (svg) yazar. Sonuç: resim adresi ---- */
function ciz(q){var h=A.bilge();if(!h)return Promise.reject(hata('yok','Anahtar yok'));var K=A.al(h),b=bas(h,K);b['Content-Type']='application/json';
 if(h=='claude')return sor({s:'Yalnızca tek bir SVG belgesi yaz; başka hiçbir şey yazma. viewBox="0 0 768 768", sade, renkli ve anlaşılır bir çizim. Dış bağlantı, betik ve yazı tipi kullanma.',m:'Şunu çiz: '+q,ms:90000}).then(function(t){var x=/<svg[\s\S]*<\/svg>/i.exec(t);if(!x)throw hata('bos','Claude çizim yapamadı. Başka türlü anlat.');x=x[0];if(!/\sxmlns=/.test(x))x=x.replace(/<svg/i,'<svg xmlns="http://www.w3.org/2000/svg"');return URL.createObjectURL(new Blob([x],{type:'image/svg+xml'}))});
 return modeller(h).then(function(L){var T=L.hepsi.filter(function(m){return h=='gemini'?/^gemini-.*image/.test(m.id):/^gpt-image/.test(m.id)}).sort(function(a,b){return h=='gemini'?(a.id<b.id?1:-1):b.z-a.z}),m=(T.filter(function(x){return !/preview|mini/.test(x.id)})[0]||T[0]||{}).id;if(!m)throw hata('model',H[h].ad+' anahtarın görsel oluşturamıyor.');
  if(h=='gemini')return iste(h,'https://generativelanguage.googleapis.com/v1beta/models/'+encodeURIComponent(m)+':generateContent',{method:'POST',headers:b,body:JSON.stringify({contents:[{role:'user',parts:[{text:'Şunu çiz: '+q}]}],generationConfig:{responseModalities:['TEXT','IMAGE']}})},90000).then(function(j){var p=((((j.candidates||[])[0]||{}).content||{}).parts||[]).filter(function(x){return x.inlineData})[0];if(!p)throw hata('bos','Gemini görsel oluşturmadı. Başka türlü anlat.');return 'data:'+p.inlineData.mimeType+';base64,'+p.inlineData.data});
  return iste(h,'https://api.openai.com/v1/images/generations',{method:'POST',headers:b,body:JSON.stringify({model:m,prompt:q,size:'1024x1024'})},120000).then(function(j){var d=(j.data||[])[0]||{};if(!d.b64_json&&!d.url)throw hata('bos','ChatGPT görsel oluşturmadı. Başka türlü anlat.');return d.url||'data:image/png;base64,'+d.b64_json})})}
/* ---- konuşmayı yazıya çevirme (ses tanıması olmayan tarayıcılar): yalnız Gemini anahtarıyla ---- */
function yaziya(veri,tip,dil){var K=A.al('gemini');if(!K)return Promise.reject(hata('yok','Gemini anahtarı yok'));return modeller('gemini').then(function(L){var b=bas('gemini',K);b['Content-Type']='application/json';
 return iste('gemini','https://generativelanguage.googleapis.com/v1beta/models/'+oto('gemini',L)+':generateContent',{method:'POST',headers:b,body:JSON.stringify({contents:[{role:'user',parts:[{inlineData:{mimeType:tip,data:veri}},{text:'Bu ses kaydındaki '+dil+' konuşmayı aynen yazıya dök. Yalnız konuşulanı yaz.'}]}]})},30000)}).then(function(j){return ((((j.candidates||[])[0]||{}).content||{}).parts||[]).map(function(x){return x.text||''}).join('').trim()})}
/* ---- anahtarı dene: doğruysa kısa bir bilgi döner ---- */
function dene(h,k){
 if(h=='deepgram')return fetch('https://api.deepgram.com/v2/speak?model=flux-emre-tr&encoding=mp3&bit_rate=48000&mip_opt_out=true',{method:'POST',headers:{Authorization:'Token '+k,'Content-Type':'application/json'},body:'{"text":"Tamam."}'}).then(function(r){if(r.ok)return 'Anahtar çalışıyor.';return r.json().catch(function(){return null}).then(function(j){throw cozHata('Deepgram',r.status,j)})},function(){throw hata('ag',navigator.onLine===false?'İnternet yok. Bağlantını kontrol edip yeniden dene.':'Deepgram cevap vermedi. Biraz sonra yeniden dene.')});
 if(h=='eleven')return iste(h,'https://api.elevenlabs.io/v1/user/subscription',{headers:{'xi-api-key':k}},15000).then(function(j){var l=+j.character_limit||0,n=Math.max(0,l-(+j.character_count||0));
   return 'Anahtar çalışıyor. '+(l?'Kalan kredi: '+n.toLocaleString('tr-TR')+'.':'')+(j.tier=='free'?' Ücretsiz plan: hazır sesler çalışmaz, kendi oluşturduğun sesin kimliğini gir.':'')},function(e){if(e.tur=='izin')return 'Anahtar kaydedildi. Kalan krediyi görme izni kapalı.';throw e});
 return modeller(h,k).then(function(L){if(!L.length)throw hata('model',H[h].ad+' anahtarı geçerli ama kullanılabilir model görünmüyor.');return 'Anahtar çalışıyor.'})}
/* ---- ekran ---- */
function satir(h){var x=H[h],k=A.al(h),a=ACIK==h;
 return '<div class="ap-r'+(a?' ac':'')+'" data-h="'+h+'"><button type="button" class="ap-h" aria-expanded="'+a+'"><b>'+x.ad+'</b><span class="ap-d'+(k?' var':'')+'">'+(k?'Bağlı · …'+E(k.slice(-4)):'Anahtar yok')+'</span><svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg></button>'+
 '<div class="ap-b"'+(a?'':' hidden')+'><p>'+x.n+'</p><ol><li><a href="'+x.u+'" target="_blank" rel="noopener">'+x.al+'</a></li>'+x.s.map(function(s){return '<li>'+s+'</li>'}).join('')+'<li>Aşağıdaki kutuya yapıştır.</li></ol>'+
 '<form class="ap-f"><input type="password" autocomplete="off" autocapitalize="off" spellcheck="false" placeholder="'+x.ad+' API anahtarı" aria-label="'+x.ad+' API anahtarı"><button class="btn small">Kaydet ve dene</button></form>'+
 (k?'<div class="ap-g"><button type="button" class="btn light small" data-x="dn">Anahtarı dene</button><button type="button" class="btn light small" data-x="sl">Anahtarı sil</button></div>':'')+'<p class="ap-s" role="status"></p></div></div>'}
function modelSec(){var h=A.bilge(),L=LST[h],B=YZ.filter(function(x){return A.al(x)}),o='';if(!h)return '';
 if(B.length>1)o+='<label>Bilge’nin kullandığı hizmet<select data-x="hz">'+B.map(function(x){return '<option value="'+x+'"'+(x==h?' selected':'')+'>'+H[x].ad+'</option>'}).join('')+'</select></label>';
 return '<div class="ap-i">'+o+'<label>Model<select data-x="md"><option value="">Otomatik</option>'+(L||[]).map(function(m){return '<option value="'+E(m.id)+'"'+(m.id==A.model(h)?' selected':'')+'>'+E(m.ad)+'</option>'}).join('')+'</select></label></div>'}
function sesSec(){if(!A.al('deepgram')&&!A.al('eleven'))return '';
 return '<div class="ap-v">'+Object.keys(DIL).map(function(d){var x=DIL[d];return '<div class="ap-w"><label for="apS_'+d+'"><b>'+x[0]+'</b><small>'+x[1]+'</small></label><div><select id="apS_'+d+'" data-ses="'+d+'" data-yal="1">'+A.secenek(d,'',1)+'</select><button type="button" class="btn light small" data-dn="'+d+'">Dinle</button></div>'+
  (A.al('eleven')?'<input data-kim="'+d+'" autocomplete="off" autocapitalize="off" spellcheck="false" value="'+E(A.kim(d))+'" placeholder="Kendi sesin: ElevenLabs ses kimliği (Voice ID)" aria-label="'+x[0]+' için ElevenLabs ses kimliği">':'')+'</div>'}).join('')+'<p class="ap-s" role="status"></p></div>'}
var SESN='Bu sesler yapay zekâ sesidir. Otomatik seçiliyken hazır kayıtlar ve cihazının sesi kullanılır, kredin harcanmaz.'+'';
function ekran(){if(!root)return;var dg=A.al('deepgram');
 root.innerHTML='<div class="card ap-k"><h3>Bilge’nin yapay zekâsı</h3><p class="muted">Üç hizmetten birinin anahtarını gir, Bilge her soruna onunla cevap versin. Anahtar yoksa Bilge temel soruları cevaplar.</p>'+YZ.map(satir).join('')+modelSec()+'</div>'+
 '<div class="card ap-k"><h3>Sesler</h3><p class="muted">Anahtar girersen doğal sesleri seçebilirsin. Anahtar yoksa sesler otomatiktir.</p>'+SE.map(satir).join('')+sesSec()+(dg||A.al('eleven')?'<p class="muted ap-n">'+SESN+(dg?' Deepgram’da Arapça konuşan ses yok; Arapçayı Türkçe sesler okur ve bazı kelimeleri yanlış söyleyebilir.':'')+'</p>':'')+'</div>'+
 '<div class="card ap-k ap-u"><h3>Anahtarların güvende</h3><ul><li>Anahtarlar yalnız bu cihazda durur. Hesabına, sunucumuza ya da yedeğe yazılmaz; çıkış yapınca silinir.</li><li>Ortak bilgisayarda ve akıllı tahtada anahtar girme.</li><li>Hizmetlerin yaş sınırı var ve kullandıkça ücret yazabilirler. Anahtarı annen, baban ya da öğretmenin alsın.</li><li>Bilge’ye yazdıkların ve okutulan metinler, anahtarını girdiğin hizmete gider.</li></ul>'+
 (YZ.concat(SE).some(function(h){return A.al(h)})?'<button type="button" class="btn light small" data-x="hs">Bütün anahtarları sil</button>':'')+'</div>';
 var h=A.bilge();if(h&&!LST[h])modeller(h).then(function(){var i=root.querySelector('.ap-i'),t=D.createElement('div');if(!i||A.bilge()!=h||root.contains(D.activeElement)&&/SELECT/.test(D.activeElement.tagName))return;t.innerHTML=modelSec();i.replaceWith(t.firstChild)},function(){})}
function durum(r,m,ok){var s=r.querySelector('.ap-s');if(s){s.className='ap-s'+(ok==null?'':ok?' iyi':' kotu');s.textContent=m}}
function kaydet(r,h,k){var b=r.querySelector('form .btn');b.disabled=true;durum(r,'Deneniyor…');
 dene(h,k).then(function(m){var ilk=!A.al('deepgram')&&!A.al('eleven'),y=YZ.indexOf(h)>-1;A.koy(h,k);if(y)A.bilge(h);else if(ilk){var c=h=='deepgram'?'d':'e';if(A.ses('tr')=='oto')A.ses('tr',c+':emre');if(A.ses('dg')=='oto')A.ses('dg',c+':m')}
   ekran();var n=root.querySelector('.ap-r[data-h='+h+']');if(n)durum(n,m,1);if(W.toast)toast(H[h].ad+' bağlandı.')},function(e){b.disabled=false;durum(r,e.message,0)})}
function dinle(d,b){var v=A.ses(d),s=b.closest('.ap-v').querySelector('.ap-s');s.className='ap-s';if(v=='oto'){s.textContent='Otomatik ses';if(d=='tr')return W.bilgeSay&&bilgeSay(DIL.tr[2]);if(d=='ar')return W.eaSayAr&&eaSayAr(DIL.ar[2]);s.textContent=d=='en'?'Otomatikte metinlerin hazır kayıtları çalar.':'Otomatikte Çeviri’nin kendi sesi okur.';return}
 s.textContent='Ses hazırlanıyor…';sesYukle().then(function(Z){return Z.ses(DIL[d][2],d=='dg'?'en':d,d=='ar'||d=='en'?'m':'',0,d)}).then(function(u){var a=W.__eaAudGet?__eaAudGet():new Audio();a.src=u;s.textContent='';return a.play()}).catch(function(e){if(e&&e.name=='AbortError')return;s.className='ap-s kotu';s.textContent=e&&e.mesaj||'Ses çalınamadı. Yeniden dene.'})}
function kur(e){if(root===e)return;root=e;
 e.addEventListener('submit',function(x){x.preventDefault();var r=x.target.closest('.ap-r'),v=x.target.querySelector('input').value.replace(/\s+/g,'');if(v.length<12)return durum(r,'Önce anahtarı yapıştır.',0);if(!/^[\x21-\x7e]+$/.test(v))return durum(r,'Anahtarda olmaması gereken işaretler var. Yeniden kopyala.',0);kaydet(r,r.dataset.h,v)});
 e.addEventListener('click',function(x){var b=x.target.closest('button');if(!b)return;var r=b.closest('.ap-r'),h=r&&r.dataset.h,k=b.dataset.x;
  if(b.classList.contains('ap-h')){var ac=ACIK!=h;ACIK=ac?h:'';[].forEach.call(e.querySelectorAll('.ap-r'),function(y){var z=ac&&y===r;y.classList.toggle('ac',z);y.querySelector('.ap-h').setAttribute('aria-expanded',z);y.querySelector('.ap-b').hidden=!z});return}
  if(b.dataset.dn)return dinle(b.dataset.dn,b);
  if(k=='dn'){durum(r,'Deneniyor…');return void dene(h,A.al(h)).then(function(m){durum(r,m,1)},function(z){durum(r,z.message,0)})}
  if(k=='sl'&&confirm(H[h].ad+' anahtarı bu cihazdan silinsin mi?')){A.koy(h,'');delete LST[h];ekran();if(W.toast)toast('Anahtar silindi.')}
  if(k=='hs'&&confirm('Bu cihazdaki bütün anahtarlar silinsin mi?')){A.sil();LST={};ACIK='';ekran();if(W.toast)toast('Bütün anahtarlar silindi.')}});
 e.addEventListener('change',function(x){var t=x.target,k=t.dataset.x;if(k=='hz'){A.bilge(t.value);ekran()}if(k=='md')A.model(A.bilge(),t.value);
  if(t.dataset.kim){var d=t.dataset.kim,v=t.value.trim(),m=/[A-Za-z0-9]{20}/.exec(v),s=t.closest('.ap-v').querySelector('.ap-s');if(v&&!m){s.className='ap-s kotu';s.textContent='Ses kimliği 20 harf ve rakamdan oluşur. ElevenLabs’te sesin yanındaki “Copy voice ID” ile kopyala.';return}
   s.textContent='';A.kim(d,m?m[0]:'');t.value=m?m[0]:'';if(m)A.ses(d,'e:ozel');A.bagla(D)}});
 ekran()}
/* bölümü açar; h verilirse o hizmetin satırı açık gelir */
function ac(h){if(h)ACIK=h;if(root)ekran();var r=h&&root&&root.querySelector('.ap-r[data-h='+h+']');if(r)setTimeout(function(){r.scrollIntoView({block:'center'});var i=r.querySelector('input');if(i&&!A.al(h))try{i.focus({preventScroll:true})}catch(e){}},60)}
W.eaAnahtar={kur:kur,ac:ac,sor:sor,ciz:ciz,yaziya:yaziya,ad:function(h){return H[h].ad}};
})();
