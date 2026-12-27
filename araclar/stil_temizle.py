# hicbir yerde gecmeyen sinif/kimlik kullanan stil kurallarini siler (calisma dizini: depo)
import re,glob
p='index.html';s=open(p,encoding='utf-8').read();n0=len(s)
hay=re.sub(r'<style[^>]*>.*?</style>','',s,flags=re.S)+''.join(open(f,encoding='utf-8',errors='ignore').read() for f in glob.glob('js/*.js')+['ak.html','verse.html'])
W=set(re.findall(r'[A-Za-z_][\w-]*',hay));pre=set(re.findall(r"([A-Za-z_][\w-]*-?)['\"`]\s*\+",hay))|set(re.findall(r'([A-Za-z_][\w-]*-)\$\{',hay))
KALKTI={'credit'}
def var(t):return t not in KALKTI and (t in W or any(t.startswith(q) and len(q)>1 and (q.endswith('-') or len(t)-len(q)<=3) for q in pre))
def bol(x):
    o=[];d=0;b=''
    for c in x:
        d+=c in'([';d-=c in')]'
        if c==','and d==0:o.append(b);b='';continue
        b+=c
    return o+[b]
def olu(x):
    y=re.sub(r':not\((?:[^()]|\([^()]*\))*\)','',x);y=re.sub(r'"[^"]*"|\'[^\']*\'','',y);y=re.sub(r':(is|where|has)\((?:[^()]|\([^()]*\))*\)','',y);y=re.sub(r'\[[^\]]*\]','',y)
    return any(not var(t) for t in re.findall(r'[.#]([A-Za-z_][\w-]*)',y))
SIL=[]
def isle(c):
    o='';i=0;L=len(c)
    while i<L:
        m=re.compile(r'\s*(/\*.*?\*/)?',re.S).match(c,i)
        if m.end()>i:o+=m.group(0);i=m.end();continue
        if c[i]=='}':o+='}';i+=1;continue
        a=c.find('{',i);b=c.find(';',i)
        if a<0:return o+c[i:]
        if c[i]=='@'and 0<=b<a:o+=c[i:b+1];i=b+1;continue
        d=0;j=a
        while j<L:
            if c[j] in'"\'':
                q=c[j];j+=1
                while j<L and c[j]!=q:j+=2 if c[j]=='\\' else 1
            elif c[j]=='{':d+=1
            elif c[j]=='}':
                d-=1
                if d==0:break
            j+=1
        sel=c[i:a];g=c[a+1:j]
        if sel.startswith(('@media','@supports')):
            g2=isle(g)
            if re.sub(r'/\*.*?\*/','',g2,flags=re.S).strip():o+=sel+'{'+g2+'}'
        elif sel.startswith('@'):o+=c[i:j+1]
        else:
            A=bol(sel);K=[x for x in A if not olu(x)]
            if len(K)<len(A):SIL.append(sel[:80])
            if K:o+=(sel if len(K)==len(A) else ','.join(K).strip())+'{'+g+'}'
        i=j+1
    return o
s=re.sub(r'(<style[^>]*>)(.*?)</style>',lambda m:m.group(0) if 'eaAkd' in m.group(1) else m.group(1)+isle(m.group(2))+'</style>',s,flags=re.S)
s=re.sub(r'<style(?: id="?([\w-]+)"?)?>\s*</style>\n?',lambda m:'' if not m.group(1) or m.group(1) not in W else m.group(0),s)
open(p,'w',encoding='utf-8').write(s);print('kural',len(SIL),'silinen karakter',n0-len(s));print(' | '.join(x.strip().replace('\n',' ') for x in SIL[::3])[:5000])
