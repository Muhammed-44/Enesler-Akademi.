# logo.jpg -> logo_cam.webp: dis siyah silinir, renkler ORIJINAL kalir (kullanici istegi), ic lacivert zemin hafif saydam
import numpy as np
from PIL import Image, ImageDraw
im = Image.open('logo.jpg').convert('RGB'); a = np.asarray(im).astype(float) / 255
mx, mn = a.max(2), a.min(2)
# dis sinir: kare + baklava (sekiz koseli yildiz), 4 kat buyuk cizilip kucultulur
f = 640 / 600 * 4
m = Image.new('L', (2560, 2560), 0); d = ImageDraw.Draw(m)
d.rectangle([130 * f, 123 * f, 469 * f, 476 * f], fill=255)
d.polygon([(299 * f, 51 * f), (540 * f, 299 * f), (299 * f, 548 * f), (59 * f, 299 * f)], fill=255)
dis = 1 - np.asarray(m.resize((640, 640), Image.LANCZOS)) / 255.
mavi_ton = a.max(2)
c = np.clip(a * 1.14, 0, 1)                                 # orijinal renkler, yalniz biraz daha parlak
g = c.mean(2, keepdims=True); c = np.clip(g + (c - g) * 1.12, 0, 1)
al = .80 + .20 * np.clip((mavi_ton - .10) / .22, 0, 1)      # koyu lacivert zemin hafif saydam
al = al * (1 - dis)
o = np.dstack([c, al])
q = Image.fromarray((np.clip(o, 0, 1) * 255).astype('uint8'), 'RGBA').crop((56, 48, 584, 592))
z = Image.new('RGBA', (544, 544)); z.paste(q, (8, 0)); z.resize((192, 192), Image.LANCZOS).save('logo_cam.webp', quality=90, method=6)      # menu
