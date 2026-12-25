# BEKLEYEN TEMA CALISMASI (yayinda DEGIL). Kullanici "Tema" deyince: python3 araclar/tema_bekleyen.py && python3 araclar/tema_akademi.py
# 1) renkli temalarda sakin zemin, 2) sabit sarilar -> --sv (temanin ikinci rengi), 3) sohbetin laciverti -> tema zemini
import re
p='index.html';s=open(p,encoding='utf-8').read()
a=s.index('function vivid(hex,t,i){');b=s.index('function tr(hex,dh,ss)')
s=s[:a]+"/* zemin tonu, kart tonu, doygunluk: yuzeyler sakin, vurgu canli, ikinci vurgu mat altin (Sade'deki dagilim) */\nvar YZ={zumrut:[168,158,.40],turkuaz:[205,198,.42],gunbatimi:[14,22,.36],seker:[256,264,.36]};\nfunction vivid(hex,t,i){var c=px(hex),l=(Math.max(c[0],c[1],c[2])+Math.min(c[0],c[1],c[2]))/2,h=t[2],s=t[3],y=YZ[t[0]];\n if(i==10)return 'hsl(42 52% 74% / '+c[3].toFixed(2)+')';\n if(i==4||i==5){h=t[4];s=t[0]=='zumrut'||t[0]=='turkuaz'?.62:.95;l=t[0]=='seker'?(i==4?.55:.8):t[0]=='gunbatimi'?(i==4?.45:.7):(i==4?.42:.74)}\n else if(l>.97||l<.03)return hex;\n else if(l<.42){h=l<.19?y[0]:y[1];s=y[2];l*=1.13}\n else if(l>.55){l+=(.97-l)*.5;s*=.32}\n else s*=.6;\n return 'hsl('+h+' '+(s*100).toFixed(0)+'% '+(l*100).toFixed(1)+'% / '+c[3].toFixed(2)+')'}\n"+s[b:]
open(p,'w',encoding='utf-8').write(s)
import re,collections
p='index.html';s=open(p,encoding='utf-8').read()
MUAF={'eaSeriCss','eaAkd','eaProCss','eaEbxL2','eaEbxLg','eaEbxRec','fxSplashPro','eaKapak','eaLbList','eaFeedbackCss','eaToastPro','eaOyCss','tcRotCss','eaGroupsMedia','eaGpuLight','eaPanel','kyCss','ptDashFix'}
SMUAF=re.compile(r'#ck|\.ck|\.md1|\.v3-pc|#ptDash|gunbatimi|login|k-note|#streak|warn|\.v3-emb')
def hsl(r,g,b):
    r,g,b=r/255,g/255,b/255;mx,mn=max(r,g,b),min(r,g,b);l=(mx+mn)/2;d=mx-mn
    if d<.16 or mx!=r:return None,l
    return 60*((g-b)/d),l
N=collections.Counter()
def col(r,g,b,a,acik):
    h,l=hsl(r,g,b)
    if h is None or not 30<=h<=57:return None
    if acik:
        c='var(--sv)' if l<.56 else 'color-mix(in srgb,var(--sv) %d%%,#fff)'%(45 if l<.75 else 14)
    else:
        c='color-mix(in srgb,var(--sv) 45%,#fff)' if l>.84 else 'var(--sv)' if l>=.45 else 'color-mix(in srgb,var(--sv) 72%,#000)'
    if a<1:c='color-mix(in srgb,%s %d%%,transparent)'%(c,round(a*100))
    return c
R=re.compile(r'#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})(?![0-9a-zA-Z_-])|rgba?\((\d+), *(\d+), *(\d+)(?:, *([\d.]+))?\)')
def blok(m):
    i=re.search(r'id="?([\w-]+)',m.group(1));i=i.group(1) if i else ''
    if i in MUAF:return m.group(0)
    o=[];
    for x in re.split(r'(\})',m.group(2)):
        k=x.rfind('{')
        if k<0:o.append(x);continue
        sel=x[:k]
        if SMUAF.search(sel[-400:]):o.append(x);continue
        acik=('=beyaz' in sel or 'tema-acik' in sel or '="beyaz"' in sel) and ':not(' not in sel
        def d(z):
            if z.group(1):
                q=z.group(1)
                if len(q)<6:q=''.join(c*2 for c in q)
                v=[int(q[j:j+2],16) for j in range(0,len(q),2)];a=v[3]/255 if len(v)>3 else 1
            else:v=[int(z.group(j)) for j in(2,3,4)];a=float(z.group(5) or 1)
            c=col(v[0],v[1],v[2],a,acik)
            if c is None:return z.group(0)
            N[i]+=1;return c
        o.append(x[:k]+R.sub(d,x[k:]))
    return '<style'+m.group(1)+'>'+''.join(o)+'</style>'
s=re.sub(r'<style([^>]*)>(.*?)</style>',blok,s,flags=re.S)
def Q(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:80]);s=s.replace(a,b)
# panel: ikinci ton ve ad rengi
Q('--tb:#d9b15a}\n','--tb:var(--sv)}\n')
for t in('--ta:#5fd38d;--tb:#e3c169','--ta:#4fd1c5;--tb:#e6c36a','--ta:#fb8c3c;--tb:#f0d9a8','--ta:#b98af5;--tb:#e6c36a','--ta:#2a7d57;--tb:#a87418'):Q(t,t[:t.index('--tb')]+'--tb:var(--sv)')
Q('line-height:1.25;color:#ecc873!important','line-height:1.25;color:var(--sv)!important')
Q('html[data-tema=beyaz] body #sidebar#sidebar .brand b{color:#8a5d0c!important}','')
# degisken tablosu
Q("if(i==10)return 'hsl(42 52% 74% / '+c[3].toFixed(2)+')';","if(i==10)return 'hsl('+y[3]+' / '+c[3].toFixed(2)+')';")
Q('var YZ={zumrut:[168,158,.40],turkuaz:[205,198,.42],gunbatimi:[14,22,.36],seker:[256,264,.36]};',"var YZ={zumrut:[168,158,.40,'92 36% 78%'],turkuaz:[205,198,.42,'204 62% 81%'],gunbatimi:[14,22,.36,'28 78% 78%'],seker:[256,264,.36,'238 70% 86%']};")
Q("vurgu canli, ikinci vurgu mat altin (Sade'deki dagilim)","vurgu canli, ikinci vurgu --sv ile ayni")
Q("if(i==10)return 'hsl(38 75% 38% / '+a.toFixed(2)+')'","if(i==10)return 'hsl(204 42% 33% / '+a.toFixed(2)+')'")
Q("'--ac2':'#a87418'","'--ac2':'#315d78'")
Q('<!--/STIL-->','''<style id="eaIkinci">/* --sv: temanin ikinci rengi. Sabit sari/altin yazma; altin yalniz seri, rozet, uyari */
html{--sv:hsl(14 46% 81%)}html[data-tema=zumrut]{--sv:hsl(92 36% 78%)}html[data-tema=turkuaz]{--sv:hsl(204 62% 81%)}html[data-tema=gunbatimi]{--sv:hsl(28 78% 78%)}html[data-tema=seker]{--sv:hsl(238 70% 86%)}html[data-tema=beyaz]{--sv:hsl(204 42% 33%)}html.tema-akd[data-tema=beyaz]{--sv:#2b5096}
</style>
<!--/STIL-->''')
open(p,'w',encoding='utf-8').write(s);print(sum(N.values()),N.most_common(12))

import re,colorsys
p='index.html';s=open(p,encoding='utf-8').read();n=0
MU={'eaAkd','eaAdmTema','eaLightFix','eaTik'}
R=re.compile(r'#([0-9a-fA-F]{8}|[0-9a-fA-F]{6})(?![0-9a-zA-Z_-])')
def blok(m):
    global n
    i=re.search(r'id="?([\w-]+)',m.group(1));i=i.group(1) if i else ''
    if i in MU or m.group(2).count('sohbet')+m.group(2).count('.v3-')<3:return m.group(0)
    o=[]
    for x in re.split(r'(\})',m.group(2)):
        k=x.rfind('{')
        if k<0 or 'beyaz' in x[:k] or 'acik' in x[:k]:o.append(x);continue
        def d(q):
            global n
            h=q.group(1);r,g,b=[int(h[j:j+2],16)/255 for j in(0,2,4)];hh,l,_=colorsys.rgb_to_hls(r,g,b)
            if not(l<.24 and b>r+.02 and .5<hh<.72):return q.group(0)
            c='var(--gk)' if l<.085 else 'var(--gy)' if l<.15 else 'var(--gu)';n+=1
            return c if len(h)<8 else 'color-mix(in srgb,%s %d%%,transparent)'%(c,round(int(h[6:],16)/2.55))
        ps=re.split(r'(;)',x[k+1:]);
        for j,z in enumerate(ps):
            if re.match(r'\s*background',z):ps[j]=R.sub(d,z)
        o.append(x[:k+1]+''.join(ps))
    return '<style'+m.group(1)+'>'+''.join(o)+'</style>'
s=re.sub(r'<style([^>]*)>(.*?)</style>',blok,s,flags=re.S)
def Q(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:80]);s=s.replace(a,b)
Q('html{--sv:hsl(14 46% 81%)}','html{--sv:hsl(14 46% 81%);--gk:color-mix(in srgb,var(--c0) 70%,#050506);--gy:color-mix(in srgb,var(--panel) 60%,var(--gk));--gu:color-mix(in srgb,var(--panel) 90%,#fff 4%)}html[data-tema=beyaz]{--gk:#0b1120;--gy:#151d2c;--gu:#243247}')
open(p,'w',encoding='utf-8').write(s);print(n)
