# Ingilizce Dil Akademisi: araclar/ingilizce/*.txt + VERSE kelime ve soru bankasi -> ingilizce/<seviye>.json, index.json; index.html surum damgasi
# Kutuphane: araclar/ingilizce/oku.json (oykuler, masallar, diyaloglar) + txt'lerdeki @r ve @l -> ingilizce/oku.json, ingilizce/oku/<id>.json. Ses ve sureler: araclar/ingilizce_ses.py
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
    t = re.sub(r'\b(Mr|Mrs|Ms|Dr|St)\. ', r'\1.§', t)
    return [x.replace('§', ' ').strip() for x in re.findall(r'.+?(?:[.!?…]+["”’\')]*(?=\s+["“‘\'(]?[A-ZÇĞİÖŞÜ0-9])|$)', t) if x.strip()]
def metinler():
    o = json.load(open('araclar/ingilizce/oku.json', encoding='utf-8'))
    for i, z in enumerate(open('araclar/ingilizce/diyalog.txt', encoding='utf-8').read().split('\n@')):
        L = z.lstrip('@').strip().split('\n'); l, ad, tr = L[0].split('|')
        o.append({'id': 'd%d' % (232 + i), 'sv': l, 'tur': 'd', 'ad': ad, 'tr': tr, 'kr': {'y': 'Enesler Dil Akademisi', 'c': '', 't': ''}, 'p': [(lambda k, e, t: {'e': e.strip(), 't': t.strip(), 'r': 0, 'k': k})(*re.match(r'(.+?): (.+?) \| (.+)$', y).groups()) for y in L[1:]]})
    for l in LV:
        n, c = {'r': 0, 'l': 0}, None
        for x in open('araclar/ingilizce/%s.txt' % l.lower(), encoding='utf-8'):
            x = x.strip(); m = re.match(r'@(\w) (.+?) \| (.+)$', x)
            if m:
                c = None
                if m[1] in 'rl': n[m[1]] += 1; c = {'id': m[1] + l.lower() + str(n[m[1]]), 'sv': l, 'tur': m[1], 'ad': m[2], 'tr': m[3], 'kr': {'y': 'Enesler Dil Akademisi', 'c': '', 't': ''}, 'p': [], 'q': []}; o.append(c)
            elif c and x:
                k, v = x.split(': ', 1)
                if k == 'q': c['q'].append(soru(v, x))
                elif c['tur'] == 'r' and k == 'p': c['p'].append({'e': v, 't': '', 'r': 0})
                elif c['tur'] == 'r': c['w'] = [y.strip().split('=') for y in v.split(';')]
                else: c['p'].append({'e': v, 't': '', 'r': 0, 'k': k})
    return o
def dersler():
    R = {}
    for l in LV:
        f = 'araclar/ingilizce/%s.txt' % l.lower(); J = {k: [] for k in 'grlsw'}; c = None
        for x in open(f, encoding='utf-8'):
            x = x.rstrip('\n').strip()
            if not x: continue
            m = re.match(r'@([grlsw]) (.+?) \| (.+)$', x)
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
            elif k == 'q' and tur in 'grl': c.setdefault('q', []).append(soru(v, l + c['ad']))
            elif tur == 'r' and k == 'p': c.setdefault('p', []).append(v)
            elif tur == 'r' and k == 'w': c['w'] = [y.strip().split('=') for y in v.split(';')]; assert all(len(z) == 2 for z in c['w'])
            elif tur == 's' and k == 'f': c.setdefault('f', []).append([y.strip() for y in v.split('|')]); assert len(c['f'][-1]) == 2
            elif tur == 'w' and k in 'gm': c[k] = v
            elif tur == 'w' and k == 'c': c.setdefault('c', []).append(v)
            elif tur == 'l': c.setdefault('p', []).append([k, v])
            else: raise SystemExit('SATIR? %s %s' % (l, x))
        for z in J['r']:
            for w, _ in z['w']:
                t = ' '.join(z['p']).lower(); kok = re.sub(r' ?\(.*', '', w).lower().split(' ')[0]
                if kok[:4] not in t and not re.search(r'\((\w+)\)', w) and kok not in ('be', 'get', 'miss'): print('metinde yok?', l, w)
        W, g = [], set()
        if l == 'C2': H = [y.split('|') for y in open('araclar/ingilizce/kelime_c2.txt', encoding='utf-8').read().split('\n') if y]
        else: H = [r[1:5] for r in json.load(open('oyun/ingilizce.json')) if r[0] == l] + [y.split('|') for y in bolum('araclar/verse_kelime_ingilizce.txt', l)]
        for w in H:
            assert len(w) == 4, w
            if w[0].lower() not in g: g.add(w[0].lower()); W.append([y.strip() for y in w])
        J['v'] = [{'ad': 'Kelime seti %d' % (i // 10 + 1), 'alt': ', '.join(w[0] for w in W[i:i + 3]) + '…', 'k': W[i:i + 10]} for i in range(0, len(W) // 10 * 10, 10)]
        if len(W) % 10: J['v'][-1]['k'] += W[len(W) // 10 * 10:]
        T = []
        if l != 'C2':
            for y in bolum('araclar/verse_ders/ingilizce.txt', l):
                p = y.split('|')
                if p[0] in '123' and len(p) == 6 and len(set(p[2:])) == 4: T.append([p[1], p[2:6]])
        J['t'] = T + [q for z in J['g'] for q in z['q']]
        R[l] = J
    return R

def parcalar(R):
    # derslerdeki ornek cumleler, kelimeler, konusma cumleleri: her seviye icin tek ses dosyasi (k<seviye>)
    o = []
    for l in LV:
        J, T = R[l], []
        for z in J['g']:
            for b in z['b']:
                if b[0] == 'e': T += [r[0] for r in b[1:]]
        for z in J['s']: T += [f[0] for f in z['f']]
        for z in J['v']:
            for w in z['k']: T += [w[0], w[2]]
        for z in J['w']: T.append(z['m'])
        T += [x.split('|')[0] for x in bolum('araclar/ingilizce/havuz.txt', l)]
        o.append({'id': 'k' + l.lower(), 'sv': l, 'tur': 'k', 'ad': '', 'tr': '', 'kr': {}, 'p': [{'e': t, 't': '', 'r': 0} for t in dict.fromkeys(T)]})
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
        J = {k: v for k, v in R[l].items() if k not in 'rl'}
        json.dump(J, open('ingilizce/%s.json' % l.lower(), 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
        IX.append({'k': l, 'n': [[k, [[z['ad'], z['alt']] for z in J[k]]] for k in 'gswv'], 't': len(J['t'])}); print(l, {k: len(v) for k, v in J.items()})
    Y = [[l, [soru(x, 'yer') for x in bolum('araclar/ingilizce/yerles.txt', l)]] for l in LV]; assert all(len(y[1]) == 3 for y in Y)
    os.makedirs('ingilizce/oku', exist_ok=True); L = []
    H = {l: [] for l in LV}; FR = {}
    for x in metinler() + parcalar(R):
        z = {}
        if os.path.exists('araclar/ingilizce/zaman/%s.json' % x['id']): z = json.load(open('araclar/ingilizce/zaman/%s.json' % x['id']))
        P = [dict([('e', cumle(p['e']))] + [(k, p[k]) for k in ('t', 'r', 'r2', 'k') if p.get(k)]) for p in x['p']]; n = sum(len(p['e'].split()) for p in x['p'])
        if z and len(z['z']) != sum(len(p['e']) for p in P): print('SES ESKI', x['id']); z = {}
        kp = 1 if x['tur'] == 'h' else 0
        L.append([x['id'], x['sv'], x['tur'], x['ad'], x['tr'], n, round(z.get('s', 0) / 100), kp])
        d = {'p': P}
        if x['tur'] == 'k': L.pop()
        else: d['kr'] = x['kr']
        c, kw = 0, {}
        for p, q in zip(P, x['p']):
            if len(p['e']) == 1 and q.get('t') and 1 < len(q['e'].split()) < 17: H[x['sv']].append([q['e'], q['t'], x['id'], c])
            for w in re.findall(r"[a-z]+(?:'[a-z]+)?", q['e'].replace('’', "'").lower()):
                k = next((y for y in kokler(w) if y in DZ), None)
                if k: FR[w] = [DZ[k][0]] + ([k] if k != w else []); kw.setdefault(k, len(kw))
            c += len(p['e'])
        x['ses'] = {q['e']: i for i, q in enumerate(x['p'])} if x['tur'] == 'k' else 0
        if x['tur'] == 'k':
            sr, n0 = {}, 0
            for p, q in zip(P, x['p']): sr[q['e']] = n0 if len(p['e']) == 1 else None; n0 += len(p['e'])
            J = R[x['sv']]; C = [r for g in J['g'] for b in g['b'] if b[0] == 'e' for r in b[1:]] + [f for g in J['s'] for f in g['f']] + [w[2:4] for g in J['v'] for w in g['k']] + [y.split('|') for y in bolum('araclar/ingilizce/havuz.txt', x['sv'])]
            H[x['sv']] += [[a, b, x['id'], sr[a]] for a, b in C if sr.get(a) is not None and 1 < len(a.split()) < 17]
        else:
            i0 = LV.index(x['sv']); gl = {y[0].lower() for y in x.get('w', [])}
            K = sorted((k for k in kw if k not in gl and LV.index(DZ[k][1]) >= max(0, i0 - 1) and len(k) > 2 and k not in TEMEL and "'" not in k), key=lambda k: -LV.index(DZ[k][1]))[:max(0, 16 - len(gl))]
            if K: d['kw'] = [[k, DZ[k][0]] for k in sorted(K, key=lambda k: kw[k])]
        for k in 'qw':
            if x.get(k): d[k] = x[k]
        if z: d['z'] = z['z']; d['s'] = z['s']; d['h'] = z['h']
        json.dump(d, open('ingilizce/oku/%s.json' % x['id'], 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    L.sort(key=lambda x: (LV.index(x[1]), 'dhrlm'.index(x[2]), x[5]))
    PD = json.load(open('araclar/ingilizce/pdf.json', encoding='utf-8')) if os.path.exists('araclar/ingilizce/pdf.json') else {}
    yz = lambda f, o: json.dump(o, open('ingilizce/%s.json' % f, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    yz('index', {'s': IX, 'y': Y, 'k': L, 'pdf': PD}); yz('sozluk', FR)
    for l in LV: g = set(); yz('havuz-' + l.lower(), [h for h in H[l] if not (h[0] in g or g.add(h[0]))]); print(l, 'havuz', len(g), end=' ')
    print(len(FR), 'sozcuk;', len(L), 'metin,', sum(1 for x in L if not x[6]), 'sessiz')
    h = hashlib.md5()
    for f in sorted(glob.glob('ingilizce/*.json') + glob.glob('ingilizce/oku/*.json')) + ['js/ingilizce.js', 'js/ingilizce.css']: h.update(open(f, 'rb').read())
    v = h.hexdigest()[:8]; s = open('index.html', encoding='utf-8').read()
    s, n = re.subn(r"(\bINV=')[^']*'", r"\g<1>" + v + "'", s); assert n == 1
    open('index.html', 'w', encoding='utf-8').write(s)
    print('surum', v)
