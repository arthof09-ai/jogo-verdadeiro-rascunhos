# FU-1 VOLTA 4: por estado medido pela guarda web — nomes à vista/colados/descolados (com o desvio em px CSS), assente,
# fora, e o rasto (as medidas entre o toque e a que vale, com o maior `fora`); a pinça com as medidas a meio.
# uso: python -I nomes-por-estado.py <prova-web.json>
import json
import sys

r = json.load(open(sys.argv[1], encoding='utf-8'))
m = r['resultados']['mestre']
CED = {'retrato: «Escolher outra» aberto', 'retrato: cartão de desgraça', 'retrato: pinça com o cartão de desgraça'}
linhas = []
n = 0
desc_estados = 0


def um(geo, e):
    global n, desc_estados
    n += 1
    d = e.get('descolados')
    ds = 'nenhum' if d == [] else '; '.join(f"«{x['nome']}» ({x['dx']:.2f}, {x['dy']:.2f})" for x in d) if d else 'SEM CAMPO'
    if d:
        desc_estados += 1
    tr = e.get('transitoria') or []
    mx = max([x['foraCss'] for x in tr], default=None)
    s = (f"{geo:9} {e.get('onde', 'ao entrar'):45} vistos {e['vistos'][0]}/{e['vistos'][1]} colados {e['colados'][0]}/{e['colados'][1]}"
         f" escondidos {e['escondidos']} fora_css {e['foraCss']} assente={e['assente']}"
         f" {'[cedência]' if e.get('onde') in CED else ''} descolados: {ds} | rasto {len(tr)} medidas, maior fora {mx}")
    if e.get('pinca'):
        p = e['pinca']
        s += (f" | PINÇA {p['de']}→{p['ate']}→{p['de']} px CSS em {p['centro']}, {p['amostrasAMeio']} medidas a meio (dedos afastados),"
              f" maior fora a meio {p['maiorForaAMeio']}, no rasto {p['maiorForaNoRasto']}")
    linhas.append(s)


um('retrato', m)
for e in m['estados']:
    um('retrato', e)
um('paisagem', m['paisagem'])
for e in m['paisagem']['estados']:
    um('paisagem', e)
for e in m['cartoes']['estados']:
    um('cartões', e)
print('\n'.join(linhas))
print(f"# {n} medidas que valem; com nomes descolados: {desc_estados} (todas na cedência: "
      f"{all((e.get('onde') in CED) or not e.get('descolados') for e in m['cartoes']['estados'] + m['estados'] + m['paisagem']['estados'])}); falhas: {r['falhas']}")
