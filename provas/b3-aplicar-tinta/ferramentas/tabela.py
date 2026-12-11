"""Tabela B3 (mediana e pior quadro) a partir de um ou mais medicao-*.json da medir_b3_sombra_diferencial.gd."""
import json, sys
def ok(v, c): return '✔' if c else '✘'
print('| hora | res. | px sombra % | p5 L* mediana (pior) · limiar | croma mediana (pior) | matiz mediana [mín–máx] | L*<5 % | dif. em verm. % | p5 | croma | matiz |')
print('|---|---|---|---|---|---|---|---|---|---|---|')
for f in sys.argv[1:]:
    d = json.load(open(f, encoding='utf-8'))
    for m in d['medidas']:
        x = m['diferencial']; lim = m['limiar_p5_L']; v = m.get('vermelho') or {}
        h = x['matiz_mediana']
        print('| %s | %s | %.1f | %.1f (%.1f) · ≥%g | %.1f (%.1f) | %.1f° [%.1f–%.1f] | %.1f | %s | %s | %s | %s |' % (
            ('%g' % m['hora']).replace('.', ','), m['res'], x['px_%_jogo_mediana'], x['p5_L_mediana'], x['p5_L_pior'], lim,
            x['croma_mediana'], x['croma_pior'], h, x['matiz_min_quadro'], x['matiz_max_quadro'],
            x['L_menor_5_%_da_sombra_mediana'], v.get('dif_dentro_verm_%_mediana', '—'),
            ok(0, x['p5_L_mediana'] >= lim), ok(0, x['croma_mediana'] >= 6), ok(0, 230 <= h <= 320)))
    print('\nreposições:', d.get('reposicoes'), '· motor:', d.get('motor'), '· placa:', d.get('placa'))
