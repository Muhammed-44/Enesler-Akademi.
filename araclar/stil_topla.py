# Govdeye dagilmis <style> bloklarini, sirasini bozmadan acilis ekraninin (fxSplash) hemen arkasina toplar.
# Boylece sayfa okunurken her blokta butun ekran yeniden hesaplanmaz. Tekrar calistirmak zararsizdir.
import re
p='index.html';s=open(p,encoding='utf-8').read()
i=s.index('<div id="fxSplash"');k=s.index('</script>',s.index('id="fxDustJs"',i))+9
g=s[k:];pr=[(m.start(),m.end()) for m in re.finditer(r'<script[^>]*>.*?</script>|<!--.*?-->|<textarea.*?</textarea>|<svg.*?</svg>',g,re.S)]
L=[];out=[];son=0
for m in re.finditer(r'<style[^>]*>.*?</style>',g,re.S):
    if any(a<m.start()<b for a,b in pr):continue
    L.append(m.group(0));out.append(g[son:m.start()]);son=m.end()
    if g[son:son+1]=='\n' and (not out[-1] or out[-1].endswith('\n')):son+=1
out.append(g[son:])
t=s[:k]+'\n'+'\n'.join(L)+'\n'+''.join(out).lstrip('\n')
open(p,'w',encoding='utf-8').write(t);print(len(L),'stil toplandi',len(s),'->',len(t))
