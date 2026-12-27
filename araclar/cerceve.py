# Avatar cerceveleri: index.html icindeki <style id="eaCerceve"> blogunu uretir. Cerceve resmi ya da olculer degisince calistir.
# Cerceve (::after) hep sabit durur; profil resmi ya da harf (::before) cercevenin icinde 3B doner (--bx/--by betikten, frsal CSS'ten).
import re, hashlib
from PIL import Image
# ad: (parilti rengi, dis bosluk ust/sag/alt/sol, cerceve en/boy/sol/ust %) -- yuvarlak cerceveler
Y = {'stu': ('#a55bff', (.1499, .2824, .2346, .4256), (170.8, 138.44, -42.56, -14.99)), 'tea': ('#b36bff', (.2590, .7252, .3483, .7252), (244.2, 160.7, -72.5, -25.9)),
 'ilim': ('#e8b45a', (.2839, .5822, .4133, .5822), (216.1, 169.7, -58.2, -28.4)), 'sakura': ('#ff77c0', (.2652, .4845, .3176, .4845), (196.7, 158.3, -48.2, -26.5)),
 'simya': ('#6dff5a', (.1868, .5993, .2426, .5993), (212.2, 142.9, -59.9, -18.7)), 'kasif': ('#5ab8ff', (.1976, .6228, .2729, .6228), (218.2, 147.1, -55.9, -19.8)),
 'gok': ('#59a8ff', (.2816, .6568, .4673, .6568), (225.8, 174.9, -60.1, -28.2)), 'kaptan': ('#46c8ff', (.2821, .7027, .3532, .7027), (238.3, 163.5, -68.0, -28.2)),
 'defne': ('#ffc84a', (.3053, .3050, .3771, .2810), (158.6, 168.23, -28.1, -30.53)), 'alev': ('#ff6a1f', (.3245, .5465, .3712, .5465), (200.0, 169.6, -45.4, -32.4)),
 'ejder': ('#7fdcff', (.3451, .7567, .2990, .7567), (231.8, 164.4, -56.2, -34.5)), 'tac': ('#ffd34d', (.5159, .6030, .3134, .6030), (216.5, 182.9, -60.3, -51.6))}
# kare cerceveler (yalniz Admin gorur): (parilti rengi, resmin sol/ust/boy orani -- cercevenin ic bosluguna oturur)
K = {'stu': ('#b06bff', .04, .06, .90), 'tea': ('#b36bff', .07, .07, .86), 'ilim': ('#e8b45a', .02, .02, .92), 'sakura': ('#ff77c0', .05, .06, .88), 'simya': ('#6dff5a', .01, .01, .96),
 'kasif': ('#5ab8ff', .05, .06, .88), 'gok': ('#59a8ff', .08, .06, .84), 'kaptan': ('#46c8ff', .06, .09, .88), 'defne': ('#ffc84a', .03, .05, .94), 'alev': ('#ff7a3a', .07, .05, .86),
 'ejder': ('#7fd4ff', .07, .10, .88), 'tac': ('#ffd35a', .03, .05, .94)}
im = lambda f: 'url(%s?v=%s)' % (f, hashlib.md5(open(f, 'rb').read()).hexdigest()[:8])
yz = lambda x: ('%.2f' % x).rstrip('0').rstrip('.') + '%'
bosluk = lambda m: 'margin:' + ' '.join('calc(var(--d)*%s)' % ('%.4f' % x).rstrip('0') for x in (m if m[1] != m[3] else m[:3])) + '!important'
def don(x, y): return 'transform:perspective(calc(var(--d)*3)) translate(calc(var(--d)*.03*(var(--bx,0) + %s)),calc(var(--d)*.03*(var(--by,0) + %s))) rotateX(calc(-12deg*(var(--by,0) + %s))) rotateY(calc(15deg*(var(--bx,0) + %s)))' % (x, y, y, x)
C = '''#frCard .frg{display:grid;grid-template-columns:repeat(auto-fill,minmax(170px,1fr));gap:18px 10px;margin-top:16px;padding:6px 2px}
#frCard .fri{display:flex;flex-direction:column;align-items:center;gap:16px;min-width:0;padding:36px 8px 14px;border:1px solid var(--line,#8884);border-radius:14px;background:none;color:inherit;font:inherit;cursor:pointer}
#frCard .fri.on{outline:2px solid var(--c10,#4ade80)}#frCard .fri.lk{cursor:not-allowed}#frCard .fri .avatar{font-size:20px}#frCard .fri b{font-size:13px}#frCard .fri small{font-size:11.5px;opacity:.8}
#frCard .frbar{height:8px;border-radius:6px;background:#8883;overflow:hidden;margin-top:8px}#frCard .frbar i{display:block;height:100%;background:linear-gradient(90deg,#4ade80,#ffd36b);border-radius:6px;transition:width .6s}
.fr{--d:34px;--p:0% 0% 100%;position:relative!important;isolation:isolate;flex:none!important;box-sizing:border-box;width:var(--d)!important;height:var(--d)!important;min-width:var(--d)!important;min-height:var(--d)!important;margin:9px;padding:0!important;border-color:transparent!important;overflow:visible!important;-webkit-text-fill-color:transparent;text-shadow:none!important}
.fr.fr.fr{box-shadow:inset 0 3px 7px #0009,0 1px 3px #0009!important}
.fr::before,.fr::after{content:"";position:absolute;pointer-events:none}
.fr::before{content:attr(data-h);z-index:1;left:0;top:0;width:100%;height:100%;display:flex;align-items:center;justify-content:center;border-radius:inherit;-webkit-text-fill-color:currentColor;''' + don(0, 0) + '''}
.fr.fr.ph{background-color:#15110f!important;background-size:0 0!important}
.fr.ph::before{content:"";background:center/cover no-repeat;background-image:inherit;box-shadow:inset 0 0 calc(var(--d)*.09) #0009}
.fr::after{z-index:2;background:var(--im) center/100% 100% no-repeat;filter:drop-shadow(0 2px 2px #0009)}
@keyframes frsal{0%,to{''' + don(0, 0) + ''';animation-timing-function:ease-out}25%{''' + don(.95, .35) + ''';animation-timing-function:ease-in-out}75%{''' + don(-.95, -.35) + ''';animation-timing-function:ease-in}}
#eaPf .ea-pfa::before,.fri .fr::before{animation:frsal 6s 4}
@media(prefers-reduced-motion:reduce){.fr.fr::before{animation:none;transform:none}}
'''.replace('--p:0% 0% 100%;', '')
for k, (g, m, (w, h, l, t)) in Y.items():
    C += '.fr.fr-%s{--g:%s;%s}.fr-%s::after{--im:%s;width:%s;height:%s;left:%s;top:%s}\n' % (k, g, bosluk(m), k, im('cerceve/%s.webp' % k), yz(w), yz(h), yz(l), yz(t))
C += '.fr.fr-yildiz{--g:#8fdcff;border-radius:10%%!important;margin:calc(var(--d)*.24)!important}.fr-yildiz::after{--im:%s;width:142.2%%;height:142.2%%;left:-21.1%%;top:-21.1%%}\n' % im('cerceve/yildiz.webp')
C += '#avatar.fr{--d:26px;font-size:12px}.fri .fr.fr{--d:46px;margin-left:auto!important;margin-right:auto!important}@media(max-width:560px){#frCard .frg{grid-template-columns:repeat(2,minmax(0,1fr))}.fri .fr.fr{--d:40px}}\n'
# yalniz Admin
C += 'html.yon #avatar.fr.fr-tac{top:2px}'                                        # tacin ucu ekranin ust kenarina degmesin
s4 = lambda e='': ','.join('html.yon .fr.fr.fr-%s%s' % (k, e) for k in K)
C += s4() + '{border-radius:10%!important;margin:calc(var(--d)*.24)!important}' + s4('::after') + '{width:146%;height:146%;left:-23%;top:-23%}' + s4('::before') + '{border-radius:4%}\n'
for k, (g, x, y, b) in K.items():
    w, h = Image.open('cerceve/kare/%s.webp' % k).size; f = 146 * (h / w - 1)                       # kareden uzun resmin fazlasi yukari tasar (tac)
    C += 'html.yon .fr.fr.fr-%s{--g:%s}html.yon .fr.fr.fr-%s::after{--im:%s%s}html.yon .fr.fr.fr-%s.ph::before{left:%s;top:%s;width:%s;height:%s}\n' % (k, g, k, im('cerceve/kare/%s.webp' % k), ';height:%s;top:%s' % (yz(146 + f), yz(-23 - f)) if f > .01 else '', k, yz(x * 100), yz(y * 100), yz(b * 100), yz(b * 100))
s = open('index.html', encoding='utf-8').read(); B = '<style id="eaCerceve">/* araclar/cerceve.py uretir, elle degistirme */\n' + C + '</style>\n'
if '<style id="eaCerceve">' in s: s, n = re.subn(r'<style id="eaCerceve">.*?</style>\n', lambda m: B, s, flags=re.S); assert n == 1
else: assert s.count('</head>') == 1; s = s.replace('</head>', B + '</head>')
open('index.html', 'w', encoding='utf-8').write(s); print(len(B), 'karakter')
