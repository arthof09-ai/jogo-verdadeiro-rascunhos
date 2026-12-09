import json,sys
from collections import defaultdict
# calib.py log... -> por reforço: células (lua, hora) com silhueta e lavagem
F={0.0:'nova',7.0:'q.cresc',14.0:'cheia',21.0:'q.ming'}
g=defaultdict(list)
for fn in sys.argv[1:]:
    for l in open(fn,encoding='utf-8',errors='replace'):
        if l.startswith('[b3] {'):
            m=json.loads(l[5:]); rf=tuple(m.get('reforco') or [40.0,6.0,0.0,0.0])
            g[(fn.split('/')[-1],rf,m['res'])].append(m)
for (fn,rf,res),ms in g.items():
    def ok(m): return m['silhueta_%_ok']>=95 and m['fig_px_L90_%']<=1 and m['fig_L_mediana']<=70
    print(f"{fn} {rf} {res}: "+' · '.join(f"{F.get(m['lua'],m['lua'])} {m['hora']}h {m['silhueta_%_ok']}% L{m['fig_L_mediana']}/{m['fig_px_L90_%']}{'' if ok(m) else '✘'}" for m in ms))
