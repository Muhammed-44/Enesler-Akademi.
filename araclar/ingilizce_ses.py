# Ingilizce metinleri acik kaynak Kokoro yapay zeka sesiyle okutur -> ingilizce/oku/<id>.mp3 + araclar/ingilizce/zaman/<id>.json (cumle baslangiclari, 1/100 sn)
# Kullanim: python ingilizce_ses.py <model klasoru> <parca> <toplam parca>   (model: kokoro-v1.0.onnx + voices-v1.0.bin, repoda durmaz; pip: kokoro-onnx). Metni degismeyen dosya atlanir.
import sys, os, json, hashlib, subprocess, unicodedata
MD, I, N = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ingilizce_kur as K
import numpy as np, onnxruntime as rt
from kokoro_onnx import Kokoro
o = rt.SessionOptions(); o.intra_op_num_threads = 1; o.inter_op_num_threads = 1
k = Kokoro.from_session(rt.InferenceSession(MD + '/kokoro-v1.0.onnx', o, providers=['CPUExecutionProvider']), MD + '/voices-v1.0.bin')
HIZ = {'A0': .78, 'A1': .84, 'A2': .9, 'B1': .95, 'B2': 1, 'C1': 1, 'C2': 1}
F, M, AN = ['bf_emma', 'bf_isabella', 'bf_alice', 'bf_lily'], ['bm_george', 'bm_lewis', 'bm_fable', 'bm_daniel'], ['bf_emma', 'bm_george', 'bf_isabella', 'bm_fable', 'bf_alice', 'bm_lewis']
def sade(t):
    t = __import__('re').sub(r' ?[—–] ?(?=\D)', ', ', t).replace('…', '...').replace('–', ' to ')
    for a, b in (('ş', 'sh'), ('Ş', 'Sh'), ('ç', 'ch'), ('Ç', 'Ch'), ('ğ', ''), ('ı', 'i'), ('İ', 'I'), ('“', '"'), ('”', '"'), ('’', "'"), ('‘', "'")): t = t.replace(a, b)
    return unicodedata.normalize('NFD', t).encode('ascii', 'ignore').decode()
os.makedirs('araclar/ingilizce/zaman', exist_ok=True); os.makedirs('ingilizce/oku', exist_ok=True)
L = K.metinler() + K.parcalar(K.dersler()); L.sort(key=lambda x: (x['tur'] in 'kg', K.LV.index(x['sv']), x['id'][-1:]))
if len(sys.argv) > 4: L = [x for x in L if x['tur'] in sys.argv[4]]
L = [x for x in L if not os.path.exists('araclar/ingilizce/zaman/%s.json' % x['id'])]; L.sort(key=lambda x: (-sum(len(p['e']) for p in x['p']), x['id']))
for n, x in enumerate(L):
    if n % N != I: continue
    kim, S = [], []; kd = {p['k']: p['c'] for p in x['p'] if p.get('k')}
    for p in x['p']:
        a = p.get('k')
        if a and a not in kim: kim.append(a)
        for c in K.cumle(p['e']): S.append((c, a, c is None))
        S[-1] = (S[-1][0], a, True)
    zf = 'araclar/ingilizce/zaman/%s.json' % x['id']; mp = 'ingilizce/oku/%s.mp3' % x['id']
    def sec(q):
        ses, nf, nm = {}, q % 4, q % 4
        for a in kim:
            if kd[a]: ses[a] = F[nf % 4]; nf += 1
            else: ses[a] = M[nm % 4]; nm += 1
        return ses, hashlib.md5(json.dumps([S, ses, HIZ[x['sv']]], ensure_ascii=False).encode()).hexdigest()[:10]
    if os.path.exists(zf) and os.path.exists(mp) and json.load(open(zf))['h'] in [sec(q)[1] for q in range(4)]: continue
    n = sum(map(ord, x['id'])); ses, h = sec(n)
    A, z, t = [], [], 0
    for c, a, son in S:
        z.append(round(t / 240)); y, sr = k.create(sade(c), voice=ses[a] if a else AN[n % 6], speed=HIZ[x['sv']], lang='en-gb'); assert sr == 24000
        y = np.concatenate([y, np.zeros(int(sr * (.55 if son else .28)), dtype=y.dtype)]); A.append(y); t += len(y)
    q = subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', '24000', '-ac', '1', '-i', '-', '-af', 'loudnorm=I=-17:TP=-2', '-ar', '24000', '-b:a', '32k', mp], input=np.concatenate(A).astype('<f4').tobytes()); assert q.returncode == 0
    json.dump({'h': h, 'z': z, 's': round(t / 240)}, open(zf, 'w')); print(x['id'], round(t / 24000), flush=True)
print('BITTI', I, flush=True)
