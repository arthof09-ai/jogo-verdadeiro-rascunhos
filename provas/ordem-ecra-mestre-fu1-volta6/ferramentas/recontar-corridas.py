# FU-1 VOLTA 6: recontagem por programa das corridas da guarda (FU-3, FU-7): por corrida, a porta (assente, escondida,
# esperou), as falhas do relatório (todas e as do Mestre), o exit do passo do CI e quantas cadeias tem a linha «FALHA:»
# comparadas uma a uma com as falhas do relatório.  uso: python -I recontar-corridas.py <pasta f2-guarda> <nome>...
import json, os, sys
sys.stdout.reconfigure(encoding="utf-8")
base = sys.argv[1]
for n in sys.argv[2:]:
    r = json.load(open(os.path.join(base, n, 'prova-web.json'), encoding='utf-8'))
    p = r['resultados'].get('porta') or {}
    fal = r.get('falhas', []); mes = [f for f in fal if f.startswith('Mestre')]
    linhas = open(os.path.join(base, f'passo-ci-{n}.txt'), encoding='utf-8').read().splitlines()
    ex = [l for l in linhas if l.startswith('exit=')][-1]
    fl = [l for l in linhas if l.startswith('FALHA: ')]
    cad = fl[0][len('FALHA: '):] if fl else None
    iguais = cad == ' | '.join(fal) if fl else None
    print(f"{n}: porta assente={p.get('assente')} escondida={p.get('escondidaS')} s esperou={p.get('esperouS')} s | "
          f"falhas={len(fal)} do Mestre={len(mes)} | passo {ex} | FALHA: {len(fal) if iguais else ('-' if cad is None else 'DIFERENTE')}"
          f"{' cadeias = as falhas do relatório, uma a uma' if iguais else ''}")
