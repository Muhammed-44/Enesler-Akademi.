# Ingilizce Dil Akademisi: araclar/ingilizce/*.txt + VERSE kelime ve soru bankasi -> ingilizce/<seviye>.json, index.json; index.html surum damgasi
# Kutuphane: araclar/ingilizce/kitap.json (350 unite) -> ingilizce/oku/<id>.json, kapak <id>-1.webp. Ses ve sureler: araclar/ingilizce_ses.py. havuz-<seviye>.json: h cumle ciftleri, w kelimeler, b bosluk
# Grammar bolumu: araclar/ingilizce/grammar.txt (basliklar + konular, seviye dosyalarindaki @g konularina eklenir) ve basvuru.txt (duzensiz fiiller, phrasal verbs, listeler) -> basvuru.json
# Metin bicimi: @g dil bilgisi, @r okuma, @l dinleme, @s konusma, @w yazma. q: soru|DOGRU|yanlis|yanlis|aciklama (dogru hep ilk yazilir)
import json, re, os, glob, hashlib
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LV = ['A0', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2']
def bolum(f, l):
    o, on = [], 0
    for x in open(f, encoding='utf-8'):
        x = x.strip()
        if x.startswith('#'): on = x == '#' + l; continue
        if on and x: o.append(x)
    return o
def soru(x, yer):
    p = [y.strip() for y in x.split('|')]
    assert len(p) in (4, 5) and len(set(p[1:4])) == 3 and all(p[1:4]), (yer, x)
    return [p[0], p[1:4]] + ([p[4]] if len(p) == 5 else [])
def cumle(t):
    t = re.sub(r'\b(Mr|Mrs|Ms|Dr|St|Prof|No|vs)\. ', r'\1.§', t)
    return [x.replace('§', ' ').strip() for x in re.findall(r'.+?(?:[.!?…]+["”’\')]*(?=\s+["“‘\'(]?[A-ZÇĞİÖŞÜ0-9])|$)', t) if x.strip()]
def metinler():
    # kitap.json: 350 unite (d diyalog, h hikaye, m masal, b bilgi metni, l dinleme); p: e ingilizce, t turkce, k konusan, c kadin mi; q: dy dogru/yanlis, sec, bos, es, sira, yaz (dogru hep ilk)
    return [dict(z, kr={'y': 'Enesler Dil Akademisi', 'c': '', 't': ''}) for z in json.load(open('araclar/ingilizce/kitap.json', encoding='utf-8'))]
SIRA = 'cptkzneh'
def gramer(R):
    # grammar.txt: konuyu bul ya da ac, satirlari ekle; donen: basliklar [[anahtar, en, tr, simge, [[seviye, sira]...]]...]
    K, c, b = {}, None, None
    for x in open('araclar/ingilizce/grammar.txt', encoding='utf-8'):
        x = x.strip()
        if not x or x[0] == '#': continue
        if x[0] == '%': a = x[1:].split('|'); c = K.setdefault(a[0], a + [[]]); assert c[:4] == a, x; continue
        m = re.match(r'@(\w\d) (.+?)(?: \| (.+))?$', x)
        if m:
            G = R[m[1]]['g']; z = next((g for g in G if g['ad'] == m[2]), None); assert bool(z) != bool(m[3]), x
            if not z: z = {'ad': m[2], 'alt': m[3], 'b': [], 'q': []}; G.append(z)
            assert 'k' not in z, x
            z['k'] = c[0]; c[4].append([m[1], G.index(z)]); y = z['_'] = []; b = z; continue
        k, v = x.split(': ', 1); r = [y.strip() for y in v.split(';' if k == 'z' else '|')]
        if k == 'q': b['q'].append(soru(v, b['ad'])); continue
        assert len(r) == {'e': 2, 'h': 3, 'k': 3}.get(k, len(r)) and k in 'cdtkzneh', (b['ad'], x)
        if k in 'dnc': y.append([{'d': 'p'}.get(k, k), v])
        elif k == 'z': y.append([k] + r)
        else:
            if not y or y[-1][0] != k: y.append([k])
            if k == 't' and len(y[-1]) > 1: assert len(r) == len(y[-1][1]), (b['ad'], x)
            y[-1].append(r)
    z = None
    for x in open('araclar/ingilizce/sorular.txt', encoding='utf-8'):
        x = x.strip()
        if not x or x[0] == '#': continue
        if x[0] == '@': z = [g for g in R[x[1:3]]['g'] if g['ad'] == x[4:]]; assert len(z) == 1, x; continue
        z[0]['q'].append(soru(x[3:], x))
    for l in LV:
        for g in R[l]['g']:
            y = g.pop('_', None); assert y is not None, ('basligi yok', l, g['ad'])
            if any(z[0] in 'pt' for z in y): g['b'] = [z for z in g['b'] if z[0] == 'e' and not any(w[0] == 'e' for w in y)]
            pt = [z for z in g['b'] if z[0] in 'pte'] + [z for z in y if z[0] in 'pt'] if not any(z[0] in 'pt' for z in y) else [z for z in y if z[0] in 'pt'] + g['b']
            g['b'] = [z for z in y if z[0] == 'c'] + pt + sorted((z for z in y if z[0] not in 'cpt'), key=lambda z: SIRA.index(z[0]))
            s = [q[0] + '|' + q[1][0] for q in g['q']]; assert len(s) == len(set(s)), ('ayni soru', g['ad'], s)
            assert len(g['q']) >= 5 and any(z[0] == 'e' for z in g['b']) and any(z[0] == 'h' for z in g['b']), ('eksik', l, g['ad'], len(g['q']))
    for c in K.values(): c[4].sort(key=lambda z: LV.index(z[0]))
    return list(K.values())
def basvuru():
    B, b = {}, None
    for x in open('araclar/ingilizce/basvuru.txt', encoding='utf-8'):
        x = x.rstrip('\n')
        if x[:2] == '# ' or not x: continue
        if x[0] == '#': b = B[x[1:]] = []; continue
        if x[0] == '*': b.append([x[1:].split('|'), []]); continue
        r = x.split('|'); (b[-1][1] if b and isinstance(b[-1][0], list) else b).append(r)
    N = {'fiil': 5, 'phrasal': 5, 'kalip': 5, 'kalip2': 5, 'sifat': 5, 'cogul': 3, 'duzenli': 4, 'deyim': 4, 'hata': 2}
    for k, n in N.items(): assert all(len(r) == n for r in B[k]) and len({r[1] if k in ('fiil', 'phrasal', 'kalip') else r[0] for r in B[k]}) == len(B[k]), k
    for r in B['edat'] + B['kalip']: assert '___' in r[4 if r in B['edat'] else 3], r
    for ad, L in B['tablo']: assert len({len(r) for r in L}) == 1, ad
    return B
def uclu(f): return ', '.join([f[1], 'was, were' if f[1] == 'be' else f[2].split(' / ')[0], f[3].split(' / ')[0]])
def dersler():
    R = {}; KTP = metinler()
    for l in LV:
        f = 'araclar/ingilizce/%s.txt' % l.lower(); J = {k: [] for k in 'gsw'}; c = None
        for x in open(f, encoding='utf-8'):
            x = x.rstrip('\n').strip()
            if not x: continue
            m = re.match(r'@([gsw]) (.+?) \| (.+)$', x)
            if m:
                c = {'ad': m[2], 'alt': m[3]}; J[m[1]].append(c); tur = m[1]; continue
            k, v = x.split(': ', 1)
            if tur == 'g' and k in 'dte':
                b = c.setdefault('b', [])
                if k == 'd': b.append(['p', v])
                else:
                    r = [y.strip() for y in v.split('|')]
                    if not b or b[-1][0] != k: b.append([k])
                    if len(b[-1]) > 1: assert len(r) == len(b[-1][1]), (l, x)
                    b[-1].append(r)
            elif k == 'q' and tur == 'g': c.setdefault('q', []).append(soru(v, l + c['ad']))
            elif tur == 's' and k == 'f': c.setdefault('f', []).append([y.strip() for y in v.split('|')]); assert len(c['f'][-1]) == 2
            elif tur == 'w' and k in 'gm': c[k] = v
            elif tur == 'w' and k == 'c': c.setdefault('c', []).append(v)
            else: raise SystemExit('SATIR? %s %s' % (l, x))
        W, g = [], set()
        if l == 'C2': H = [y.split('|') for y in open('araclar/ingilizce/kelime_c2.txt', encoding='utf-8').read().split('\n') if y]
        else: H = [r[1:5] for r in json.load(open('oyun/ingilizce.json')) if r[0] == l] + [y.split('|') for y in bolum('araclar/verse_kelime_ingilizce.txt', l)]
        for w in H:
            assert len(w) == 4, w
            if w[0].lower() not in g: g.add(w[0].lower()); W.append([y.strip() for y in w])
        KS = []  # konulu setler (kelime.txt) once gelir; ayni kelime sonraki listelerden duser
        for y in open('araclar/ingilizce/kelime.txt', encoding='utf-8').read().split('\n'):
            if y[:1] == '@': KS.append((y[1:3], {'ad': y[4:], 'k': []}))
            elif y and y[0] != '#': r = [q.strip() for q in y.split('|')]; assert len(r) == 4, y; KS[-1][1]['k'].append(r)
        KS = [z for a, z in KS if a == l]; g |= {w[0].lower() for z in KS for w in z['k']}
        W = [w for w in W if w[0].lower() not in {q[0].lower() for z in KS for q in z['k']}]
        for z in KS: z['alt'] = ', '.join(w[0] for w in z['k'][:3]) + '…'
        J['v'] = [{'ad': 'Kelime seti %d' % (i // 10 + 1), 'alt': ', '.join(w[0] for w in W[i:i + 3]) + '…', 'k': W[i:i + 10]} for i in range(0, len(W) // 10 * 10, 10)]
        if len(W) % 10: J['v'][-1]['k'] += W[len(W) // 10 * 10:]
        J['v'] = KS + J['v']
        E = []
        for x in KTP:
            if x['sv'] != l: continue
            for w in x.get('w', []):
                if len(w) > 2 and w[2] and w[0].lower() not in g: g.add(w[0].lower()); E.append(w[:3])
        for i in range(0, len(E) // 10 * 10, 10): J['v'].append({'ad': 'Kelime seti %d' % (len(J['v']) - len(KS) + 1), 'alt': ', '.join(w[0] for w in E[i:i + 3]) + '…', 'k': E[i:i + 10] if i + 20 <= len(E) else E[i:]})
        T = []
        if l != 'C2':
            for y in bolum('araclar/verse_ders/ingilizce.txt', l):
                p = y.split('|')
                if p[0] in '123' and len(p) == 6 and len(set(p[2:])) == 4: T.append([p[1], p[2:6]])
        J['t'] = T
        R[l] = J
    R['_'] = gramer(R)
    return R

def parcalar(R):
    # hazir ses dosyalari: k<seviye> kelimeler, konusma, yazma; g<seviye> grammar ornekleri; gx duzensiz fiiller ve phrasal verbs
    o = []; PB = 110  # dosya basina soz
    def ek(i, l, t, T):
        T = list(dict.fromkeys(T))
        for n in range(0, len(T), PB): o.append({'id': '%s-%d' % (i, n // PB + 1), 'sv': l, 'tur': t, 'ad': '', 'tr': '', 'kr': {}, 'p': [{'e': x, 't': '', 'r': 0} for x in T[n:n + PB]]})
    for l in LV:
        J, T = R[l], []
        for z in J['s']: T += [f[0] for f in z['f']]
        for z in J['v']:
            for w in z['k']:
                T += [w[0], w[2]]
        for z in J['w']: T.append(z['m'])
        T += [x.split('|')[0] for x in bolum('araclar/ingilizce/havuz.txt', l)]
        ek('k' + l.lower(), l, 'k', T)
        ek('g' + l.lower(), l, 'g', [r[1 if b[0] == 'k' else 0] for z in J['g'] for b in z['b'] if b[0] in 'ek' for r in b[1:]])
    B = basvuru(); ek('gx', 'A2', 'g', [uclu(f) for f in B['fiil']] + [r[2] for r in B['phrasal']])
    return o
IRR = dict(x.split(':') for x in 'went:go gone:go was:be were:be is:be are:be am:be been:be has:have had:have did:do does:do done:do said:say saw:see seen:see made:make took:take taken:take came:come got:get gave:give given:give found:find thought:think told:tell knew:know known:know left:leave felt:feel put:put brought:bring began:begin begun:begin kept:keep held:hold wrote:write written:write stood:stand heard:hear met:meet ran:run paid:pay sat:sit spoke:speak spoken:speak lay:lie led:lead grew:grow grown:grow lost:lose fell:fall fallen:fall sent:send built:build understood:understand broke:break broken:break spent:spend rose:rise drove:drive driven:drive bought:buy wore:wear worn:wear chose:choose ate:eat eaten:eat drank:drink slept:sleep taught:teach caught:catch flew:fly forgot:forget children:child men:man women:woman feet:foot teeth:tooth better:good best:good worse:bad worst:bad mice:mouse leaves:leaf knives:knife hid:hide hidden:hide swept:sweep swam:swim swum:swim sang:sing sung:sing stuck:stick threw:throw thrown:throw blew:blow bit:bite tore:tear shook:shake rode:ride crept:creep stole:steal swung:swing woke:wake froze:freeze sold:sell won:win fought:fight dug:dig dried:dry cried:cry lit:light laid:lay'.split())
def kokler(w):
    c = [w, IRR.get(w, '')]
    for a, b in (("'s", ''), ('ies', 'y'), ('ied', 'y'), ('es', ''), ('s', ''), ('ed', ''), ('ed', 'e'), ('d', ''), ('ing', ''), ('ing', 'e'), ('er', ''), ('er', 'e'), ('est', ''), ('ier', 'y'), ('iest', 'y'), ('ily', 'y'), ('ly', '')):
        if w.endswith(a) and len(w) - len(a) > 1: c.append(w[:-len(a)] + b)
    m = re.match(r'(.+?)(.)\2(ed|ing|er|est)$', w)
    if m: c.append(m[1] + m[2])
    return [x for x in c if x]
TEMEL = set('the a an and or but so of to in on at by for from with as if than then that this these those there here it its he his him she her they them their we us our you your my me i mine yours be have do can will would could should may might must not no yes very too also just only all any some many much more most few little lot every each other another one two three four five six seven eight nine ten what who when where why how which hello hi goodbye please thank sir now today up down out off over into onto about after before back again away look see go come get take make give say tell ask know think want like need let put good nice big small new old day time man woman boy girl people thing work use'.split())
def sozluk(R):
    D = {}
    if os.path.exists('araclar/ingilizce/sozluk.txt'):
        for x in open('araclar/ingilizce/sozluk.txt', encoding='utf-8'):
            if '|' in x: a, l, m = x.strip().split('|'); D[a] = (m, l)
    for l in LV:
        for z in R[l]['v']:
            for w in z['k']: D.setdefault(w[0].lower(), (w[1], l))
    return D
if __name__ == '__main__':
    R = dersler(); IX = []; DZ = sozluk(R)
    for l in LV:
        J = R[l]
        json.dump(J, open('ingilizce/%s.json' % l.lower(), 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
        IX.append({'k': l, 'n': [[k, [[z['ad'], z['alt']] for z in J[k]]] for k in 'gswv'], 't': len(J['t'])}); print(l, {k: len(v) for k, v in J.items()})
    Y = [[l, [soru(x, 'yer') for x in bolum('araclar/ingilizce/yerles.txt', l)]] for l in LV]; assert all(len(y[1]) == 3 for y in Y)
    os.makedirs('ingilizce/oku', exist_ok=True); L = []
    H = {l: [] for l in LV}; FR = {}; KW = {l: [] for l in LV}; TS = {l: 0 for l in LV}
    trc = lambda t: [y for y in re.split(r'(?<=[.!?…])["”’]? +(?=["“A-ZÇĞİÖŞÜ])', re.sub(r'\b(Dr|Prof|No|St|vb|Bay|Bn)\. ', r'\1.~', t))]
    for x in metinler() + parcalar(R):
        z = {}
        if os.path.exists('araclar/ingilizce/zaman/%s.json' % x['id']): z = json.load(open('araclar/ingilizce/zaman/%s.json' % x['id']))
        P = [dict([('e', cumle(p['e']))] + [(k, p[k]) for k in ('t', 'k', 'c') if p.get(k)]) for p in x['p']]; n = sum(len(p['e'].split()) for p in x['p'])
        if z and len(z['z']) != sum(len(p['e']) for p in P): print('SES ESKI', x['id']); z = {}
        kp = int(os.path.exists('ingilizce/oku/%s-1.webp' % x['id']))
        L.append([x['id'], x['sv'], x['tur'], x['ad'], x['tr'], n, round(z.get('s', 0) / 100), kp])
        d = {'p': P}
        if x['tur'] in 'kg': L.pop()
        else: d['kr'] = x['kr']
        c, kw = 0, {}
        for p, q in zip(P, x['p']):
            # cumle havuzu: Ingilizce ve Turkce cumle sayisi esitse teker teker, uzunluklari uyumsuz ciftler atlanir
            T = [y.replace('~', ' ').strip() for y in trc(q.get('t', ''))]
            if x['tur'] not in 'kg' and len(T) == len(p['e']):
                for i, (a, b) in enumerate(zip(p['e'], T)):
                    if 1 < len(a.split()) < 19 and .45 < len(b) / len(a) < 1.9 and a.count('"') % 2 == b.count('"') % 2 == 0 and a.count('“') == a.count('”') and b.count('“') == b.count('”') and (a[-1] == '?') == (b[-1] == '?'): H[x['sv']].append([a, b, x['id'], c + i])
            for w in re.findall(r"[a-z]+(?:'[a-z]+)?", q['e'].replace('’', "'").lower()):
                k = next((y for y in kokler(w) if y in DZ), None)
                if k: FR[w] = [DZ[k][0]] + ([k] if k != w else []); kw.setdefault(k, len(kw))
            c += len(p['e'])
        if x['tur'] in 'kg':
            sr, n0 = {}, 0
            for p, q in zip(P, x['p']): sr[q['e']] = n0 if len(p['e']) == 1 else None; n0 += len(p['e'])
            J = R[x['sv']]; C = [f for g in J['s'] for f in g['f']] + [w[2:4] for g in J['v'] for w in g['k'] if len(w) > 3] + [y.split('|') for y in bolum('araclar/ingilizce/havuz.txt', x['sv'])] if x['tur'] == 'k' else [] if x['id'][:2] == 'gx' else [r[1:] if b[0] == 'k' else r for g in J['g'] for b in g['b'] if b[0] in 'ek' for r in b[1:]]
            H[x['sv']] += [[a, b, x['id'], sr[a]] for a, b in C if sr.get(a) is not None and 1 < len(a.split()) < 17]
        else:
            i0 = LV.index(x['sv']); gl = {y[0].lower() for y in x.get('w', [])}
            K = sorted((k for k in kw if k not in gl and LV.index(DZ[k][1]) >= max(0, i0 - 1) and len(k) > 2 and k not in TEMEL and "'" not in k), key=lambda k: -LV.index(DZ[k][1]))[:max(0, 16 - len(gl))]
            if K: d['kw'] = [[k, DZ[k][0]] for k in sorted(K, key=lambda k: kw[k])]
        for k in ('q', 'w', 'scn', 'alt'):
            if x.get(k): d[k] = x[k]
        for w in x.get('w', []): KW[x['sv']].append(w[:3])
        TS[x['sv']] += sum(len(v) for k, v in x.get('q', {}).items() if k in ('dy', 'sec', 'bos', 'yaz')) + sum(1 for k in ('es', 'sira') if x.get('q', {}).get(k))
        if z: d['z'] = z['z']; d['s'] = z['s']; d['h'] = z['h']
        json.dump(d, open('ingilizce/oku/%s.json' % x['id'], 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    L.sort(key=lambda x: (LV.index(x[1]), 'dhmbl'.index(x[2]), x[0]))
    PD = json.load(open('araclar/ingilizce/pdf.json', encoding='utf-8')) if os.path.exists('araclar/ingilizce/pdf.json') else {}
    yz = lambda f, o: json.dump(o, open('ingilizce/%s.json' % f, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    yz('index', {'s': IX, 'y': Y, 'k': L, 'pdf': PD, 'g': R['_'], 'kp': dict(__import__('collections').Counter(x['id'].split('-')[0] for x in parcalar(R)))}); yz('basvuru', basvuru()); yz('sozluk', FR)
    for l in LV:
        g = set(); hv = [h for h in H[l] if not (h[0] in g or g.add(h[0]))]; g = {w[0].lower() for z in R[l]['v'] for w in z['k']}
        kv = [w for w in KW[l] if not (w[0].lower() in g or g.add(w[0].lower()))]; yz('havuz-' + l.lower(), {'h': hv, 'w': kv, 'm': TS[l], 'dv': sum(len(z['k']) for z in R[l]['v'])}); print(l, 'cumle', len(hv), 'kelime', len(g), 'metin sorusu', TS[l])
    print(len(FR), 'sozcuk;', len(L), 'metin,', sum(1 for x in L if not x[6]), 'sessiz')
    h = hashlib.md5()
    for f in sorted(glob.glob('ingilizce/*.json') + glob.glob('ingilizce/oku/*.json')) + ['js/ingilizce.js', 'js/ingilizce-gramer.js', 'js/ingilizce.css']: h.update(open(f, 'rb').read())
    v = h.hexdigest()[:8]; s = open('index.html', encoding='utf-8').read()
    s, n = re.subn(r"(\bINV=')[^']*'", r"\g<1>" + v + "'", s); assert n == 1
    open('index.html', 'w', encoding='utf-8').write(s)
    print('surum', v)
