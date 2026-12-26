# supabase-js istegi ancak .then/await ile gonderilir. Sonucu hic beklenmeyen (yani HIC GITMEYEN) rpc/from cagrilarini bulur.
# python3 araclar/istek_denetle.py  -> bos cikti = temiz
import re, glob, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
def kapat(s, i):
    d, q = 1, None
    while i < len(s) and d:
        c = s[i]
        if q:
            if c == '\\': i += 1
            elif c == q: q = None
        elif c in '\'"`': q = c
        elif c in '([{': d += 1
        elif c in ')]}': d -= 1
        i += 1
    return i
for f in ['index.html', 'ak.html', 'verse.html'] + sorted(glob.glob('js/*.js')):
    if f == 'js/supabase.js': continue
    s = open(f, encoding='utf-8').read()
    for m in re.finditer(r'\b([A-Za-z_$][\w$]*)\.(rpc|from)\((?=[\'"a-zA-Z])', s):
        if m.group(1) in ('Array', 'Object', 'Buffer', 'Uint8Array', 'storage', 'orpc'): continue
        i, z = kapat(s, m.end()), []
        while True:
            t = re.match(r'\s*\.\s*(\w+)\s*\(', s[i:])
            if not t: break
            z.append(t.group(1)); i = kapat(s, i + t.end())
        if {'then', 'catch', 'finally'} & set(z): continue
        on = s[max(0, m.start() - 60):m.start()]
        if re.search(r'(=>|[;{})])\s*$', on) or re.search(r'(^|[;{}])\s*(window\.)?$', on):
            print('GITMEYEN ISTEK %s:%d  %s' % (f, s.count('\n', 0, m.start()) + 1, s[m.start():m.start() + 80].replace('\n', ' ')))
