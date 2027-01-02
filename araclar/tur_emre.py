# Bilge'nin site tanitimini varsayilan dogal sesle (Emre, Deepgram flux-emre-tr) kaydeder. Boylece her yeni uyede gunluk ses hakki harcanmaz.
# Kullanim: python3 -I araclar/tur_emre.py   (ffmpeg gerekir; anahtar DEEPGRAM_API_KEY ortam degiskeninden ya da ortamin ag gizli degerinden gelir, dosyaya yazilmaz)
# Metinler araclar/tur_ses.py icindeki METIN'dir; adimlarin yazisi degisirse orasi duzeltilir, iki betik de yeniden calistirilir.
# Bittiginde yazdigi surumu eaTour'daki TE degiskenine yaz.
import os, re, json, hashlib, subprocess, concurrent.futures as cf
KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SES = 'emre'
t = open(os.path.join(KOK, 'araclar', 'tur_ses.py'), encoding='utf-8').read(); M = {}
exec(t[t.index('METIN = {'):t.index('\n}', t.index('METIN = {')) + 2], M); METIN = M['METIN']
HEDEF = os.path.join(KOK, 'tour', SES); os.makedirs(HEDEF, exist_ok=True)
def uret(k):
    bas = ['-H', 'Content-Type: application/json']
    if os.environ.get('DEEPGRAM_API_KEY'): bas += ['-H', 'Authorization: Token ' + os.environ['DEEPGRAM_API_KEY']]
    r = subprocess.run(['curl', '-sS', '-f', '-m', '60', '-X', 'POST', 'https://api.deepgram.com/v2/speak?model=flux-%s-tr&encoding=mp3&bit_rate=48000&mip_opt_out=true' % SES, *bas, '-d', json.dumps({'text': METIN[k]})], capture_output=True)
    if r.returncode or len(r.stdout) < 4000: raise SystemExit('%s: %s' % (k, r.stderr.decode()[:200]))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'mp3', '-i', '-', '-af', 'loudnorm=I=-17:TP=-2:LRA=9,adelay=90:all=1,apad=pad_dur=0.15', '-ar', '24000', '-ac', '1', '-c:a', 'libmp3lame', '-b:a', '48k', '-map_metadata', '-1', os.path.join(HEDEF, k + '.mp3')], input=r.stdout, check=True)
    return k
if __name__ == '__main__':
    with cf.ThreadPoolExecutor(3) as p: print(list(p.map(uret, METIN)))
    h = hashlib.md5()
    for k in METIN: h.update(open(os.path.join(HEDEF, k + '.mp3'), 'rb').read())
    print('surum', h.hexdigest()[:8])
