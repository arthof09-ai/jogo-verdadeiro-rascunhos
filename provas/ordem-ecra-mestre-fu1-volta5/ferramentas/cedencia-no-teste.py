# FU-1 VOLTA 4 (D-col): os nomes descolados no teste sem cabeça (suites/ecra_mestre_retrato.log), estado a estado, com o
# desvio medido (px CSS; x para a direita, y para baixo) e o maior desvio (a distância).
# FU-1 VOLTA 5: o nome traz o id da figura entre [] (FU-2); e a maior subida (dy mais negativo, o passo 3 `_subir`).
# uso: python -I -X utf8 cedencia-no-teste.py <ecra_mestre_retrato.log>
import re
import sys
s = open(sys.argv[1], encoding='utf-8').read()
print(s.splitlines()[0])
rows = re.findall(r'ok    (.*?): cada nome à vista colado à figura ou com o desvio medido — (\d+) colados \+ (\d+) descolados = (\d+) à vista \((.*)\)', s)
com = [r for r in rows if r[2] != '0']
mx, mxs, n = 0.0, None, 0
sobe, sobes = 0.0, None
for r in com:
    for nome, dx, dy in re.findall(r'«([^»]*)» (?:\[[^\]]*\] )?\((-?[\d.]+), (-?[\d.]+)\) px CSS', r[4]):
        n += 1
        d = (float(dx) ** 2 + float(dy) ** 2) ** .5
        if float(dy) < sobe:
            sobe, sobes = float(dy), (r[0], nome, dx, dy)
        if d > mx:
            mx, mxs = d, (r[0], nome, dx, dy)
print(f'# estados com a verificação: {len(rows)}; com nomes descolados: {len(com)}; nomes descolados (somados por estado): {n}')
print(f'# maior desvio: {mx:.2f} px CSS — {mxs}')
print(f'# maior subida (dy mais negativo): {sobe:.2f} px CSS — {sobes}')
for r in rows:
    print(f'{r[0]} | {r[1]} colados + {r[2]} descolados = {r[3]} à vista | {r[4]}')
