# araclar/cerceve_ana/*.webp -> cerceve/*.webp ; cerceve.py icindeki Y olculerini yazdirir. Sonra: python3 araclar/cerceve.py
import os, sys, numpy as np
from PIL import Image, ImageFilter
CIK = sys.argv[1] if len(sys.argv) > 1 else 'cerceve'; RA, RO, ORAN = 264, 132, .985            # ana ve cikti delik yaricapi, deligin avatara orani
for k in sys.argv[2:] or 'stu tea ilim sakura simya kasif gok kaptan defne alev ejder tac'.split():
    a = Image.open('araclar/cerceve_ana/%s.webp' % k).convert('RGBA'); n = np.array(a).astype(np.float32); al = n[..., 3:] / 255
    b = a.getchannel('A').point(lambda v: 255 if v > 10 else 0).getbbox(); x0, y0, x1, y1 = b[0] - 3, b[1] - 3, b[2] + 3, b[3] + 3; z = RO / RA
    n[..., :3] *= al; q = np.dstack([np.array(Image.fromarray(n[..., i]).crop((x0, y0, x1, y1)).resize((round((x1 - x0) * z), round((y1 - y0) * z)), Image.LANCZOS)) for i in range(4)])
    A = q[..., 3:].clip(0, 255); im = Image.fromarray(np.dstack([np.where(A > 1, q[..., :3] * 255 / np.maximum(A, 1), 0).clip(0, 255), A]).round().astype(np.uint8), 'RGBA')
    c = im.convert('RGB').filter(ImageFilter.UnsharpMask(1.1, 55, 2)); c.putalpha(im.getchannel('A')); y = '%s/%s.webp' % (CIK, k)
    for kal in (86, 82, 78, 74, 70, 64, 58):
        c.save(y, quality=kal, alpha_quality=85, method=6)
        if os.path.getsize(y) < 72 * 1024: break
    f = ORAN / 2 * 100 / RA; w, h, l, t = (x1 - x0) * f, (y1 - y0) * f, 50 - (a.width / 2 - x0) * f, 50 - (a.height / 2 - y0) * f; x = max(-l, w + l - 100) / 100
    print("'%s': (renk, (%.4f, %.4f, %.4f, %.4f), (%.2f, %.2f, %.2f, %.2f))" % (k, -t / 100, x, (h + t - 100) / 100, x, w, h, l, t))
