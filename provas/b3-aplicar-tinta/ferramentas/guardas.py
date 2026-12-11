"""Guardas: VC5 silhueta (tinta vs antes) e VC8 (56 células; tinta vs medicao-depois.json da VC8)."""
import json, sys
def ld(f): return json.load(open(f, encoding='utf-8'))['medidas']
modo = sys.argv[1]
if modo == 'vc5':
    t = {(m['hora'], m['res']): m['silhueta'] for m in ld(sys.argv[2])}
    a = {(m['hora'], m['res']): m['silhueta'] for m in ld(sys.argv[3])}
    print('| hora | res. | % ≥2,0 tinta (antes) | mín tinta (antes) | p5 tinta (antes) | mediana tinta (antes) | regressão? |')
    print('|---|---|---|---|---|---|---|'); reg = 0
    for k in a:
        x, y = t[k], a[k]; r = x['percentagem_ok'] < y['percentagem_ok']; reg += r
        print('| %s | %s | %.1f (%.1f) | %.3f (%.3f) | %.3f (%.3f) | %.3f (%.3f) | %s |' % (('%g' % k[0]).replace('.', ','), k[1],
              x['percentagem_ok'], y['percentagem_ok'], x['minimo'], y['minimo'], x['p5'], y['p5'], x['mediana'], y['mediana'], 'SIM' if r else 'não'))
    print('\nlinhas com regressão da % ≥2,0:', reg)
else:
    t = ld(sys.argv[2]); r = {(m['hora'], m['res'], m['lua_idade']): m for m in ld(sys.argv[3])}
    n = ok = pior = 0
    print('| lua | hora | res. | % ≥2,0 tinta (ref.) | mín tinta (ref.) | L* fig. tinta (ref.) | px≥90 % | célula |')
    print('|---|---|---|---|---|---|---|---|')
    for m in t:
        s = m['silhueta']; f = m['figura_luz']; y = r[(m['hora'], m['res'], m['lua_idade'])]
        c = s['percentagem_ok'] >= 95 and f['px_L_maior_90_%'] <= 1 and f['L_mediana'] <= 70
        n += 1; ok += c; pior += s['percentagem_ok'] < y['silhueta']['percentagem_ok']
        print('| %g | %s | %s | %.1f (%.1f) | %.3f (%.3f) | %.1f (%.1f) | %.2f | %s |' % (m['lua_idade'], ('%g' % m['hora']).replace('.', ','), m['res'],
              s['percentagem_ok'], y['silhueta']['percentagem_ok'], s['minimo'], y['silhueta']['minimo'], f['L_mediana'], y['figura_luz']['L_mediana'], f['px_L_maior_90_%'], '✔' if c else '✘'))
    print('\nCélulas que passam: %d/%d · células com %% abaixo da referência: %d' % (ok, n, pior))
