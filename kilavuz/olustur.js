// Kılavuzu yeniden üretir: node kilavuz/olustur.js  (PDF + sayfa görselleri + sayfa sayısı)
const {chromium}=require('playwright');const fs=require('fs');const path=require('path');const {execFileSync}=require('child_process');
const D=__dirname,PDF=path.join(D,'Enesler_Akademi_Kullanim_Kilavuzu.pdf');
(async()=>{const b=await chromium.launch();const p=await b.newPage();
const tarih=new Date().toLocaleDateString('tr-TR',{day:'numeric',month:'long',year:'numeric'});
const html=fs.readFileSync(path.join(D,'kilavuz.html'),'utf8').replace('__TARIH__',tarih);
await p.setContent(html,{waitUntil:'load'});
await p.pdf({path:PDF,format:'A4',printBackground:true,displayHeaderFooter:true,headerTemplate:'<span></span>',
footerTemplate:'<div style="width:100%;font-size:8px;color:#666;padding:0 15mm;display:flex;justify-content:space-between;font-family:Arial"><span>Enesler Dil Akademisi · Kapsamlı Uygulama Kılavuzu</span><span>Sayfa <span class="pageNumber"></span> / <span class="totalPages"></span></span></div>',
margin:{top:'16mm',bottom:'18mm',left:'15mm',right:'15mm'}});await b.close();
for(const f of fs.readdirSync(D))if(/^s\d+\.webp$/.test(f))fs.unlinkSync(path.join(D,f));
const tmp=fs.mkdtempSync('/tmp/kv-');execFileSync('pdftoppm',['-r','130','-png',PDF,path.join(tmp,'p')]);
const pngs=fs.readdirSync(tmp).filter(f=>f.endsWith('.png')).sort();
execFileSync('python3',['-c',"import sys;from PIL import Image\nfor i,f in enumerate(sys.argv[2:],1):Image.open(f).convert('RGB').save(sys.argv[1]+'/s%02d.webp'%i,'WEBP',quality=78,method=6)",D,...pngs.map(f=>path.join(tmp,f))]);
fs.writeFileSync(path.join(D,'sayfalar.json'),JSON.stringify({n:pngs.length,v:Date.now()}));
console.log('kilavuz:',pngs.length,'sayfa');})();
