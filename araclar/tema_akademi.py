# "Akademi" temasi: Acik Tema'nin kurallarindaki yesil ve altin tonlari lacivert ailesine cevirip
# index.html icindeki <style id="eaAkd"> blogunu yeniden yazar. Acik Tema kurallari degisince calistir.
import re, colorsys
P = 'index.html'
s = open(P, encoding='utf-8').read()
el = open('araclar/tema_akademi.css', encoding='utf-8').read().strip()
s = re.sub(r'<style id="eaAkd">.*?</style>\n?', '', s, flags=re.S)

def cevir(hx, zemin=False):
    h = hx[1:]
    k = len(h) in (3, 4)
    if len(h) not in (3, 4, 6, 8): return None
    f = ''.join(c * 2 for c in h) if k else h
    r, g, b = (int(f[i:i + 2], 16) / 255 for i in (0, 2, 4))
    a = f[6:]
    hu, l, sa = colorsys.rgb_to_hls(r, g, b)
    hu *= 360
    if zemin and l > .9 and (sa < .12 or l > .985 or 125 <= hu <= 260):
        r, g, b = colorsys.hls_to_rgb(42 / 360, .98 if l > .985 else l - .01, .7 if l > .985 else .4)
        return '#%02x%02x%02x%s' % (round(r * 255), round(g * 255), round(b * 255), a)
    if sa < .06 or l > .985: return None
    if 125 <= hu <= 182: n = (219, min(.57, sa * .95))
    elif 28 <= hu <= 52 and sa > .25 and l < .62: n = (219, .32)
    else: return None
    if .28 < l < .45: l *= .9
    r, g, b = colorsys.hls_to_rgb(n[0] / 360, l, n[1])
    return '#%02x%02x%02x%s' % (round(r * 255), round(g * 255), round(b * 255), a)

def govde(d):
    out = []
    for x in re.split(r';(?![^(]*\))', d):
        if ':' not in x or 'url(' in x: continue
        zm = x.strip().startswith('background')
        y = re.sub(r'#[0-9a-fA-F]{3,8}\b', lambda m: cevir(m.group(0), zm) or m.group(0), x)
        def rg(m):
            v = [float(t) for t in m.group(2).split(',')[:3]]
            c = cevir('#%02x%02x%02x' % tuple(int(t) for t in v), zm)
            if not c: return m.group(0)
            q = [str(int(c[i:i + 2], 16)) for i in (1, 3, 5)] + m.group(2).split(',')[3:]
            return m.group(1) + '(' + ','.join(q) + ')'
        y = re.sub(r'(rgba?)\(([\d.,\s]+)\)', rg, y)
        if y != x or (zm and re.search(r':\s*(transparent|none)\b', x)): out.append(y.strip())
    return ';'.join(out)

def bol(sel):
    # secicileri virgulden ayir; ic ice parantezlerin icindeki virgule dokunma
    o, d, son = [], 0, 0
    for n, c in enumerate(sel):
        if c in '([': d += 1
        elif c in ')]': d -= 1
        elif c == ',' and d == 0: o.append(sel[son:n]); son = n + 1
    return o + [sel[son:]]

cikti = []
sade = []
for bas, st in re.findall(r'<style([^>]*)>(.*?)</style>', s, re.S):
    if 'eaCam' in bas: continue  # degiskenlerle calisir, Sade'ye zaten uyar
    st = re.sub(r'/\*.*?\*/', '', st, flags=re.S)
    if 'beyaz' not in st and 'tema-acik' not in st: continue
    for parca in st.split('}'):
        if '{' not in parca: continue
        sel, d = parca.rsplit('{', 1)
        med = ''
        if '{' in sel: med, sel = sel.rsplit('{', 1); med = med.strip()
        if '@' in med and 'media' not in med: continue
        L = [x.strip() for x in bol(sel) if re.search(r'data-tema="?\'?beyaz|tema-acik', x)]
        if not L: continue
        g = govde(d)
        if not g: continue
        if not re.search(r'#|rgb', g): sade.append(len(cikti))
        L = [re.sub(r'\bhtml(?=[.\[])', 'html.tema-akd', x, count=1) if re.search(r'\bhtml[.\[]', x) else '.tema-akd' + x if x.startswith(('.tema-acik', '[data-tema')) else None for x in L]
        L = [x for x in L if x]
        if not L: continue
        k = ','.join(L) + '{' + g + '}'
        cikti.append(med + '{' + k + '}' if med.startswith('@') else k)
# sohbet duvar kagidi: desen ayni, zemin fildisi
m = re.search(r'tema-acik #page-sohbet\{background-color:#eef2f7!important;background-image:(url\("[^"]*"\)),linear-gradient', s)
el += '\nhtml.tema-akd[data-tema=beyaz] body#_a,html.tema-akd[data-tema=beyaz] body:not(#_a):not(#_b):not(#_c):not(#_d):not(#_e):not(#_f) #page-sohbet#page-sohbet{background-color:#fffdf6!important;background-image:' + m.group(1) + ',linear-gradient(180deg,#fffefa,#fdf5e3)!important}'
B = '<style id="eaAkd">\n' + '\n'.join(dict.fromkeys(cikti)) + '\n' + el + '\n</style>\n'
for x in cikti + el.split('\n'):
    if x.count('(') != x.count(')') or x.count('{') != x.count('}'): raise SystemExit('BOZUK KURAL: ' + x[:200])
i = s.index('<!--/STIL-->')
s = s[:i] + B + s[i:]
open(P, 'w', encoding='utf-8').write(s)
print(len(cikti), 'kural', len(B) // 1024, 'KB')
