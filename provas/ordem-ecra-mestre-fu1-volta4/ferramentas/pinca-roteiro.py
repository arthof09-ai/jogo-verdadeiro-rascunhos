# FU-1 VOLTA 4 (D-pinca): o `fora` e os nomes a meio de cada gesto (pinça/arrasto) de um roteiro-toque — todas as
# linhas «mestre: ecra …» da consola (roteiro.json) entre o fim do passo anterior ao gesto e a foto seguinte (o ecrã
# assente da foto). Os tempos dos passos vêm do registo do roteiro (as linhas «[ t s] {"passo": …}», escritas no fim
# de cada passo, no mesmo relógio da consola).
# uso: python -I -X utf8 pinca-roteiro.py <roteiro.json> <registo do roteiro>
import json
import re
import sys

r = json.load(open(sys.argv[1], encoding='utf-8'))
cons = [c for c in r['consola'] if c['texto'].startswith('mestre: ecra ')]
reg = []
for linha in open(sys.argv[2], encoding='utf-8', errors='replace'):
    m = re.match(r'\[\s*([\d.]+) s\] (\{"passo".*)$', linha.strip())
    if m:
        reg.append((float(m.group(1)), json.loads(m.group(2))))
FORA = re.compile(r'fora_css=([\d.]+) \((.*?)\) nomes_sobre')
NOMES = re.compile(r'nomes_vistos=(\S+) nomes_colados=(\S+)')
DESC = re.compile(r'descolados=(nenhum|.*?) aviso_sobre')
ASS = re.compile(r'assente=(\w+)')


def resumo(txt):
    f = FORA.search(txt)
    n = NOMES.search(txt)
    d = DESC.search(txt)
    a = ASS.search(txt)
    return (float(f.group(1)), f.group(2), f"vistos {n.group(1)} colados {n.group(2)} descolados {d.group(1) if d else 'SEM CAMPO'}"
            f" assente={a.group(1) if a else '?'}")


print('# gesto | janela (s) | medidas na janela | maior fora_css (o nó) e os nomes nessa medida | a medida da foto seguinte')
for i, (t, x) in enumerate(reg):
    p = x['passo']
    g = 'pinca' if 'pinca' in p else 'arrastar' if 'arrastar' in p else None
    if not g:
        continue
    t0 = reg[i - 1][0] if i else 0.0
    foto = next(((tt, y) for tt, y in reg[i + 1:] if y['passo'].get('estado')), None)
    t1 = foto[0] if foto else t
    janela = [c for c in cons if t0 <= c['s'] <= t1]
    pior = max(janela, key=lambda c: resumo(c['texto'])[0]) if janela else None
    pr = resumo(pior['texto']) if pior else (None, '', '')
    fr = resumo(foto[1]['medida']) if foto and foto[1].get('medida') else (None, '', '')
    print(f"{g} {p[g]} | {t0:.1f}–{t1:.1f} | {len(janela)} | {pr[0]} ({pr[1]}) {pr[2]} | foto "
          f"{foto[1]['passo']['estado'] if foto else None}: fora {fr[0]} ({fr[1]}) {fr[2]}")
