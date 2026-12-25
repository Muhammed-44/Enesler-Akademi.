// İngilizce Akademisi yazdırılabilir PDF'leri: node araclar/ingilizce_pdf.js [parça] [toplam]   (önce ingilizce_kur.py; bitince yine ingilizce_kur.py)
// ingilizce/pdf/<seviye>-g<n>.pdf (çalışma kâğıdı), -test, -metin, -kelime  +  araclar/ingilizce/pdf.json (liste). Değişmeyen dosya yeniden yazılmaz.
const fs = require('fs'), path = require('path'), crypto = require('crypto'), { chromium } = require('playwright');
process.chdir(path.join(__dirname, '..'));
const pc = +(process.argv[2] || 0), tp = +(process.argv[3] || 1), oku = f => JSON.parse(fs.readFileSync(f, 'utf8'));
const E = t => String(t).replace(/&/g, '&amp;').replace(/</g, '&lt;'), HARF = 'abcd', AD = { A0: 'Başlangıç', A1: 'Temel', A2: 'Ön orta', B1: 'Orta', B2: 'Orta üstü', C1: 'İleri', C2: 'Ustalık' };
// aynı içerik hep aynı sırayla karışsın diye metinden türeyen karıştırma
const kar = (L, k) => L.map((x, i) => [crypto.createHash('md5').update(k + '|' + i + JSON.stringify(x)).digest('hex'), x]).sort((a, b) => a[0] < b[0] ? -1 : 1).map(x => x[1]);
const bos = t => E(t).replace(/_{2,}/g, '<u class="b"></u>');
const CSS = `@page{size:A4;margin:15mm 15mm 16mm}*{box-sizing:border-box}body{margin:0;font:11pt/1.5 "Inter","DejaVu Sans",sans-serif;color:#1b2432}
header{display:flex;align-items:center;gap:12px;border-bottom:2.5px solid #1f4fa0;padding-bottom:9px;margin-bottom:13px}header b.l{background:#1f4fa0;color:#fff;border-radius:9px;padding:5px 12px;font-size:15pt}header div{flex:1}h1{margin:0;font-size:17pt;line-height:1.2}header small{color:#516079;font-size:9.5pt}
.ad{display:flex;gap:18px;font-size:9.5pt;color:#516079;margin-bottom:12px}.ad span{flex:1;border-bottom:1px solid #aab4c4;padding-bottom:3px}.ad span:nth-child(n+2){flex:.42}
h2{font-size:12.5pt;margin:17px 0 7px;color:#1f4fa0;break-after:avoid}td small{color:#516079;font-size:9.5pt}h3{font-size:12pt;margin:14px 0 5px;break-after:avoid}p{margin:0 0 7px}table{width:100%;border-collapse:collapse;margin:9px 0;break-inside:avoid}th,td{border:1px solid #c8d1df;padding:5px 9px;text-align:left;vertical-align:top}th{background:#e9f0fb}
.or{margin:7px 0;padding:8px 13px;background:#f4f7fc;border-left:4px solid #1f4fa0;break-inside:avoid}.or div{margin:3px 0}.or small,.k small{color:#516079;font-size:9.5pt}
ol{margin:0;padding-left:30px}li{margin:0 0 9px;break-inside:avoid;padding-left:3px}.s{display:flex;flex-wrap:wrap;gap:2px 24px;margin-top:2px}u.b{display:inline-block;width:64px;border-bottom:1px solid #1b2432;text-decoration:none}.y{border-bottom:1px solid #aab4c4;height:21px;margin-top:3px}
.an{margin-top:19px;border-top:1.5px dashed #8b99ad;padding-top:9px;font-size:9.5pt;break-inside:avoid}.an h2{margin:0 0 5px}.yeni{break-before:page}svg{display:block;width:118mm;margin:0 auto 6px;color:#33425a}.n{padding:6px 12px;background:#fff7e6;border-left:4px solid #b38b43}.yn{color:#a32c2c;text-decoration:line-through}.z2{columns:2;column-gap:16px}.z2>div{break-inside:avoid;border:1px solid #c8d1df;border-radius:9px;padding:9px 12px;margin-bottom:12px;font-size:10pt}.z2 h3{margin:0;color:#1f4fa0}.z2 svg{width:100%;margin:4px 0}.z2 p{margin:0 0 4px}
.fi{columns:2;column-gap:20px;font-size:9.3pt;line-height:1.35}.fi div{display:grid;grid-template-columns:1fr 1.12fr 1.12fr 1.45fr;gap:6px;padding:3.2px 0;border-bottom:1px solid #dbe2ec;break-inside:avoid}.fi small{color:#516079}.fi div>*{min-width:0;overflow-wrap:anywhere}.fi u{border-bottom:1px solid #8b99ad;text-decoration:none}.k{columns:2;column-gap:22px}.k div{break-inside:avoid;margin-bottom:9px}`;
// Grammar modülünden zaman çizgisi ve fiil çekimi
const M = { G: {}, D: {}, AD }; global.window = {}; eval(fs.readFileSync('js/ingilizce-gramer.js', 'utf8')); window.enGramer(Object.assign(M, { E, al: f => Promise.resolve(oku(`ingilizce/${f}.json`)) }));
const CEK = M.cek, tablo = b => '<table>' + b.map((q, i) => '<tr>' + q.map(x => i ? `<td>${E(x)}</td>` : `<th>${E(x)}</th>`).join('') + '</tr>').join('') + '</table>';
const bas = (l, ad, alt, soru) => `<!DOCTYPE html><html lang="tr"><meta charset="utf-8"><title>${E(l + ' ' + ad)}</title><style>${CSS}</style><header><b class="l">${l}</b><div><h1>${E(ad)}</h1><small>${E(alt)}</small></div><small>Enesler Dil Akademisi · İngilizce</small></header>${soru ? '<div class="ad"><span>Ad Soyad</span><span>Tarih</span><span>Puan</span></div>' : ''}`;
function test(Q, k) { const C = [], h = Q.map((q, i) => { const o = kar(q[1], k + i); C.push((i + 1) + '-' + HARF[o.indexOf(q[1][0])]); return `<li>${bos(q[0])}<div class="s">${o.map((x, j) => `<span><b>${HARF[j]})</b> ${E(x)}</span>`).join('')}</div></li>`; }).join(''); return ['<ol>' + h + '</ol>', C.join('  ')]; }
function konu(l, n, d) {
  const O = [].concat(...d.b.filter(b => b[0] === 'e').map(b => b.slice(1))).filter(x => { const n = x[0].split(' ').length; return n > 2 && n < 15 && !/[.?!] /.test(x[0]); }), k = l + 'g' + n, [t, c] = test(d.q, k);
  const blok = { c: b => CEK.cizgi(b[1]), p: b => `<p>${E(b[1])}</p>`, n: b => `<p class="n">${E(b[1])}</p>`, t: b => tablo(b.slice(1)), z: b => `<p><b>Zaman sözleri:</b> ${b.slice(1).map(E).join(' · ')}</p>`,
    k: b => '<h2>Ne zaman kullanılır?</h2><table>' + b.slice(1).map(q => `<tr><td>${E(q[0])}</td><td><b>${E(q[1])}</b><br><small>${E(q[2])}</small></td></tr>`).join('') + '</table>',
    h: b => '<h2>Sık yapılan hatalar</h2><table>' + b.slice(1).map(q => `<tr><td class="yn">${E(q[0])}</td><td><b>${E(q[1])}</b></td><td>${E(q[2])}</td></tr>`).join('') + '</table>',
    e: b => '<div class="or">' + b.slice(1).map(q => `<div><b>${E(q[0])}</b> <small>${E(q[1])}</small></div>`).join('') + '</div>' };
  let no = 1; const B = O.length > 1;
  return bas(l, d.ad, d.alt, 1) + d.b.map(b => blok[b[0]](b)).join('') +
    `<h2>${no++}. Doğru seçeneği işaretle</h2>${t}` + (B ? `<h2>${no++}. Sözcükleri sıraya koyup cümleyi yaz</h2><ol>${O.map((x, i) => `<li>${kar(x[0].split(' '), k + 'k' + i).map(E).join(' / ')}<div class="y"></div></li>`).join('')}</ol>` : '') + `<h2>${no}. Bu konuyu kullanarak kendi cümlelerini yaz</h2><ol>${'<li><div class="y"></div></li>'.repeat(3)}</ol>` +
    `<div class="an"><h2>Yanıt anahtarı</h2><p><b>1.</b> ${c}</p>${B ? `<p><b>2.</b> ${O.map((x, i) => (i + 1) + '. ' + E(x[0])).join('  ')}</p>` : ''}<p>${d.q.map((q, i) => q[2] ? (i + 1) + '. ' + E(q[2]) : '').filter(Boolean).join(' ')}</p></div>`;
}
// Genel Grammar listeleri: 12 zaman, düzensiz fiiller, phrasal verbs, başvuru listeleri
async function genel() {
  const B = await CEK.yukle(), DZ = { A: 'Temel', B: 'Orta', C: 'İleri' }, G = (g, f) => B[g].filter(f), ad = 'A0–C2', K = (b, L) => `<h2>${b}</h2>` + tablo(L);
  const zaman = [0, 1, 2].map(j => `<h2>${CEK.ZK[j]}</h2><div class="z2">` + CEK.ZT.map(R => { const z = R[j + 1], x = CEK.ZM[z], c = (f, s, k) => CEK.yazi(CEK.cum(z, s, k, 'write', 'letters', f)); return `<div><h3>${x[0]}</h3><p>${E(x[2])}</p>${CEK.cizgi(z)}<p><b>${E(x[1])}</b></p><p>+ ${c('+', 'She', 2)}<br>– ${c('-', 'She', 2)}<br>? ${c('?', 'She', 2)}</p><p><small>Zaman sözü: ${E(x[4])}</small></p></div>`; }).join('') + '</div>').join('');
  const satir = (f, bos) => `<div><b>${E(f[1])}</b>${bos ? '<u></u><u></u>' : `<span>${E(f[2])}</span><span>${E(f[3])}</span>`}<small>${E(f[4])}</small></div>`, fiil = d => G('fiil', f => f[0] === d);
  return [
    ['12-zaman', '12 Tenses', '12 zaman: kullanım, kuruluş, örnek', bas('12', '12 Tenses', 'İngilizcenin 12 zamanı') + zaman + `<div class="yeni"><h2>Alıştırma: bir fiil seç, 12 zamanda birer cümle yaz</h2><p>Seçtiğim fiil: <u class="b"></u></p>` + tablo([['Zaman', 'Cümlem']].concat([0, 1, 2].flatMap(j => CEK.ZT.map(R => [CEK.ZM[R[j + 1]][0], ' '])))).replace(/<td> <\/td>/g, '<td style="width:68%;height:30px"></td>') + '</div>'],
    ['duzensiz-fiiller', 'Irregular verbs', B.fiil.length + ' düzensiz fiil ve boş alıştırma', bas('V3', 'Irregular verbs', B.fiil.length + ' fiilin 1., 2. ve 3. hâli') + Object.keys(DZ).map(d => `<h2>${DZ[d]} · ${fiil(d).length} fiil</h2><div class="fi">${fiil(d).map(f => satir(f)).join('')}</div>`).join('') + `<div class="yeni"><h2>Alıştırma: 2. ve 3. hâllerini yaz</h2><div class="fi">${kar(fiil('A'), 'al').slice(0, 60).map(f => satir(f, 1)).join('')}</div></div>`],
    ['phrasal-verbs', 'Phrasal verbs', B.phrasal.length + ' öbek fiil, örnek cümleli', bas('PV', 'Phrasal verbs', B.phrasal.length + ' öbek fiil') + Object.keys(DZ).map(d => `<h2>${DZ[d]}</h2><div class="k">${G('phrasal', x => x[0] === d).map(x => `<div><b>${E(x[1])}</b> ${E(x[2])}<br><small>${E(x[3])} ${E(x[4])}</small></div>`).join('')}</div>`).join('')],
    ['gramer-listeleri', 'Grammar başvuru listeleri', 'to / -ing, edatlar, eş dizim, çoğullar, dereceler, yazım kuralları', bas('GR', 'Grammar başvuru listeleri', ad) + '<style>table{break-inside:auto}tr{break-inside:avoid}</style>' + [['to', 'to + fiil alanlar'], ['ing', '-ing alanlar'], ['kisi', 'Kişi + to + fiil'], ['yalin', 'Yalın fiil alanlar']].map(g => K(g[1], [['Fiil', 'Türkçesi', 'Örnek']].concat(G('kalip', x => x[0] === g[0]).map(x => [x[1], x[2], x[3].replace('___', g[0] === 'ing' ? CEK.ing(x[4]) : g[0] === 'yalin' ? x[4] : 'to ' + x[4])])))).join('') + K('İkisini de alıp anlamı değişenler', [['Fiil', 'to ile', '-ing ile']].concat(B.kalip2.map(x => [x[0], x[1] + ' ' + x[2], x[3] + ' ' + x[4]]))) + [['v', 'Fiil + edat'], ['s', 'Sıfat + edat'], ['a', 'Ad + edat']].map(g => K(g[1], [['Kalıp', 'Türkçesi', 'Örnek']].concat(G('edat', x => x[0] === g[0]).map(x => [x[1].replace(' …', '') + ' ' + x[2], x[3], x[4].replace('___', x[2])])))).join('') + K('do, make, take, have, pay, keep, catch', [['Kalıp', 'Türkçesi']].concat(B.esdizim.map(x => [x[0] + ' ' + x[1], x[2]]))) + K('Düzensiz çoğullar', [['Tekil', 'Çoğul', 'Türkçesi']].concat(B.cogul)) + K('Sıfat dereceleri', [['Yalın', 'Daha', 'En', 'Türkçesi']].concat(B.sifat.map(x => [x[0], x[1], 'the ' + x[2], x[3]]))) + B.tablo.map(b => K(E(b[0][0]) + (b[0][1] ? ' · ' + E(b[0][1]) : ''), b[1])).join('')]];
}
(async () => {
  const L = [], IS = [], MT = oku('ingilizce/index.json').k; fs.mkdirSync('ingilizce/pdf', { recursive: true });
  for (const l of Object.keys(AD)) {
    const J = oku(`ingilizce/${l.toLowerCase()}.json`), k = l.toLowerCase(), Y = [];
    const q = kar(J.t.concat(...J.g.map(g => g.q)), k + 'test').slice(0, 40), [t, c] = test(q, k + 't');
    Y.push([k + '-test', l + ' seviye testi', q.length + ' soru, yanıt anahtarlı', bas(l, l + ' seviye testi', AD[l] + ' · ' + q.length + ' soru', 1) + t + `<div class="an"><h2>Yanıt anahtarı</h2><p>${c}</p></div>`]);
    const T = MT.filter(x => x[1] === l && 'rl'.includes(x[2])).map(x => [x, oku(`ingilizce/oku/${x[0]}.json`)]).filter(x => x[1].q); let an = '';
    Y.push([k + '-metin', 'Okuma ve dinleme kitapçığı', T.length + ' metin, sorular, konuşma metinleri', bas(l, 'Okuma ve dinleme', AD[l] + ' · ' + T.length + ' metin', 1) + T.map(([x, d], i) => { const [h, c] = test(d.q, x[0]), m = d.p.map(p => `<p>${p.k ? `<b>${E(p.k)}:</b> ` : ''}${E(p.e.join(' '))}</p>`).join(''); an += `<p><b>${E(x[3])}:</b> ${c}</p>` + (x[2] === 'l' ? '' : ''); return `<div class="${i ? 'yeni' : ''}"><h2>${E(x[3])} · ${E(x[4])}</h2>${x[2] === 'r' ? m : '<p>Metni uygulamadan dinle, sonra soruları yanıtla. Konuşma metni kitapçığın sonunda.</p>'}<h3>Sorular</h3>${h}${d.w ? '<h3>Kelimeler</h3><p>' + d.w.map(w => `<b>${E(w[0])}</b> ${E(w[1])}`).join(' · ') + '</p>' : ''}</div>`; }).join('') + T.filter(x => x[0][2] === 'l').map(([x, d], i) => `<div class="${i ? '' : 'yeni'}"><h2>Konuşma metni: ${E(x[3])}</h2>${d.p.map(p => `<p>${p.k ? `<b>${E(p.k)}:</b> ` : ''}${E(p.e.join(' '))}</p>`).join('')}</div>`).join('') + `<div class="an"><h2>Yanıt anahtarı</h2>${an}</div>`]);
    const nk = J.v.reduce((a, s) => a + s.k.length, 0);
    Y.push([k + '-kelime', 'Kelime listesi', nk + ' kelime, anlam ve örnek cümle', bas(l, 'Kelime listesi', AD[l] + ' · ' + nk + ' kelime') + J.v.map(s => `<h2>${E(s.ad)}${s.alt ? ' · ' + E(s.alt) : ''}</h2><div class="k">${s.k.map(w => `<div><b>${E(w[0])}</b> ${E(w[1])}<br><small>${E(w[2])}</small></div>`).join('')}</div>`).join('')]);
    J.g.forEach((d, n) => Y.push([k + '-g' + n, d.ad, d.alt + ' · anlatım, 3 alıştırma, yanıtlar', konu(l, n, d)]));
    L.push([l, Y.map(y => y.slice(0, 3))]); IS.push(...Y);
  }
  const GR = await genel(); L.push(['GR', GR.map(y => y.slice(0, 3))]); IS.push(...GR);
  if (!pc) fs.writeFileSync('araclar/ingilizce/pdf.json', JSON.stringify(Object.fromEntries(L), null, 0));
  const D = 'araclar/ingilizce/pdf-iz.' + pc + '.json', iz = {}, es = {}; for (const f of fs.readdirSync('araclar/ingilizce')) if (/^pdf-iz/.test(f)) Object.assign(es, oku('araclar/ingilizce/' + f));
  const b = await chromium.launch(), p = await b.newPage(); let n = 0;
  for (let i = pc; i < IS.length; i += tp) {
    const [f, , , h] = IS[i], z = crypto.createHash('md5').update(h).digest('hex').slice(0, 10), o = `ingilizce/pdf/${f}.pdf`; iz[f] = z; if (es[f] === z && fs.existsSync(o)) continue;
    await p.setContent(h); await p.evaluate(() => document.fonts.ready);
    await p.pdf({ path: o, format: 'A4', printBackground: true, preferCSSPageSize: true, displayHeaderFooter: true, headerTemplate: '<i></i>', footerTemplate: '<div style="width:100%;font-size:7.5pt;color:#6b7789;padding:0 15mm;display:flex;justify-content:space-between"><span>Enesler Dil Akademisi</span><span><span class="pageNumber"></span> / <span class="totalPages"></span></span></div>' }); n++;
  }
  fs.writeFileSync(D, JSON.stringify(iz)); await b.close(); console.log(pc, n + ' PDF yazildi, toplam ' + IS.length);
})();
