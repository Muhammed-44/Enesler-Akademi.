# color-mix bilmeyen eski tarayicilar (akilli tahta) icin Pembe'nin isik ve cam kurallari: eaCam'den hesaplanir, <style id="eaPembeEski"> yazilir.
# eaCam ya da Pembe'nin renkleri degisince calistir: python3 araclar/pembe_eski.py
import re, colorsys
P = 'index.html'; s = open(P, encoding='utf-8').read()
s = re.sub(r'<style id="eaPembeEski">.*?</style>\n?', '', s, flags=re.S)
V = dict(re.findall(r'--(\w+):(#\w+)', re.search(r'html\[data-tema=pembe\]\{(--cb1:[^}]*)\}', s).group(1)))
hs = lambda h, sa, l: '#%02x%02x%02x' % tuple(round(x * 255) for x in colorsys.hls_to_rgb(h / 360, l, sa))
V.update({'c0': hs(330, .66, .145), 'panel': hs(332, .66, .22), 'bg': hs(330, .66, .145)})
def renk(t):
    t = t.strip(); m = re.fullmatch(r'var\(--(\w+)\)', t)
    if m: t = V.get(m[1]) or ''
    if t == 'transparent': return (0, 0, 0, 0)
    m = re.fullmatch(r'rgba\(([\d.,]+)\)', t)
    if m: return tuple(float(x) for x in m[1].split(','))
    if not re.fullmatch(r'#[0-9a-fA-F]{3,8}', t): raise ValueError(t)
    h = t[1:]; h = ''.join(c * 2 for c in h) if len(h) < 6 else h
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + ((int(h[6:], 16) / 255) if len(h) > 6 else 1,)
def karis(m):
    a, o, b = m[1], float(m[2]) / 100, m[3]; x, y = renk(a), renk(b); al = x[3] * o + y[3] * (1 - o)
    r = [(x[i] * x[3] * o + y[i] * y[3] * (1 - o)) / al if al else 0 for i in range(3)]
    return 'rgba(%d,%d,%d,%.3g)' % (*map(round, r), al)
KM = re.compile(r'color-mix\(in srgb,((?:var\(--\w+\)|rgba\([^)]*\)|#\w+)) ([\d.]+)%,((?:var\(--\w+\)|rgba\([^)]*\)|#\w+|transparent))\)')
cam = re.search(r'<style id="eaCam">(.*?)</style>', s, re.S).group(1); cam = re.sub(r'/\*.*?\*/', '', cam, flags=re.S)
O = []; atla = 0
for sel, d in re.findall(r'([^{}@]+)\{([^{}]*color-mix[^{}]*)\}', cam):
    sel = sel.strip()
    if 'pembe' in sel: sel = re.sub(r'html:is\([^()]*\)', 'html[data-tema=pembe]', sel)
    elif 'html:not([data-tema=beyaz])' in sel: sel = sel.replace('html:not([data-tema=beyaz])', 'html[data-tema=pembe]')
    else: continue
    g = []
    for x in re.split(r';(?![^(]*\))', d):
        if 'color-mix' not in x: 
            if re.match(r'\s*--c[amzk]+:', x): g.append(x)
            continue
        try:
            while True:
                y = KM.sub(karis, x)
                if y == x: break
                x = y
        except ValueError: atla += 1; continue
        if 'color-mix' in x: atla += 1; continue
        g.append(x)
    if g: O.append(sel + '{' + ';'.join(g) + '}')
a = '<style id="eaModCss">'; assert s.count(a) == 1
s = s.replace(a, '<style id="eaPembeEski">@supports not (color:color-mix(in srgb,red,blue)){\n' + '\n'.join(O) + '\nhtml[data-tema=pembe]{background:var(--cd0)!important}\nhtml[data-tema=pembe] body #sidebar#sidebar#sidebar{background:var(--cd0)!important}\n}</style>\n' + a)
open(P, 'w', encoding='utf-8').write(s); print(len(O), 'kural', atla, 'atlandi', sum(map(len, O)), 'bayt')
