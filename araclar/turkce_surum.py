# turkce/ verileri veya js/turkce.* degisince calistir: index.html'deki surum damgasini yeniler, JSON'lari denetler
import hashlib,json,re,glob,os
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
h=hashlib.md5()
for f in sorted(glob.glob('turkce/**/*.json',recursive=True))+['js/turkce.js','js/turkce.css']:
    b=open(f,'rb').read();h.update(f.encode()+b)
    if f.endswith('.json'):json.loads(b)
v=h.hexdigest()[:8];s=open('index.html',encoding='utf-8').read()
s,n=re.subn(r"(var TKV=')[^']*'",r"\g<1>"+v+"'",s);assert n==1
open('index.html','w',encoding='utf-8').write(s);print(v)
