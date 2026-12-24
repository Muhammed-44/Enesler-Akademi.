# verse.html icindeki ?v= degerlerini dosya icerigine gore tazeler
import re,hashlib,glob
h=hashlib.md5()
for f in sorted(glob.glob('verse/d/*.json')+glob.glob('oyun/*.json'))+['js/verse-uret.js','js/verse-dil.js']:h.update(open(f,'rb').read())
j=open('js/verse.js',encoding='utf-8').read();j,n=re.subn(r"DV='[^']*'","DV='"+h.hexdigest()[:8]+"'",j,count=1);assert n==1
open('js/verse.js','w',encoding='utf-8').write(j)
t=open('verse.html',encoding='utf-8').read()
for f in ('js/qrcode.js','js/verse-avatar.js','js/verse-tema.js','js/verse.js'):
    v=hashlib.md5(open(f,'rb').read()).hexdigest()[:8];t=re.sub(re.escape(f)+r'(\?v=\w+)?',f+'?v='+v,t)
open('verse.html','w',encoding='utf-8').write(t)
