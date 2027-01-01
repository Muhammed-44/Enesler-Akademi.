# Ayni secici ve ayni @media icinde, sonradan ayni ozellikle ezilen eski satirlari siler. python3 araclar/stil_ezilen.py [yaz]
import re, sys
YENI = re.compile(r'color-mix|dvh|svh|lvh|env\(|min\(|max\(|clamp\(|-webkit-|image-set|fit-content|inset|conic|\bclip\b|sticky|balance|pretty|subgrid|has\(')
def bol(x, a):
    o = []; d = 0; b = ''; q = ''
    for c in x:
        if q:
            b += c; q = '' if c == q else q; continue
        if c in '"\'': q = c
        d += c in '(['; d -= c in ')]'
        if c == a and d == 0: o.append(b); b = ''; continue
        b += c
    return o + [b]
def son(t, i):
    d = 0; q = ''
    while i < len(t):
        c = t[i]
        if q: q = '' if c == q else q
        elif c in '"\'': q = c
        elif c == '{': d += 1
        elif c == '}':
            d -= 1
            if not d: return i
        i += 1
def topla(t, o, ort, R):
    i = 0
    while 1:
        m = re.compile(r'\s*(/\*.*?\*/\s*)*', re.S).match(t, i); i = m.end(); a = t.find('{', i)
        if a < 0: return
        sel = t[i:a]
        if ';' in sel and sel.lstrip().startswith('@'): i = t.index(';', i) + 1; continue
        b = son(t, a)
        if b is None: return
        s = ' '.join(sel.split())
        if s.startswith(('@media', '@supports')): topla(t[a+1:b], o + a + 1, ort + '|' + s, R)
        elif not s.startswith('@'): R.append((ort, s, o + a + 1, t[a+1:b]))
        i = b + 1
def calis(s):
    R = []
    for m in re.finditer(r'<style([^>]*)>(.*?)</style>', s, re.S):
        if 'media=' not in m.group(1): topla(m.group(2), m.start(2), '', R)
    son_ = {}; yer = []; n = 0
    for ort, sel, p, g in reversed(R):
        if '/*' in g: continue
        k = (ort, sel); D = son_.setdefault(k, {}); tut = []; eski = bol(g, ';')
        for x in reversed(eski):
            if ':' not in x: tut.append(x); continue
            ad, v = x.split(':', 1); ad = ad.strip().lower(); im = '!important' in v.replace(' ', '')
            if ad in D and (D[ad] or not im): n += 1; continue
            if not YENI.search(v): D[ad] = D.get(ad, False) or im
            tut.append(x)
        if len(tut) != len(eski): yer.append((p, p + len(g), ';'.join(reversed(tut))))
    for a, b, y in yer: s = s[:a] + y + s[b:]
    s2 = s
    return s2, n
if __name__ == '__main__':
    for f in ('index.html', 'ak.html', 'verse.html'):
        s = open(f, encoding='utf-8').read(); y, n = calis(s); print(f, n, 'satir', len(s) - len(y), 'harf')
        if 'yaz' in sys.argv: open(f, 'w', encoding='utf-8').write(y)
