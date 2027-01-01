# Yonetici temalari: Adacayi'nin renklerini 7 palete cevirir. tema_adacayi.py ya da verse.html degisince calistir.
# Uretir: js/tema-<id>.css, js/verse-pal.css, verse/logo-<id>.svg, logo/<id>.svg ve index.html/js/verse.js icindeki PAL satiri + surum damgalari.
import re, json, hashlib, colorsys
PAL = {  # id: (ad, koyu vurgu, zemin, bej, acik)
 'lacivert': ('Lacivert', '#182C45', '#82909A', '#E5D4B8', '#F5F1E9'), 'koyuyesil': ('Koyu Yeşil', '#244638', '#829487', '#DCCFB6', '#F4F1E8'),
 'haki': ('Haki', '#46513A', '#A6A58F', '#E5DCC5', '#F5F0E5'), 'gulkurusu': ('Gül Kurusu', '#563746', '#A68B91', '#E5CFCB', '#F5EEEA'),
 'kahverengi': ('Kahverengi', '#593D2B', '#A58A70', '#E4CFB3', '#F4EBDD'), 'kiremit': ('Kiremit', '#913F2D', '#B99A83', '#E8D1B9', '#F6F0E7'),
 'antrasit': ('Antrasit', '#343638', '#858585', '#D6D1C9', '#F1EFEB')}
KAL = {'#9c1c1c', '#b42318', '#b91c1c', '#991b1b', '#be123c', '#7f1d1d', '#9a2a1f', '#e0242b'}
rgb = lambda h: [int(h[i:i+2], 16) / 255 for i in (1, 3, 5)]
hx = lambda a: '#' + ''.join('%02x' % round(min(1, max(0, x)) * 255) for x in a)
def hls(a): h, l, s = colorsys.rgb_to_hls(*a); return h * 360, l, s
un = lambda h, l, s: hx(colorsys.hls_to_rgb(h % 360 / 360, min(1, max(0, l)), min(1, max(0, s))))
mix = lambda a, b, t: hx([x * (1 - t) + y * t for x, y in zip(rgb(a), rgb(b))])
def par(h): return sum(k * (x / 12.92 if x <= .03928 else ((x + .055) / 1.055) ** 2.4) for k, x in zip((.2126, .7152, .0722), rgb(h)))
def kon(a, b): x, y = par(a), par(b); return (max(x, y) + .05) / (min(x, y) + .05)
def ayar(p):  # baslik zeminde rahat okunsun: vurgu biraz koyulur, zemin biraz acilir
    ad, a, b, c, d = p; a0 = a; n = 0
    while kon(a, b) < 4.4 and n < 30:
        n += 1; h, l, s = hls(rgb(a)); a = un(h, l * .965, s); h, l, s = hls(rgb(b)); b = un(h, min(.7, l + .009), s)
    return ad, a.lower(), b.lower(), c.lower(), d.lower()
PAL = {k: ayar(v) for k, v in PAL.items()}
def cev(c, p):  # index.html icindeki palC ile ayni
    x = c[:7].lower(); al = c[7:]
    if x in KAL: return c
    h, l, s = hls(rgb(x))
    if 60 < h < 330: return c
    A, B, C = (hls(rgb(q)) for q in p[1:4])
    if h >= 40 and s < .2: r = un(B[0], l * .8, min(.2, B[2] + .05)) if l < .4 else un(B[0], B[1] + (l - .561), B[2])
    elif l >= .62 and h >= 10: r = p[4] if l > .9 else mix(p[3], p[4], (l - .782) / .17) if l > .782 else un(C[0], C[1] + (l - .782), C[2])
    elif (h > 330 or h < 10) and s >= .7 and l >= .13: r = un(A[0], max(A[1] * .75, A[1] + (l - .173) * (.2 if l > .173 else .9)), A[2])
    elif l < .3: r = un(A[0], l, min(s, A[2] * .9))
    else: r = mix(p[1], p[3], min(.75, (l - .17) / .62))
    return r + al
def boya(t, p):
    def f(m):
        c = m[2]
        if len(c) in (3, 4): c = ''.join(q * 2 for q in c)
        if len(c) not in (6, 8): return m[0]
        r, g, b = rgb('#' + c)
        return m[0] if max(r, g, b) - min(r, g, b) < .012 else m[1] + cev('#' + c, p)[1:]
    return re.sub(r'(#|%23)([0-9a-fA-F]{3,8})(?![\w-])', f, t)
oku = lambda f: open(f, encoding='utf-8').read()
def yaz(f, t):
    open(f, 'w', encoding='utf-8').write(t); return hashlib.md5(t.encode()).hexdigest()[:8]
def logo(t, p):  # logo/adacayi*.svg -> temanin tonlari (soluk ve golge tonlari temanin zemininden ve bejinden)
    h, l, s = hls(rgb(p[2])); A = dict(zip('530506 e5c4a9 f0dccb cdcebd a8a79b c9a189 b98f78'.split(),
        (p[1], p[3], p[4], un(h, .775, min(.26, s + .08) if s > .03 else s), un(h, .635, s), mix(p[3], p[1], .19), mix(p[3], p[1], .31))))
    return re.sub('#([0-9a-f]{6})', lambda m: A[m[1]], t)
damga = lambda t: re.sub(r'\.\./(logo/[\w-]+\.svg)(\?v=\w+)?', lambda m: '../%s?v=%s' % (m[1], hashlib.md5(open(m[1], 'rb').read()).hexdigest()[:8]), t)
tc, lg, v = oku('araclar/taban/tema.css'), oku('araclar/taban/verse-logo.svg'), oku('verse.html')
kur = re.findall(r'(?:^|(?<=[}>;\n]))((?:[^{}<>\n]*data-tm=adacayi[^{}]*)\{[^{}]*\})', v)
S, O = {}, ['/* araclar/yeni_temalar.py uretir, elle degistirme */']
for k, p in PAL.items():
    yaz('verse/logo-%s.svg' % k, boya(lg, p))
    for x in ('', '-k'): yaz('logo/%s%s.svg' % (k, x), logo(oku('araclar/taban/logo%s.svg' % x), p))
    h, l, s = hls(rgb(p[1])); t = damga(boya(tc, p).replace('logo-adacayi.svg', 'logo-%s.svg' % k).replace('logo/adacayi', 'logo/' + k))
    t = t.replace('hue-rotate(-38deg) saturate(2.1)', 'hue-rotate(%ddeg) saturate(%.1f)' % (h - 40, .3 + s * 2))
    S[k] = yaz('js/tema-%s.css' % k, t)
    for r in kur: O.append(boya(r, p).replace('data-tm=adacayi]', 'data-tm=adacayi][data-pal=%s]' % k).strip())
    print(k, p[1:3], 'baslik/zemin %.1f' % kon(p[1], p[2]), 'yazi/zemin %.1f' % kon(cev('#2c0e0d', p), p[2]), 'acik yazi/dugme %.1f' % kon(cev('#f0dccb', p), p[1]))
vs = yaz('js/verse-pal.css', '\n'.join(O) + '\n')
s = oku('index.html'); J = json.dumps({k: list(p) + [S[k]] for k, p in PAL.items()}, ensure_ascii=False, separators=(',', ':'))
s, n = re.subn(r'/\*PAL\*/.*?/\*PAL-\*/', lambda m: '/*PAL*/' + J + '/*PAL-*/', s); assert n == 1; open('index.html', 'w', encoding='utf-8').write(s)
j = oku('js/verse.js'); j, n = re.subn(r"js/verse-pal\.css\?v=\w*", 'js/verse-pal.css?v=' + vs, j); assert n == 1; open('js/verse.js', 'w', encoding='utf-8').write(j)
print(len(kur), 'verse kurali', vs)
