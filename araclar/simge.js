// Uygulama simgesinin PNG'leri (yeni logo, adacayi zemin). Once: python3 araclar/logo_ciz.py simge ; sonra: node araclar/simge.js [android klasoru]
// logo/simge-{180,192,512}.png: iPhone "Ana Ekrana Ekle", bilgisayar ve tahtada "Yukle". Klasor verilirse APK simgeleri de yazilir.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const KOK = path.join(__dirname, '..'), V = fs.readFileSync(__dirname + '/tema_bekleyen/logo_simge.svg', 'utf8');
const W = +/viewBox="\S+ \S+ (\S+)/.exec(V)[1], ZEMIN = /<rect[^>]*fill="(#\w+)"/.exec(V)[1], IC = V.replace(/^[\s\S]*?<rect[^>]*\/>/, '').replace('</svg>', '');
// kose: zemin kosesi (0 kare, .22 yuvarlatilmis, .5 daire); null = zeminsiz on katman (108 birimlik alanin 72'si gorunur)
const svg = (n, kose) => { const w = kose === null ? W * 1.5 : W; return `<svg xmlns="http://www.w3.org/2000/svg" width="${n}" height="${n}" viewBox="${-w / 2} ${-w / 2} ${w} ${w}">` + (kose === null ? '' : `<rect x="${-w / 2}" y="${-w / 2}" width="${w}" height="${w}" rx="${kose * w}" fill="${ZEMIN}"/>`) + IC + '</svg>'; };
(async () => {
  const b = await chromium.launch(), p = await b.newPage({ deviceScaleFactor: 1 }), L = [['logo/simge-180.png', 180, 0], ['logo/simge-192.png', 192, .22], ['logo/simge-512.png', 512, .22]].map(x => [path.join(KOK, x[0]), x[1], x[2]]);
  const A = process.argv[2]; if (A) for (const [d, k] of [['mdpi', 1], ['hdpi', 1.5], ['xhdpi', 2], ['xxhdpi', 3], ['xxxhdpi', 4]]) { const r = `${A}/app/src/main/res/mipmap-${d}/ic_launcher`; L.push([r + '.png', 48 * k, .22], [r + '_round.png', 48 * k, .5], [r + '_foreground.png', 108 * k, null]); }
  for (const [f, n, k] of L) { await p.setViewportSize({ width: n, height: n }); await p.setContent('<body style="margin:0;font-size:0">' + svg(n, k)); await p.screenshot({ path: f, omitBackground: true }); console.log(path.basename(path.dirname(f)) + '/' + path.basename(f), n, fs.statSync(f).size); }
  await b.close();
})();
