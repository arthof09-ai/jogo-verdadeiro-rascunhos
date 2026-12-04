# Resumo das experiências da câmara livre — FU-1 VOLTA 6 (03/12/2026, FU-2): cada linha fecha com os descolados
# COMPLETOS («nome»[id](dx,dy), todos), os escondidos e (se a consola os dá) os colados com id, e aponta para o passo
# no *-passos.json. A versão da volta 5 cortava o descolado em 90 caracteres e no 1.º espaço do nome (`\S+`).
# uso: python -I resumo-exp.py <log do roteiro-toque> <nome do passos.json>
import sys, re, json
sys.stdout.reconfigure(encoding="utf-8")
CAMPO = {
  # o [id] é opcional: as experiências da volta 5 correram no export da volta 4, que ainda não dava o id
  'descolados': r' descolados=(nenhum|(?:«[^»]*»(?:\[[^\]]+\])?\(-?[\d.]+,-?[\d.]+\))+)',
  'escondidos': r' escondidos=(nenhum|(?:«[^»]*»\[[^\]]+\])+)',
  'colados_id': r' colados_id=(nenhum|(?:«[^»]*»\[[^\]]+\]\(-?[\d.]+,-?[\d.]+\))+)',
}
passos = sys.argv[2] if len(sys.argv) > 2 else '?'
for l in open(sys.argv[1], encoding='utf-8'):
  if '"estado"' not in l: continue
  j = json.loads(l[l.index('{'):])
  m = j.get('medida', '') or ''
  g = lambda k: (re.search(' ' + k + r'=(\S+)', m) or [None, None])[1]
  if not g('nomes_vistos'): continue
  ext = {k: (re.search(v, m) or [None, None])[1] for k, v in CAMPO.items()}
  if ext['descolados'] is None and ' descolados=' in m:
    ext['descolados'] = 'ILEGÍVEL'
  est = j['passo']['estado']
  print(est.ljust(38), 'vistos', g('nomes_vistos'), 'colados', g('nomes_colados'), 'esc', g('nomes_escondidos'), 'fora', g('nomes_fora'),
    'fora_css', g('fora_css'), 'assente', g('assente'),
    '| descolados', ext['descolados'] or 'sem campo', '| escondidos', ext['escondidos'] or 'sem campo',
    *(['| colados', ext['colados_id']] if ext['colados_id'] else []), '| passo:', passos + '#' + est)
