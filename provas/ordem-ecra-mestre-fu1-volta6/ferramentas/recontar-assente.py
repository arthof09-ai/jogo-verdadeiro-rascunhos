# FU-1 VOLTA 6 (FU-8): recontagem por programa — quantas medidas que valem foram lidas sem o ecrã assente
# (assente != «sim») num prova-web.json do CI. uso: python -I recontar-assente.py <prova-web.json>
import json, sys
sys.stdout.reconfigure(encoding="utf-8")
r = json.load(open(sys.argv[1], encoding='utf-8'))
m = r['resultados']['mestre']
ms = [('retrato', 'ao entrar', m)] + [('retrato', e['onde'], e) for e in m.get('estados', [])]
p = m.get('paisagem') or {}
if p: ms += [('paisagem', 'ao entrar', p)] + [('paisagem', e['onde'], e) for e in p.get('estados', [])]
ms += [('cartões', e['onde'], e) for e in (m.get('cartoes') or {}).get('estados', [])]
nao = [(g, o, e.get('assente'), e.get('esperouMs')) for g, o, e in ms if e.get('assente') != 'sim']
print(f"{len(ms)} medidas que valem; lidas sem o ecrã assente: {len(nao)}")
for x in nao: print('  ', x)
print('falhas do relatório:', len(r.get('falhas', [])), r.get('falhas', []))
