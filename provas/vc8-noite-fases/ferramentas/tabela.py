import json, sys
from collections import defaultdict
# tabela.py medicao.json [...] -> tabela markdown por fase (lua) × hora × resolução
FASE = {0.0: 'nova', 7.0: 'quarto crescente', 14.0: 'cheia', 21.0: 'quarto minguante'}
ORD_H = [19.25, 19.5, 19.75, 22.0, 5.25, 5.5, 5.75]


def lav(m):
    f = m['figura_luz']
    return f['px_L_maior_90_%'] > 1.0 or f['L_mediana'] > 70


def fmt(x):
    return str(x).replace('.', ',')


for fn in sys.argv[1:]:
    d = json.load(open(fn, encoding='utf-8'))
    ms = d['medidas']
    rf = ms[0]['reforco']
    print(f"\n### {fn.split('/')[-1]} — reforço (ambiente, lua, compensa, piso) = ({', '.join(fmt(x) for x in rf)})\n")
    print('| fase | res. | ' + ' | '.join(fmt(h) + ' h' for h in ORD_H) + ' | fase passa? |')
    print('|---|---|' + '---|' * (len(ORD_H) + 1))
    g = defaultdict(dict)
    for m in ms:
        g[(m['lua_idade'], m['res'])][m['hora']] = m
    tot_ok = True
    for (idade, res) in sorted(g, key=lambda k: (k[0], -int(k[1].split('x')[0]))):
        cel = []
        ok_f = True
        for h in ORD_H:
            m = g[(idade, res)].get(h)
            if m is None:
                cel.append('—'); continue
            s = m['silhueta']; f = m['figura_luz']
            ok = s['percentagem_ok'] >= 95 and not lav(m)
            ok_f &= ok
            cel.append(f"{'✔' if ok else '✘'} {fmt(s['percentagem_ok'])} % · mín {fmt(s['minimo'])} · L\\* {fmt(f['L_mediana'])}/{fmt(f['px_L_maior_90_%'])} %")
        tot_ok &= ok_f
        print(f"| {FASE.get(idade, idade)} | {res} | " + ' | '.join(cel) + f" | {'**SIM**' if ok_f else '**NÃO**'} |")
    n = len(ms)
    nok = sum(1 for m in ms if m['silhueta']['percentagem_ok'] >= 95 and not lav(m))
    print(f"\nCélulas que passam: {nok}/{n}. Todas as fases passam: {'SIM' if tot_ok else 'NÃO'}.")
