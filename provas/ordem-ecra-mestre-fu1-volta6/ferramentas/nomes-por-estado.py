# FU-1 VOLTA 4 (+ VOLTA 5): por estado medido pela guarda web — nomes à vista/colados/descolados (com o desvio em px
# CSS), assente, fora, e o rasto (as medidas entre o toque e a que vale, com o maior `fora`); a pinça com as medidas a
# meio. VOLTA 5 (FU-2): cada descolado e cada escondido com o id da figura e o lugar dela (relatório `figuras`, da vista
# do Mestre-bot); (FU-1) a câmara livre com nomes à vista marcada [livre c/ nomes].
# VOLTA 6 (03/12/2026): (FU-2) cada COLADO com o id e o lugar (medida directa, `coladosIds`); (FU-7) a porta assente
# (quanto levou); (FU-4) com `--grelha`, o resumo da grelha de enquadramentos fica em grelha-resumo.py.
# uso: python -I nomes-por-estado.py <prova-web.json>
import json
import sys
sys.stdout.reconfigure(encoding="utf-8")

r = json.load(open(sys.argv[1], encoding='utf-8'))
m = r['resultados']['mestre']
figs = m.get('figuras') or {}
CED = {'retrato: «Escolher outra» aberto', 'retrato: cartão de desgraça', 'retrato: pinça com o cartão de desgraça'}
LIVRE = 'câmara livre (abas escondidas)'
linhas = []
n = 0
desc_estados = 0


def quem(x):
    f = figs.get(x.get('id'), {})
    return f"«{x['nome']}» [{x.get('id', 'SEM ID')}; lugar {f.get('lugar') or f.get('fichaId') or '?'}]"


def um(geo, e):
    global n, desc_estados
    n += 1
    d = e.get('descolados')
    ds = 'nenhum' if d == [] else '; '.join(f"{quem(x)} ({x['dx']:.2f}, {x['dy']:.2f})" for x in d) if d else 'SEM CAMPO'
    es = e.get('escondidosIds')
    ss = 'nenhum' if es == [] else '; '.join(quem(x) for x in es) if es else 'SEM CAMPO'
    cl = e.get('coladosIds')
    cs = 'nenhum' if cl == [] else '; '.join(f"{quem(x)} ({x['dx']:.2f}, {x['dy']:.2f})" for x in cl) if cl else 'SEM CAMPO'
    if d:
        desc_estados += 1
    tr = e.get('transitoria') or []
    mx = max([x['foraCss'] for x in tr], default=None)
    marca = '[cedência]' if e.get('onde') in CED else '[livre c/ nomes]' if e.get('onde') == LIVRE else '[livre olhar (20,-20)]' if e.get('onde') == 'câmara livre (abas escondidas), olhar arrastado (20,-20)' else ''
    s = (f"{geo:9} {e.get('onde', 'ao entrar'):45} vistos {e['vistos'][0]}/{e['vistos'][1]} colados {e['colados'][0]}/{e['colados'][1]}"
         f" escondidos {e['escondidos']} fora_css {e['foraCss']} assente={e['assente']} {marca}"
         f" colados: {cs} | descolados: {ds} | escondidos: {ss} | rasto {len(tr)} medidas, maior fora {mx}")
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
todos = m['cartoes']['estados'] + m['estados'] + m['paisagem']['estados']
print(f"# figuras da mesa (id → nome, ficha, casa, lugar): {json.dumps(figs, ensure_ascii=False)}")
print(f"# {n} medidas que valem; com nomes descolados: {desc_estados} (todos na cedência ou na câmara livre de retrato: "
      f"{all((e.get('onde') in CED) or (e.get('onde') == LIVRE) or not e.get('descolados') for e in todos)}); "
      f"com 0 nomes à vista: {sum(1 for e in [m, m['paisagem']] + todos if e['vistos'][0] == 0)}; falhas: {r['falhas']}")
print(f"# porta da jogadora (FU-7, volta 6): {json.dumps(r['resultados'].get('porta'), ensure_ascii=False)}")
