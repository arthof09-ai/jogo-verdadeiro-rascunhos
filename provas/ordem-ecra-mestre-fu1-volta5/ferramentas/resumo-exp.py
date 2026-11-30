# Resumo das experiências da câmara livre (FU-1 volta 5): por cada «estado» do roteiro, a última medida do ecrã do Mestre.
# uso: python -I resumo-exp.py <log do roteiro-toque>
import sys,re,json
sys.stdout.reconfigure(encoding="utf-8")
for l in open(sys.argv[1],encoding='utf-8'):
  if '"estado"' not in l: continue
  j=json.loads(l[l.index('{'):])
  m=j.get('medida','') or ''
  g=lambda k: (re.search(' '+k+r'=(\S+)',m) or [None,None])[1]
  if g('nomes_vistos'): print(j['passo']['estado'][:38].ljust(38), 'vistos',g('nomes_vistos'),'colados',g('nomes_colados'),'esc',g('nomes_escondidos'),'fora',g('nomes_fora'),'fora_css',g('fora_css'),'assente',g('assente'), 'desc', (re.search(r'descolados=(\S+)',m) or [0,''])[1][:90])
