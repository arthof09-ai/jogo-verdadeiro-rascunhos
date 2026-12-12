"""funde_vc8.py <final|base> — junta os JSON das partes (med/vc8-<a>/r*/medicao-*.json) num só, confere as 56 células
(4 luas × 7 horas × 2 res.) sem repetidos e escreve medicao-vc8-<a>.json + tabela-vc8-<a>.md com os 3 limiares."""
import json, sys, glob, os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
a = sys.argv[1]; D = os.path.join(R, 'med', 'vc8-' + a)
partes = sorted(glob.glob(os.path.join(D, 'r*', 'medicao-*.json')))
base = None; med = []
for p in partes:
    j = json.load(open(p, encoding='utf-8'))
    for m in j['medidas']: m['_parte'] = os.path.basename(os.path.dirname(p))
    med += j['medidas']
    if base is None: base = {k: v for k, v in j.items() if k != 'medidas'}
def res(m):
    r = m.get('res') or m.get('resolucao'); return r if isinstance(r, str) else '%dx%d' % tuple(r[:2]) if isinstance(r, list) else str(r)
chave = lambda m: (res(m), m['lua_idade'], m['hora'])
ks = [chave(m) for m in med]
assert len(ks) == len(set(ks)), 'células repetidas'
esp = {(r, l, h) for r in ('1920x1080', '873x393') for l in (0.0, 7.0, 14.0, 21.0) for h in (19.25, 19.5, 19.75, 22.0, 5.25, 5.5, 5.75)}
falta = esp - set(ks); extra = set(ks) - esp
base['partes'] = [os.path.relpath(p, D).replace(os.sep, '/') for p in partes]; base['medidas'] = med
json.dump(base, open(os.path.join(D, 'medicao-vc8-%s.json' % a), 'w', encoding='utf-8'), ensure_ascii=False, indent='\t')
ok = 0; linhas = []
for m in sorted(med, key=lambda m: (m['_parte'][:4], m['lua_idade'], (m['hora'] - 12) % 24)):
    s, f = m['silhueta'], m['figura_luz']
    c = s['percentagem_ok'] >= 95 and f['L_mediana'] <= 70 and f['px_L_maior_90_%'] <= 1
    ok += c
    linhas.append('| %s | %g | %s | %.1f %% | %.3f | %.1f | %.2f %% | %s | %s |' % (res(m), m['lua_idade'], ('%g' % m['hora']).replace('.', ','),
        s['percentagem_ok'], s['minimo'], f['L_mediana'], f['px_L_maior_90_%'], m['reforco'][0], '✔' if c else '✘'))
out = ['# VC8 — %s (%d células; faltam %d; a mais %d)' % (a, len(med), len(falta), len(extra)), '',
       'Limiares: silhueta ≥ 2,0 em ≥ 95 % dos quadros · L* mediana da figura ≤ 70 · píxeis L* ≥ 90 ≤ 1 %.', '',
       '| res | lua | hora | silhueta % ok | silhueta mín | L* mediana | px ≥90 | reforço amb. | cumpre |', '|---|---|---|---|---|---|---|---|---|'] + linhas
out += ['', '**%d/%d**' % (ok, len(med)), 'Fonte: ' + ', '.join(base['partes'])]
open(os.path.join(D, 'tabela-vc8-%s.md' % a), 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print(a, len(med), 'células, faltam', sorted(falta), 'a mais', sorted(extra), '→ cumprem %d/%d' % (ok, len(med)))
