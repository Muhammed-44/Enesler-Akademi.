# Yeni acilis ve giris ekrani (yalniz Admin cihazinda): araclar/giris.css + tema renkleri -> js/acilis.css
# index.html'deki zemin tablosunu (/*AC*/) ve js/acilis.* damgalarini da yazar. Calistir: python3 araclar/giris.py
import re, json, hashlib
kod = open('araclar/yeni_temalar.py', encoding='utf-8').read(); P = {}; exec(kod[:kod.index('oku = lambda')], P)
AD = 'z k v v1 v2 t n b g y c e o p'.split()
R = {}
def tema(id, *r): R[id] = dict(zip(AD, r))
#            zemin     kart      vurgu     bant1     bant2     baslik    kucuk     bant yazi kutu      yazi      cizgi     hata      olumlu    ipucu
tema('adacayi', '#969588', '#a8a79b', '#530506', '#5f080a', '#440304', '#6a0b0d', '#6a0b0d', '#f0dccb', '#f0dccb', '#2a0a09', '#7d7b6e', '#730a0c', '#173d1f', '#75574b')
tema('varsayilan', '#060505', '#151212', '#a81118', '#c41a22', '#7a0a10', '#e02a32', '#ff8f8f', '#fff4ee', '#201b1b', '#e9e2da', '#3a2f2f', '#ff9d94', '#6fe39a', '#a49a92')
tema('beyaz', '#f4f7f6', '#ffffff', '#236f4c', '#2a7d57', '#1a5539', '#1f6244', '#1f6244', '#ffffff', '#eef3f1', '#1d2320', '#cfd8d4', '#a3161a', '#17613a', '#5d6964')
tema('akademi', '#fbf7ee', '#fffcf5', '#264887', '#2b5096', '#1c3666', '#1c3666', '#264887', '#fffcf5', '#f3ecdd', '#1b1e24', '#ddd3bf', '#a3161a', '#1d5f36', '#6a6455')
tema('zumrut', '#04130b', '#0a2115', '#0f7038', '#127a40', '#0a4f28', '#1fae5b', '#6be8a0', '#f0fff5', '#0f2d1d', '#dcefe3', '#1d3d2b', '#ff9d94', '#6be8a0', '#9bb8a7')
tema('turkuaz', '#031618', '#08272a', '#0b756d', '#0c7f76', '#085751', '#17b3a4', '#62e6d9', '#effffd', '#0c3336', '#d9eeec', '#17403f', '#ff9d94', '#7be8b0', '#97b9b7')
tema('gunbatimi', '#170903', '#28120a', '#ab4009', '#be4a0e', '#7f2c06', '#ee7a30', '#ffb27a', '#fff6ee', '#35190d', '#f3e2d6', '#4a2614', '#ff9d94', '#7be8b0', '#c0a08d')
tema('seker', '#10061b', '#1d0d2f', '#7426bd', '#8b34db', '#4f1885', '#a45cf0', '#d0a8ff', '#faf4ff', '#28133f', '#eadff5', '#38214f', '#ff9d94', '#7be8b0', '#ae9cc0')
tema('pembe', '#1a040e', '#2c0a1b', '#b3125f', '#c91a6d', '#7d0a41', '#f0438f', '#ffb0d2', '#fff2f7', '#3b1026', '#f5dfe9', '#4f1a33', '#ffb09c', '#7be8b0', '#c79cb0')
for k, p in P['PAL'].items():
    R[k] = {a: P['cev'](c, p) for a, c in R['adacayi'].items()}
    R[k].update(e='#6f0a0c', o='#143a1c')
    n = 0  # ipucu yazisi kutuda okunsun
    while P['kon'](R[k]['p'], R[k]['g']) < 4.6 and n < 40: n += 1; h, l, s = P['hls'](P['rgb'](R[k]['p'])); R[k]['p'] = P['un'](h, l * .97, s)
kon = P['kon']; zayif = []
for k, r in R.items():
    for a, b, m in (('t', 'z', 3), ('t', 'k', 3), ('n', 'k', 4.5), ('y', 'k', 4.5), ('y', 'z', 4.5), ('y', 'g', 4.5), ('b', 'v', 4.5), ('b', 'v1', 4.5), ('e', 'k', 4.5), ('o', 'k', 4.5), ('p', 'g', 4.5)):
        if kon(r[a], r[b]) < m: zayif.append('%s %s/%s %.1f' % (k, a, b, kon(r[a], r[b])))
print(len(R), 'tema; zayif karsitlik:', zayif or 'yok')
t = open('araclar/giris.css', encoding='utf-8').read(); t = re.sub(r'/\*.*?\*/', '', t, flags=re.S)
t = t.replace('%%', 'html.yac body .login.login #eaAuth#eaAuth#eaAuth#eaAuth#eaAuth').replace('@@', 'html.yac')
dg = lambda r: ';'.join('--y-%s:%s' % x for x in r.items())
dm = lambda f: hashlib.md5(open(f, 'rb').read()).hexdigest()[:8]
del R['adacayi']  # yalniz renk kalibi; tema uygulamadan kalkti
LG = list(P['PAL'])  # yeni logo (logo/<tema>.svg) kutusuz; eski temalarda eski logo ve kutusu kalir
yl = ''.join('html.yac[data-ac=%s] .y-lg{background:url(../logo/%s.svg?v=%s) center/100%% 100%% no-repeat}\n' % (k, k, dm('logo/%s.svg' % k)) for k in LG) + ','.join('html.yac[data-ac=%s] .y-lg img' % k for k in LG) + '{visibility:hidden}\n'
css = '/* araclar/giris.py uretir, elle degistirme. Yalniz Admin cihazinda yuklenir. */\n' + ''.join('html.yac%s{%s}\n' % ('' if k == 'lacivert' else '[data-ac=%s]' % k, dg(r)) for k, r in R.items()) + '\n'.join(x for x in t.split('\n') if x.strip()) + '\n' + yl
open('js/acilis.css', 'w', encoding='utf-8').write(css)
j = open('js/acilis.js', encoding='utf-8').read()
j, n = re.subn(r'/\*LG\*/.*?/\*LG-\*/', lambda m: '/*LG*/' + json.dumps({k: dm('logo/%s-k.svg' % k) for k in LG}, separators=(',', ':')) + '/*LG-*/', j); assert n == 1, n
# ana ekran simgesi (logo/simge-*.png: araclar/simge.js) ve Admin'in uygulama tanimi: damgalar
m = open('logo/uygulama.webmanifest', encoding='utf-8').read(); m, n = re.subn(r'(simge-\d+\.png)(\?v=\w+)?', lambda x: x[1] + '?v=' + dm('logo/' + x[1]), m); assert n == 2, n
open('logo/uygulama.webmanifest', 'w', encoding='utf-8').write(m)
j, n = re.subn(r'(logo/(?:uygulama\.webmanifest|simge-180\.png))\?v=\w*', lambda x: x[1] + '?v=' + dm(x[1]), j); assert n == 2, n
open('js/acilis.js', 'w', encoding='utf-8').write(j)
s = open('index.html', encoding='utf-8').read()
s, n = re.subn(r'/\*AC\*/.*?/\*AC-\*/', lambda m: '/*AC*/' + json.dumps({k: r['z'] for k, r in R.items()}, separators=(',', ':')) + '/*AC-*/', s); assert n == 1, n
for f in ('js/acilis.css', 'js/acilis.js'):
    s, n = re.subn(re.escape(f) + r'\?v=\w*', f + '?v=' + dm(f), s); assert n == 1, (f, n)
open('index.html', 'w', encoding='utf-8').write(s); print('js/acilis.css', len(css), 'bayt', dm('js/acilis.css'), dm('js/acilis.js'))
