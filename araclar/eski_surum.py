# js/eski.js degisince: uc sayfadaki damgayi ve index.html'deki ak.html damgasini yazar. python3 araclar/eski_surum.py
import re, hashlib
h = lambda f: hashlib.md5(open(f, 'rb').read()).hexdigest()[:8]
def yaz(f, r, y):
    s = open(f, encoding='utf-8').read(); s, n = re.subn(r, y, s); assert n, (f, r); open(f, 'w', encoding='utf-8').write(s)
for f in ('index.html', 'ak.html', 'verse.html'): yaz(f, r'js/eski\.js\?v=\w+', 'js/eski.js?v=' + h('js/eski.js'))
yaz('index.html', r'ak\.html\?v=\w+', 'ak.html?v=' + h('ak.html')); print('tamam', h('js/eski.js'), h('ak.html'))
