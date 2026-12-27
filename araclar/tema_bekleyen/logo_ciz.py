# Yeni uygulama logosu (TASARIM, onay bekliyor, sitede kullanilmiyor). Eski logonun sekli (sekiz koseli yildiz, kucuk yildiz, rahlede kitap)
# duz ve mat cizilir, renkler temadan gelir. Calistir: pip install shapely; python3 araclar/tema_bekleyen/logo_ciz.py [cikti klasoru]
# Uretir: tam-<tema>.svg (buyuk), kucuk-<tema>.svg (64 px alti, kalin cizgi), simge-<tema>.svg (telefon simgesi)
import sys, math, os
from shapely.geometry import Polygon, box, LineString, MultiPolygon, Point
from shapely.affinity import rotate, scale, translate
from shapely.ops import unary_union
M = dict(join_style=2, mitre_limit=8)
b = lambda g, d: g.buffer(d, **M)
def bez(p0, p1, p2, p3, n=24): return [tuple((1-t)**3*a+3*(1-t)**2*t*q+3*(1-t)*t*t*c+t**3*d for a, q, c, d in zip(p0, p1, p2, p3)) for t in [i/n for i in range(n+1)]]
def egri(*s):  # ('M',p) ('L',p) ('C',p1,p2,p3)
    o = []
    for k in s:
        if k[0] in 'ML': o.append(k[1])
        else: o += bez(o[-1], *k[1:])[1:]
    return o
ay = lambda g: scale(g, -1, 1, origin=(0, 0))
def d(g):  # sekil -> svg yolu
    if g.is_empty: return ''
    gs = [q for q in getattr(g, 'geoms', [g]) if q.geom_type == 'Polygon' and q.area > 6]
    f = lambda r: 'M' + 'L'.join('%.1f %.1f' % p for p in list(r.simplify(.12).coords)[:-1]) + 'Z'
    return ''.join(f(q.exterior) + ''.join(f(i) for i in q.interiors) for q in gs)
def yol(g, renk): return '<path fill="%s" fill-rule="evenodd" d="%s"/>' % (renk, d(g)) if not g.is_empty else ''
def yildiz8(r, cx=0, cy=0): h = r / math.sqrt(2); k = box(-h, -h, h, h); return translate(unary_union([k, rotate(k, 45)]), cx, cy)
def isik(r, ic, cx, cy, n=8): return Polygon([(cx + (r if i % 2 == 0 else ic) * math.sin(i*math.pi/n), cy - (r if i % 2 == 0 else ic) * math.cos(i*math.pi/n)) for i in range(2*n)])
A = 300; D = A * math.sqrt(2)
SQ = box(-A, -A, A, A); DI = rotate(SQ, 45)


kes = lambda g, *k: g.difference(unary_union(list(k)))
cift = lambda G: unary_union([G, ay(G)])
def kitap(n=3, ad=34, cz=5, kl=268, ay_x=226, ay_y=338, kal=45):  # acik kitap + rahle; sol yari cizilir, sag yari aynasi
    m = .407
    sayfa = Polygon(egri(('M', (0, 6)), ('C', (-40, -50), (-108, -68), (-166, -54)), ('L', (-230, 72)), ('C', (-162, 56), (-62, 74), (0, 138))))
    blok = Polygon(egri(('M', (-230, 72)), ('C', (-162, 56), (-62, 74), (0, 138)), ('L', (0, 208)), ('L', (-248, 208 - 248 * m))))
    tahta = Polygon([(-kl, 222 - kl * m), (ay_x, 222 + ay_x * m), (ay_x, ay_y), ((ay_y - 222 - kal) / m, ay_y), (-kl, 222 + kal - kl * m)])
    ciz = []
    for i in range(n):
        y = -6 + i * ad; x = i * ad * .5
        ciz.append(LineString(egri(('M', (-150 - x, y - 14)), ('C', (-108 - x * .8, y - 24), (-62 - x * .45, y - 6), (-30 - x * .1, y + 28)))).buffer(cz, cap_style=2))
    return sayfa, blok, tahta, ciz
def halka(e, w): return lambda K: b(K, -e).difference(b(K, -(e + w)))
def ters_T(X, ol, yy, uc):  # uc = seride birakilacak pay: ust kollar egik karenin ic kenarina paralel biter
    ic = scale(translate(b(DI, -uc), 0, -yy), 1 / ol, 1 / ol, origin=(0, 0))
    return unary_union([X.intersection(box(-900, -900, 900, 222)).intersection(ic), X.intersection(box(-900, 222, 900, 900))])
def orta(o, c, yy=0, ol=1, n=3, ad=34, cz=5, bos=12, rk=('s', 's2'), bk=('g', 'g2'), uc=0, **kw):  # isik soldan: sol yarisi acik, sag yarisi koyu tonda (duz iki ton)
    sayfa, blok, tahta, ciz = kitap(n, ad, cz, **kw)
    T = lambda G: translate(scale(G, ol, ol, origin=(0, 0)), 0, yy)
    X = unary_union([tahta, ay(tahta)]); X = ters_T(X, ol, yy, uc) if uc else X; tahta = X; sol = lambda G: G.intersection(box(-900, -900, 0, 900))
    def iki(G, r1, r2): o.append(yol(T(cift(sol(G))), r2)); o.append(yol(T(sol(G)), r1))
    o.append(yol(b(T(cift(unary_union([sayfa, blok, tahta]))), bos).intersection(unary_union([SQ, DI])), c['v']))
    iki(X, c[rk[0]], c[rk[1]]); iki(b(unary_union([blok, sayfa]), 0), c[bk[0]], c[bk[1]]); iki(sayfa, c['a'], c['k'])
    o.append(yol(unary_union([T(cift(l)) for l in ciz] + [T(box(-3.6, 0, 3.6, 212))]), c['v']))
def kyildiz(o, c, y, r, k=.17, bos=12, dolu=0):
    Y = yildiz8(r, 0, y)
    if dolu: o.append(yol(kes(Y, isik(r * .66, r * .27, 0, y)), c['k'])); return
    o.append(yol(Y.difference(b(Y, -r * k)), c['k'])); o.append(yol(isik(r * .58, r * .25, 0, y), c['a']))
def svg(ic, kutu=(-500, -500, 1000, 1000), ek=''):
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="%g %g %g %g"%s>%s</svg>' % (*kutu, ek, ''.join(ic))
ADA = dict(v='#530506', k='#e5c4a9', a='#f0dccb', s='#cdcebd', s2='#a8a79b', g='#c9a189', g2='#b98f78', l='#6c1614')

def tam(c, ucgen=2, rk=('s', 's2'), bk=('g', 'g2'), e=14, w=26, ol=.93):
    o = []; g = 12; ek = lambda G, r: o.append(yol(G, r)); H = halka(e, w)
    ek(unary_union([SQ, DI]), c['v']); sq = kes(H(SQ), b(DI, g - e))
    kw = dict(kl=268, ay_x=226, ay_y=338); yy = (A - e) - 338 * ol                      # ayak alti = karenin serit alti
    X = translate(scale(cift(kitap(**kw)[2]), ol, ol, origin=(0, 0)), 0, yy)
    sq = kes(sq, b(X, g)); sq = MultiPolygon([q for q in sq.geoms if q.area > 1500])
    ek(sq, c['s']); ek(H(DI), c['k'])
    for i in range(4)[:ucgen] if ucgen < 4 else range(4): ek(rotate(kes(b(SQ, -(e + w + 14)).intersection(box(-A, -A, 0, 0)), b(DI, g + 2)), 90 * i, origin=(0, 0)), c['k'])
    orta(o, c, yy, ol, rk=rk, bk=bk, bos=g, uc=e + w + g, **kw); kyildiz(o, c, -204, 88); return o
def kucuk(c, rk=('s', 's2'), bk=('g', 'g2'), e=15, w=34, ol=.95):
    o = []; g = 17; ek = lambda G, r: o.append(yol(G, r)); H = halka(e, w)
    ek(unary_union([SQ, DI]), c['v']); sq = kes(H(SQ), b(DI, g - e))
    kw = dict(kl=252, ay_x=216, ay_y=338, kal=52); yy = (A - e) - 338 * ol
    X = translate(scale(cift(kitap(**kw)[2]), ol, ol, origin=(0, 0)), 0, yy)
    sq = kes(sq, b(X, g)); sq = MultiPolygon([q for q in sq.geoms if q.area > 1500])
    ek(sq, c['s']); ek(H(DI), c['k'])
    orta(o, c, yy, ol, 2, 48, 9, g, rk=rk, bk=bk, uc=e + w + g, **kw); kyildiz(o, c, -210, 92, dolu=1); return o
def renk(p, un, hls, rgb, mix):  # p = (ad, koyu vurgu, zemin, bej, acik): logonun tonlari temanin kendi renginden
    h, l, s = hls(rgb(p[2]))
    return dict(v=p[1], k=p[3], a=p[4], s=un(h, .775, min(.26, s + .08) if s > .03 else s), s2=un(h, .635, s), g=mix(p[3], p[1], .19), g2=mix(p[3], p[1], .31), l=p[1])
KUTU = (-440, -440, 880, 880)
def simge(c, zemin, oran, yuv, tur=kucuk):  # uygulama simgesi: duz zemin + logo
    k = 424.3 / oran
    return svg(['<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s"/>' % (-k, -k, 2*k, 2*k, yuv * 2 * k, zemin)] + tur(c), (-k, -k, 2*k, 2*k))
if __name__ == '__main__':
    BU = os.path.dirname(os.path.abspath(__file__)); kok = BU + '/../yeni_temalar.py'; kd = open(kok, encoding='utf-8').read()
    ns = {}; exec(kd[:kd.index("oku = lambda")], ns)                      # yalniz renk cevirici, dosya yazmaz
    CK = sys.argv[1] if len(sys.argv) > 1 else BU + '/logo'; os.makedirs(CK, exist_ok=True)
    yz = lambda f, x: open(CK + '/' + f, 'w').write(x)
    T = {'adacayi': (ADA, '#969588')}
    for k, q in ns['PAL'].items(): T[k] = (renk(q, ns['un'], ns['hls'], ns['rgb'], ns['mix']), q[2])
    for k, (c, z) in T.items():
        for ad, fn in (('tam', tam), ('kucuk', kucuk)): yz('%s-%s.svg' % (ad, k), svg(fn(c), KUTU))
        yz('simge-%s.svg' % k, simge(c, z, .86, 0))
