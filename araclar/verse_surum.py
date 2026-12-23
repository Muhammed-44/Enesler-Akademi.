# verse.html icindeki ?v= degerlerini dosya icerigine gore tazeler
import re,hashlib
t=open('verse.html',encoding='utf-8').read()
for f in ('js/qrcode.js','js/verse-tema.js','js/verse.js'):
    v=hashlib.md5(open(f,'rb').read()).hexdigest()[:8];t=re.sub(re.escape(f)+r'(\?v=\w+)?',f+'?v='+v,t)
open('verse.html','w',encoding='utf-8').write(t)
