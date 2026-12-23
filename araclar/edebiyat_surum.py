# edebiyat/ verileri veya js/edebiyat.* degisince calistir: index.html'deki surum damgasini yeniler, JSON'lari denetler
import hashlib,json,re,glob,os
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
h=hashlib.md5()
for f in sorted(glob.glob('edebiyat/**/*.json',recursive=True))+['js/edebiyat.js','js/edebiyat.css']:
    b=open(f,'rb').read();h.update(f.encode()+b)
    if f.endswith('.json'):json.loads(b)
v=h.hexdigest()[:8];s=open('index.html',encoding='utf-8').read()
s,n=re.subn(r"(var EDV=')[^']*'",r"\g<1>"+v+"'",s);assert n==1
open('index.html','w',encoding='utf-8').write(s);print(v)
