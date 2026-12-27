# "Adacayi" temasi: Acik Tema'nin butun renk kurallarini adacayi grisi / sicak bej / bordo ailesine cevirir,
# sonuna araclar/tema_adacayi.css'i ekler ve js/tema-adacayi.css dosyasina yazar. Dosya yalniz bu tema secilince iner.
# Acik Tema kurallari ya da araclar/tema_adacayi.css degisince calistir: python3 araclar/tema_adacayi.py
import re, colorsys, hashlib, sys
P, C = 'index.html', 'js/tema-adacayi.css'
AYNI = '--ayni' in sys.argv  # sinama: renkleri degistirmeden yalniz on ekle yazar (siralama bozulmus mu diye)
s = open(P, encoding='utf-8').read()

# rol: z zemin, y yazi, c cizgi, g golge
Z = [(.995, '#f0dccb'), (.975, '#ecd5c1'), (.95, '#e9cdb6'), (.89, '#e5c4a9'), (.8, '#d3ab8e'), (.6, '#a98069')]
CZ = [(.89, '#8b6f60'), (.8, '#7d5a4c'), (.6, '#6b4035')]
OZEL = {  # dogru cevap yesili ve bilgi mavisi kendi anlamini korur, palete yakin tona iner
    '16a34a': '#5d7a2e', '15803d': '#4d6b25', '166534': '#3c5620', '22c55e': '#6f8f3a', '059669': '#4f6f2f', 'dcfce7': '#e3e2bd',
    'fee2e2': '#f4c4b4', 'fde8e8': '#f4c9ba', 'fde2e2': '#f4c4b4'}

def hx(h, sa, l):
    r, g, b = colorsys.hls_to_rgb((h % 360) / 360, l, sa)
    return '#%02x%02x%02x' % (round(r * 255), round(g * 255), round(b * 255))

def basamak(L, l):
    for e, c in L:
        if l >= e: return c
    return L[-1][1]

def cevir(h, rol):
    if len(h) in (3, 4): h = ''.join(c * 2 for c in h)
    h = h.lower(); a = h[6:]; k = h[:6]
    if AYNI: return '#' + h
    if k in OZEL: return OZEL[k] + a
    r, g, b = (int(k[i:i + 2], 16) / 255 for i in (0, 2, 4))
    hu, l, sa = colorsys.rgb_to_hls(r, g, b); hu *= 360; kr = max(r, g, b) - min(r, g, b)
    if rol == 'g': return ('#2a0405' if l < .55 else '#fff3e8') + a
    renkli = kr > .16 and sa > .28
    if l >= .8 and (kr < .13 or l > .93):  # beyaz ve acik griler
        if rol == 'y': return ('#ffefe1' if l > .9 else '#f1d9c6') + a
        return basamak(CZ if rol == 'c' else Z, l) + a
    if not renkli or (195 <= hu <= 235 and l < .36 and sa < .5):  # koyu ve orta griler
        if l < .36: return ('#530506' if rol == 'z' and not a else hx(3, .55 if l < .16 else .42, max(.085, l * .72 + .03))) + a
        if l < .6: return ('#4c2521' if rol == 'y' else '#7d5a4c') + a
        return ('#5a322a' if rol == 'y' else basamak(CZ if rol == 'c' else Z, l)) + a
    if 100 <= hu <= 185: return (basamak(CZ if rol == 'c' else Z, l) if l > .7 else hx(359, .86, max(.13, min(.27, l * .75)))) + a
    if 185 < hu <= 235: return ('#dedac6' if l > .8 else '#8b8a7a' if l > .5 else '#4b4a3a') + a
    if 235 < hu <= 320: return ('#efc9bb' if l > .8 else '#7d1013') + a
    if 12 <= hu <= 62: return ('#fbe6cb' if l > .85 else '#a9713c' if l > .5 else '#5f3410') + a
    return '#' + h  # kirmizi: uyari

def rolu(p):
    p = p.strip().lower()
    if p.startswith('--'): return 'z'
    if 'shadow' in p or p in ('filter',): return 'g'
    if p.startswith('background'): return 'z'
    if p.startswith(('border', 'outline', 'column-rule')): return 'c'
    return 'y'

RENKLI = re.compile(r'^(-webkit-text-fill-color|-webkit-text-stroke.*|color|background.*|border.*|outline.*|box-shadow|text-shadow|filter|backdrop-filter|-webkit-backdrop-filter|fill|stroke|opacity|--.*|caret-color|accent-color|scrollbar-color)$')

def parcala(t, ay):  # ayraca gore, parantez ve tirnak disinda bol
    o, d, q, son = [], 0, '', 0
    for n, c in enumerate(t):
        if q:
            if c == q: q = ''
        elif c in '"\'': q = c
        elif c in '([': d += 1
        elif c in ')]': d -= 1
        elif c == ay and d == 0: o.append(t[son:n]); son = n + 1
    return o + [t[son:]]

def govde(d):
    o = []
    for x in parcala(d, ';'):
        if ':' not in x: continue
        p, v = x.split(':', 1); p = p.strip()
        if not RENKLI.match(p.lower()): continue
        rol = rolu(p); u = []
        v = re.sub(r'url\((?:"[^"]*"|\'[^\']*\'|[^)]*)\)', lambda m: u.append(m.group(0)) or '\0%d\0' % (len(u) - 1), v)
        v = re.sub(r'#[0-9a-fA-F]{3,8}\b', lambda m: cevir(m.group(0)[1:], rol), v)
        def rg(m):
            q = [t for t in re.split(r'[,\s/]+', m.group(1).strip()) if t]
            if len(q) < 3 or any('%' in t or not re.match(r'^[\d.]+$', t) for t in q[:3]): return m.group(0)
            al = '' if len(q) < 4 else '%02x' % round(255 * (float(q[3][:-1]) / 100 if q[3].endswith('%') else float(q[3])))
            return cevir('%02x%02x%02x' % tuple(int(float(t)) for t in q[:3]) + al, rol)
        v = re.sub(r'rgba?\(([^()]*)\)', rg, v)
        if not AYNI: v = re.sub(r'(?<![\w-])white(?![\w-])', cevir('fff', rol), v)
        v = re.sub('\0(\\d+)\0', lambda m: u[int(m.group(1))], v)
        o.append(p + ':' + v.strip())
    return ';'.join(o)

def kurallar(t, med=''):
    i = 0
    while True:
        j = t.find('{', i)
        if j < 0: return
        bas = t[i:j].strip(); d = 1; k = j + 1; q = ''
        while k < len(t) and d:
            c = t[k]
            if q: q = '' if c == q else q
            elif c in '"\'': q = c
            elif c == '{': d += 1
            elif c == '}': d -= 1
            k += 1
        ic = t[j + 1:k - 1]; i = k
        if bas.startswith('@media') or bas.startswith('@supports'): yield from kurallar(ic, bas)
        elif not bas.startswith('@'): yield med, bas, ic

ON = re.compile(r'\[data-tema=["\']?beyaz["\']?\]|\.tema-acik')
o, atla = [], []
for bas, st in re.findall(r'<style([^>]*)>(.*?)</style>', s, re.S):
    if 'eaAkd' in bas: continue
    st = re.sub(r'/\*.*?\*/', '', st, flags=re.S)
    if 'beyaz' not in st and 'tema-acik' not in st: continue
    for med, sel, d in kurallar(st):
        L = []
        for x in parcala(sel, ','):
            x = x.strip(); y = re.sub(r':not\([^()]*\)', '', x)
            if not ON.search(y): continue
            if 'tema-akd' in x and ':is([data-tema=beyaz],.tema-akd)' not in x: continue
            if re.search(r'\bhtml(?=[.\[:])', x): L.append(re.sub(r'\bhtml(?=[.\[:])', 'html.tema-adc', x, count=1))
            elif x.startswith(('.tema-acik', '[data-tema')): L.append('.tema-adc' + x)
            else: atla.append(x)
        g = govde(d) if L else ''
        if g: o.append((med, ','.join(L) + '{' + g + '}'))
el = '' if AYNI else open('araclar/tema_adacayi.css', encoding='utf-8').read().strip()
el = re.sub(r'\n?/\*.*?\*/', '', el, flags=re.S).strip()
el = el.replace('@@', 'html.tema-adc[data-tema=beyaz][data-tema]').replace('##', 'body' + ''.join(':not(#_%s)' % c for c in 'abcdefghijkl'))
r, son = [], ''
for med, k in o:  # ardisik ayni medya kurallari tek blokta
    if med != son:
        if son: r.append('}')
        if med: r.append(med + '{')
        son = med
    r.append(k)
if son: r.append('}')
B = '/* araclar/tema_adacayi.py uretir, elle degistirme */\n' + '\n'.join(r) + '\n' + el + '\n'
B = (lambda t: re.sub(r'\.\./(logo/[\w-]+\.svg)(\?v=\w+)?', lambda m: '../%s?v=%s' % (m[1], hashlib.md5(open(m[1], 'rb').read()).hexdigest()[:8]), t))(B)  # logo surum damgasi
for x in r + el.split('\n'):
    if x.count('(') != x.count(')'): raise SystemExit('BOZUK KURAL: ' + x[:200])
if B.count('{') != B.count('}'): raise SystemExit('BOZUK KUME')
if AYNI: open(sys.argv[-1], 'w', encoding='utf-8').write(B); print(len(o), 'kural (ayni)'); raise SystemExit
open(C, 'w', encoding='utf-8').write(B)
h = hashlib.md5(B.encode()).hexdigest()[:8]
s2 = re.sub(r"js/tema-adacayi\.css\?v=\w+", 'js/tema-adacayi.css?v=' + h, s)
if s2 != s: open(P, 'w', encoding='utf-8').write(s2)
print(len(o), 'kural', len(B) // 1024, 'KB', h, 'atlanan', atla[:5])
