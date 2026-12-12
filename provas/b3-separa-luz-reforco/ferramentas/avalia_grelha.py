"""avalia_grelha.py <medicao.json> — por degrau do reforço: lado (i) silhueta das 2 células, lado (ii) L* da figura."""
import json, sys
d = json.load(open(sys.argv[1], encoding='utf-8'))['medidas']
cel = [(0.0, 19.5), (14.0, 22.0), (14.0, 5.25), (14.0, 19.75), (0.0, 22.0), (0.0, 5.25), (0.0, 19.75), (14.0, 19.5)]
por = {}
for m in d:
    por.setdefault(m['reforco'][0], {})[(m['lua_idade'], m['hora'])] = m
print('| reforço | ' + ' | '.join('lua %g · %s h' % (l, ('%g' % h).replace('.', ',')) for l, h in cel) + ' | (i) | (ii) |')
print('|---' * (len(cel) + 3) + '|')
for a in sorted(por):
    row = []; i_ok = True; ii_ok = True
    for c in cel:
        m = por[a].get(c)
        if m is None: row.append('—'); continue
        s, f = m['silhueta'], m['figura_luz']
        row.append('%.1f %% · %.3f · L* %.1f · ≥90 %.2f' % (s['percentagem_ok'], s['minimo'], f['L_mediana'], f['px_L_maior_90_%']))
        if c in [(0.0, 19.5), (14.0, 22.0)]: i_ok &= s['percentagem_ok'] >= 95
        ii_ok &= f['L_mediana'] < 70 and f['px_L_maior_90_%'] <= 1 and s['percentagem_ok'] >= 95
    print('| %g | %s | %s | %s |' % (a, ' | '.join(row), '✔' if i_ok else '✘', '✔' if ii_ok else '✘'))
