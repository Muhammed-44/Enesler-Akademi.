# Kullanicinin attigi tac resmini zemininden ayirir: python3 araclar/tema_bekleyen/tac_kes.py araclar/tema_bekleyen/tac_kaynak.jpg cerceve/kare/tac.webp ; sonra python3 araclar/cerceve.py
import sys, numpy as np
from PIL import Image
from scipy import ndimage as N
v = np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(float); h, w = v.shape[:2]; yy, xx = np.mgrid[0:h, 0:w] / 512. - 1
G = np.dstack([np.ones_like(xx), xx, yy, xx * yy, xx ** 2, yy ** 2, xx ** 2 * yy, xx * yy ** 2, xx ** 4, yy ** 4]).reshape(-1, 10)
bas = np.median(np.concatenate([v[:40].reshape(-1, 3), v[-40:].reshape(-1, 3)]), 0); sec = np.abs(v - bas).max(2) < 26; sec[:, :60] &= True
for _ in range(4):                                    # zemin duz degil (kenarlar koyu): egri yuzey uydurulur
    i = np.flatnonzero(sec.ravel())[::7]; K = np.linalg.lstsq(G[i], v.reshape(-1, 3)[i], rcond=None)[0]; bg = (G @ K).reshape(h, w, 3); fark = np.abs(N.gaussian_filter(v, (.7, .7, 0)) - bg).max(2); sec = N.binary_erosion(fark < 8, iterations=2)
yak = fark < 11; et, n = N.label(yak); al = N.sum(yak, et, range(1, n + 1)); fo = N.mean(fark, et, range(1, n + 1)); dis, ort = et[2, 2], et[h // 2, w // 2]
z = np.isin(et, [dis, ort] + [i + 1 for i in range(n) if al[i] > 26 and fo[i] < 7.2])
ham = np.abs(v - bg).max(2); gri = (ham < 25) & (v[..., 0] - v[..., 2] < 36)                       # dar koselerde ve iki kucuk uçgende kalan zemin
z |= N.binary_propagation(z, mask=z | (gri & (N.distance_transform_edt(~z) < 18))); e3, n3 = N.label(gri & ~z); a3 = N.sum(gri, e3, range(1, n3 + 1)); m3 = N.center_of_mass(gri, e3, range(1, n3 + 1))
z |= np.isin(e3, [i + 1 for i in range(n3) if a3[i] > 7 and 250 < m3[i][0] < 275 and 390 < m3[i][1] < 640])
kat = ~z; e2, n2 = N.label(kat); a2 = N.sum(kat, e2, range(1, n2 + 1)); kat = np.isin(e2, [i + 1 for i in range(n2) if a2[i] > 400]); uz = N.distance_transform_edt(kat)
tepe = np.clip(N.maximum_filter(np.where(kat, ham, 0), 5), 30, 78); alfa = np.where(uz > 2.6, 1, np.clip(ham / tepe, 0, 1)); alfa[~kat & (N.distance_transform_edt(~kat) > 1.5)] = 0
alfa = np.clip((alfa - .06) / .9, 0, 1); A = np.maximum(alfa, .2)[..., None]; c = np.where(alfa[..., None] > .98, v, (v - bg * (1 - A)) / A).clip(0, 255)
o = np.dstack([c * alfa[..., None], alfa * 255])
# cerceve karesi x 143-881, y 155-901: genisligi oteki kare cercevelerle ayni dursun; tacin ucu icin ustten fazla
kes = (67.5, 54.3, 956.5, 972.5); k = [np.asarray(Image.fromarray(o[..., i].astype('float32')).resize((640, 661), Image.LANCZOS, box=kes)) for i in range(4)]; a = np.clip(k[3], 0, 255); d = np.maximum(a / 255, .004)
im = Image.fromarray(np.dstack([np.clip(q / d, 0, 255) for q in k[:3]] + [a]).round().astype('uint8')); im.save(sys.argv[2], quality=88, method=6) if sys.argv[2].endswith('webp') else im.save(sys.argv[2]); print(im.size, im.getchannel('A').getbbox())
