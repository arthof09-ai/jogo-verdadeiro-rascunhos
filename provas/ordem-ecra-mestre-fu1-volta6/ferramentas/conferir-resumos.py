# FU-1 VOLTA 6 (FU-2): recontagem por programa — nenhuma linha de *-resumo.txt com descolado termina a meio.
# Cada linha tem de ter «| descolados X |» com X = «nenhum» ou uma sequência COMPLETA de «nome»[id](dx,dy) (o [id] pode
# faltar só nas experiências corridas no export da volta 4), e fechar com «| passo: <passos.json>#<estado>» (caminho a partir da raiz do repo) — e esse
# ficheiro tem de existir. uso: python -I conferir-resumos.py <raiz do repo> <resumo...>
import sys, re, os
sys.stdout.reconfigure(encoding="utf-8")
DESC = re.compile(r'^(nenhum|(?:«[^»]*»(?:\[[^\]]+\])?\(-?\d+\.\d+,-?\d+\.\d+\))+)$')
base = sys.argv[1]
total = com_desc = mal = 0
for f in sys.argv[2:]:
  for n, l in enumerate(open(f, encoding='utf-8'), 1):
    l = l.rstrip('\n')
    if not l.strip(): continue
    total += 1
    m = re.search(r'\| descolados (.*?) \| ', l)
    p = re.search(r'\| passo: (\S+)#(.+)$', l)
    ok = bool(m and DESC.match(m.group(1)) and p)
    if ok:
      alvo = os.path.normpath(os.path.join(base, p.group(1)))
      ok = os.path.isfile(alvo)
    if m and m.group(1) != 'nenhum': com_desc += 1
    if not ok:
      mal += 1
      print('A MEIO OU SEM PASSO:', os.path.basename(f), n, l[:160])
print(f'{len(sys.argv) - 2} resumos, {total} linhas, {com_desc} com descolado, {mal} a meio ou sem o passo')
sys.exit(1 if mal else 0)
