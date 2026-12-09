"""VC13 — D-AUD-15: recontagem independente e quantificação da barra (±0,06 pp) para um d20 justo.

    python -I provas/vc13-dados/quantificar.py

Lê SÓ os seq-P.csv.gz e seq-R.csv.gz (sem a ferramenta, sem o motor, sem a sala):
 1. reconta as 20 faces de cada série a partir da coluna face_registada;
 2. reconfere, linha a linha, face_registada = 1 + floor(mulberry32(semente)()·20) com uma mulberry32 escrita aqui
    (algoritmo público) — a «sequência registada = simulada», refeita fora de Node;
 3. quantifica a barra: z de cada face, e, por Monte Carlo com semente publicada (random.Random(20261209), 20 000
    corridas multinomiais de N = 200 000 de um d20 justo), a probabilidade de TODAS as 20 faces ficarem dentro de
    ±0,06 pp, o número médio de faces fora e a probabilidade de o maior desvio ser ≥ o observado.
"""
import gzip, math, os, random, sys

sys.stdout.reconfigure(encoding="utf-8")

AQUI = os.path.dirname(os.path.abspath(__file__))
M32 = 0xFFFFFFFF


def imul(a, b):
    return (a * b) & M32


def face_simulada(s):
    a = (s + 0x6D2B79F5) & M32
    t = imul(a ^ (a >> 15), 1 | a)
    t = ((t + imul(t ^ (t >> 7), 61 | t)) & M32) ^ t
    return 1 + ((t ^ (t >> 14)) * 20) // 4294967296


def ler(chave):
    with gzip.open(os.path.join(AQUI, 'seq-%s.csv.gz' % chave), 'rt', encoding='utf-8') as f:
        cab = f.readline().strip()
        assert cab == 'indice,semente,face_registada,face_simulada', cab
        return [tuple(int(x) for x in l.split(',')) for l in f if l.strip()]


BARRA = 0.06
print('# VC13 — recontagem independente (Python) e quantificação da barra\n')
obs = {}
for chave in ('P', 'R'):
    linhas = ler(chave)
    n = len(linhas)
    cont = [0] * 21
    diverg = 0
    for i, s, f, fs in linhas:
        cont[f] += 1
        if f != face_simulada(s) or fs != f:
            diverg += 1
    sigma = math.sqrt(0.05 * 0.95 / n) * 100
    print('## Série %s: N = %d · registada ≠ mulberry32 (Python): %d\n' % (chave, n, diverg))
    print('| face | n | % | desvio (pp) | z | barra |')
    print('|---|---|---|---|---|---|')
    pior = 0
    fora = 0
    for k in range(1, 21):
        pct = 100 * cont[k] / n
        d = pct - 5
        pior = max(pior, abs(d))
        fora += abs(d) > BARRA
        print('| %d | %d | %.3f | %+.3f | %+.2f | %s |' % (k, cont[k], pct, d, d / sigma, 'dentro' if abs(d) <= BARRA else 'FORA'))
    qui = sum((cont[k] - n / 20) ** 2 / (n / 20) for k in range(1, 21))
    print('\nfaces fora: %d · maior desvio %.3f pp (%.2f σ) · χ² = %.2f (19 g.l.)\n' % (fora, pior, pior / sigma, qui))
    obs[chave] = (n, fora, pior)

# Monte Carlo: multinomial justa por binomiais condicionais.
N = 200000
R = 20000
rng = random.Random(20261209)
todas_dentro = 0
soma_fora = 0
dist_fora = [0] * 21
maior = []
for _ in range(R):
    resto, p_resto = N, 1.0
    fora = 0
    m = 0.0
    for k in range(20):
        if k == 19:
            c = resto
        else:
            c = rng.binomialvariate(resto, 0.05 / p_resto)
            resto -= c
            p_resto -= 0.05
        d = abs(100 * c / N - 5)
        fora += d > BARRA + 1e-12
        m = max(m, d)
    todas_dentro += fora == 0
    soma_fora += fora
    dist_fora[fora] += 1
    maior.append(m)
print('## A barra para um d20 JUSTO com N = %d (Monte Carlo, random.Random(20261209), %d corridas)\n' % (N, R))
print('- P(as 20 faces dentro de ±%.2f pp) = %.4f (%d/%d)' % (BARRA, todas_dentro / R, todas_dentro, R))
print('- faces fora por corrida: média %.2f; distribuição %s' % (soma_fora / R, {k: v for k, v in enumerate(dist_fora) if v}))
for chave, (n, fora, pior) in obs.items():
    p_fora = sum(v for k, v in enumerate(dist_fora) if k >= fora) / R
    p_pior = sum(1 for x in maior if x >= pior - 1e-12) / R
    print('- série %s: %d faces fora → P(≥ %d fora | justo) = %.3f; maior desvio %.3f pp → P(maior ≥ isso | justo) = %.3f'
          % (chave, fora, fora, p_fora, pior, p_pior))
