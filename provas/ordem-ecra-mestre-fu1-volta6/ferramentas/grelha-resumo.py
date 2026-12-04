# FU-1 VOLTA 6 (03/12/2026, FU-4): o resumo da grelha de enquadramentos da câmara livre (`prova-web.mjs --grelha`).
# Escreve <saida>-resumo.txt (uma linha por variação, cada uma fechada com os descolados COMPLETOS e a apontar para o
# passo no <saida>-passos.json) e <saida>-passos.json (as medidas da grelha, tal como estão no relatório).
# uso: python -I grelha-resumo.py <prova-web.json> <saida sem extensão> <caminho do passos.json a partir da raiz do repo>
import json, sys
sys.stdout.reconfigure(encoding="utf-8")
r = json.load(open(sys.argv[1], encoding='utf-8'))
m = r['resultados']['mestre']
figs = m.get('figuras') or {}
passos = []
for geo, x in (('retrato', m), ('paisagem', m.get('paisagem') or {})):
    g = x.get('grelha') or {}
    for i, e in enumerate(g.get('medidas') or []):
        passos.append({'geo': geo, 'chave': f"{geo}|{e['entrada']}|{e['variacao']}", **e})
json.dump({'origem': sys.argv[1].replace(chr(92), '/').split('/')[-2], 'figuras': figs, 'medidas': passos},
          open(sys.argv[2] + '-passos.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
def lista(xs, com_d=True):
    if xs is None: return 'SEM CAMPO'
    if not xs: return 'nenhum'
    return ''.join(f"«{x['nome']}»[{x['id']}]" + (f"({x['dx']:.2f},{x['dy']:.2f})" if com_d else '') for x in xs)
out = []
melhor = {}
for e in passos:
    if e.get('erro'):
        out.append(f"{e['chave']:70} ERRO {e['erro']} | descolados nenhum | passo: {sys.argv[3]}#{e['chave']}")
        continue
    v, c = e['vistos'], e['colados']
    out.append(f"{e['chave']:70} vistos {v[0]}/{v[1]} colados {c[0]} esc {e['escondidos']} fora {e['foraNomes']} fora_css {e['foraCss']:.2f}"
               f" assente {e['assente']} mudou {'sim' if e.get('mudou') else 'nao'} | colados {lista(e.get('coladosIds'))}"
               f" | escondidos {lista(e.get('escondidosIds'), False)} | descolados {lista(e.get('descolados'))} | passo: {sys.argv[3]}#{e['chave']}")
    k = (e['geo'], e['entrada'])
    tc = v[0] if e.get('todosColados') else -1
    b = melhor.setdefault(k, {'max_vistos': -1, 'max_todos_colados': -1, 'onde_tc': [], 'n': 0})
    b['n'] += 1
    b['max_vistos'] = max(b['max_vistos'], v[0])
    if tc > b['max_todos_colados']: b['max_todos_colados'], b['onde_tc'] = tc, [e['variacao']]
    elif tc == b['max_todos_colados'] and tc >= 0: b['onde_tc'].append(e['variacao'])
open(sys.argv[2] + '-resumo.txt', 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print(f"{len(passos)} medidas da grelha ({sum(1 for e in passos if e.get('erro'))} com erro)")
for k, b in melhor.items():
    print(f"{k[0]:9} {k[1]:16} {b['n']} variações: máximo à vista {b['max_vistos']}; máximo à vista com TODOS colados {b['max_todos_colados']} em {b['onde_tc'][:6]}{' …' if len(b['onde_tc']) > 6 else ''}")
