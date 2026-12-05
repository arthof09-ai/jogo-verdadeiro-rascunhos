# uso (na raiz do repo): python -I procura.py <commit base> — procura «txcga», «C:\Users» e «/c/Users» nos ficheiros
# seguidos (índice incluído) e compara com o commit base: ocorrências agora, no base e as linhas novas.
import subprocess, sys, re
sys.stdout.reconfigure(encoding='utf-8')
B = chr(92)
rx = re.compile('txcga|[Cc]:' + B*2 + '+[Uu]sers|/[c]/[Uu]sers|[Cc]:/+[Uu]sers')
def linhas(ref):
    out = set()
    if ref:
        fs = subprocess.run(['git', 'ls-tree', '-r', '--name-only', ref], capture_output=True, text=True, encoding='utf-8').stdout.split('\n')
        get = lambda f: subprocess.run(['git', 'show', f'{ref}:{f}'], capture_output=True).stdout
    else:
        fs = subprocess.run(['git', 'ls-files'], capture_output=True, text=True, encoding='utf-8').stdout.split('\n')
        get = lambda f: subprocess.run(['git', 'show', f':{f}'], capture_output=True).stdout
    for f in filter(None, fs):
        if f.endswith(('.png', '.jpg', '.webp', '.pck', '.wasm', '.glb', '.mp4', '.ogv', '.avi')): continue
        t = get(f).decode('utf-8', 'replace')
        if not rx.search(t): continue
        for l in t.split('\n'):
            if rx.search(l): out.add((f, l.strip()))
    return out
base, agora = linhas(sys.argv[1]), linhas(None)
novas = sorted(agora - base)
print(f'ocorrências (linhas distintas) agora: {len(agora)}; no {sys.argv[1][:12]}: {len(base)}; novas: {len(novas)}; saíram: {len(base - agora)}')
for f, l in novas: print('  NOVA', f)
