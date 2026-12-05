# uso: python -I recontar-suites.py <pasta suites> — conta por programa (regex nos logs) as verificações e o exit de cada suite
import os, re, sys
sys.stdout.reconfigure(encoding='utf-8')
d = sys.argv[1]
for f in sorted(os.listdir(d)):
    t = open(os.path.join(d, f), encoding='utf-8', errors='replace').read()
    ex = re.findall(r'^exit=(\d+)', t, re.M); head = t.split('\n')[0][-60:]
    m = re.findall(r'(\d+) de (\d+) verificações passaram', t) or re.findall(r'== (\d+) de (\d+) ==', t)
    p = re.findall(r'^ℹ pass (\d+)', t, re.M); fl = re.findall(r'^ℹ fail (\d+)', t, re.M)
    s = re.findall(r'(\d+) scripts, (\d+) falhas', t) or re.findall(r'(\d+) falha\(s\), (\d+) sem medida', t)
    r = f'{m[-1][0]}/{m[-1][1]}' if m else f'pass {p[-1]} / fail {fl[-1]}' if p else f'{s[-1]}' if s else '?'
    print(f'{f[:-4]:22} {r:18} exit={ex[-1] if ex else "?"}  {head}')
