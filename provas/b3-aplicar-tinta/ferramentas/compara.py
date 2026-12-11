"""Lado a lado: medição com a tinta aplicada vs candidato (ordem anterior). Critérios da ordem."""
import json, sys
t = json.load(open(sys.argv[1], encoding='utf-8')); c = json.load(open(sys.argv[2], encoding='utf-8'))
key = lambda m: (m['hora'], m['res'])
cm = {key(m): m['diferencial'] for m in c['medidas']}
print('| hora | res. | px % (cand.) | p5 L* tinta (pior) | p5 cand. | Δp5 | ±1,5? | croma tinta (cand.) | matiz tinta (cand.) | matiz 230–320 | croma ≥6 |')
print('|---|---|---|---|---|---|---|---|---|---|---|')
okall = True
for m in t['medidas']:
    x = m['diferencial']; y = cm[key(m)]
    d = x['p5_L_mediana'] - y['p5_L_mediana']
    a = abs(d) <= 1.5; h = 230 <= x['matiz_mediana'] <= 320; cr = x['croma_mediana'] >= 6
    okall &= a and h and cr
    print('| %s | %s | %.1f (%.1f) | %.1f (%.1f) | %.1f | %+.1f | %s | %.1f (%.1f) | %.1f° (%.1f°) | %s | %s |' % (
        ('%g' % m['hora']).replace('.', ','), m['res'], x['px_%_jogo_mediana'], y['px_%_jogo_mediana'],
        x['p5_L_mediana'], x['p5_L_pior'], y['p5_L_mediana'], d, '✔' if a else '✘',
        x['croma_mediana'], y['croma_mediana'], x['matiz_mediana'], y['matiz_mediana'], '✔' if h else '✘', '✔' if cr else '✘'))
print('\nreposições:', t.get('reposicoes'), '· TUDO DENTRO:', okall)
