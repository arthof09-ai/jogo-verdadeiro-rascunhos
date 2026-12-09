# VC13 — D-AUD-15: as faces do d20 do ataque, cada semente pela sala inteira

- motor: VLAB oficial SHA-256 `a91c021cda11df675c78c63277e6f2679faa79c716c7ba104373198689993261` (o motores.mjs embrulhado: `751c332c35bb3ae9fc7618d05e2c7effe2b761bf7986a557fb06c64ef5df18e2`)
- sala.js SHA-256 `84d0b52c1f703108497a1ebdb2f13bf6960f671f6eeadad7460f64657db14a19`
- node v26.13.0 · win32 · início 2026-12-09T14:44:36.229Z
- N = 200000 sementes por série; barra ±0.06 pp em torno de 5 %

## (A) As 6 sementes do journal da auditoria, pela sala inteira

| seq | semente | faces no journal da auditoria | faces no journal desta corrida | recibo igual | simulada (mulberry32) |
|---|---|---|---|---|---|
| 30 | 2599056525 | [10] | [10] | sim | 10 |
| 45 | 1430019558 | [18] | [18] | sim | 18 |
| 56 | 1985287769 | [18] | [18] | sim | 18 |
| 67 | 1655933658 | [18] | [18] | sim | 18 |
| 78 | 2212477532 | [18] | [18] | sim | 18 |
| 89 | 3445070651 | [19] | [19] | sim | 19 |

**Auditoria: 6/6 iguais** (faces e recibo do journal da auditoria = desta corrida = simulação).

## (B) Distribuição das faces, N = 200000 ataques por série, cada um pela sala inteira

| face | P: n · % · desvio (pp) · barra | R: n · % · desvio (pp) · barra |
|---|---|---|
| 1 | 9874 · 4.937 % · -0.063 · **FORA** | 10003 · 5.002 % · +0.002 · dentro |
| 2 | 9874 · 4.937 % · -0.063 · **FORA** | 9947 · 4.973 % · -0.027 · dentro |
| 3 | 10015 · 5.008 % · +0.008 · dentro | 10075 · 5.037 % · +0.037 · dentro |
| 4 | 10067 · 5.034 % · +0.034 · dentro | 9957 · 4.979 % · -0.021 · dentro |
| 5 | 9971 · 4.986 % · -0.014 · dentro | 10006 · 5.003 % · +0.003 · dentro |
| 6 | 10133 · 5.066 % · +0.066 · **FORA** | 9830 · 4.915 % · -0.085 · **FORA** |
| 7 | 10049 · 5.024 % · +0.024 · dentro | 10033 · 5.016 % · +0.016 · dentro |
| 8 | 9964 · 4.982 % · -0.018 · dentro | 10051 · 5.026 % · +0.026 · dentro |
| 9 | 10024 · 5.012 % · +0.012 · dentro | 10037 · 5.019 % · +0.019 · dentro |
| 10 | 10029 · 5.014 % · +0.014 · dentro | 10004 · 5.002 % · +0.002 · dentro |
| 11 | 10082 · 5.041 % · +0.041 · dentro | 10001 · 5.000 % · +0.000 · dentro |
| 12 | 10059 · 5.029 % · +0.029 · dentro | 9940 · 4.970 % · -0.030 · dentro |
| 13 | 9990 · 4.995 % · -0.005 · dentro | 10090 · 5.045 % · +0.045 · dentro |
| 14 | 9754 · 4.877 % · -0.123 · **FORA** | 9894 · 4.947 % · -0.053 · dentro |
| 15 | 10019 · 5.010 % · +0.010 · dentro | 9937 · 4.968 % · -0.032 · dentro |
| 16 | 10002 · 5.001 % · +0.001 · dentro | 10278 · 5.139 % · +0.139 · **FORA** |
| 17 | 10022 · 5.011 % · +0.011 · dentro | 9971 · 4.986 % · -0.014 · dentro |
| 18 | 10081 · 5.040 % · +0.040 · dentro | 9968 · 4.984 % · -0.016 · dentro |
| 19 | 10080 · 5.040 % · +0.040 · dentro | 9983 · 4.992 % · -0.008 · dentro |
| 20 | 9911 · 4.955 % · -0.045 · dentro | 9995 · 4.997 % · -0.003 · dentro |

- **P — sementes do CSPRNG do servidor (rngNode):** 200000 ataques em 944 s. Faces entre 4.877 % e 5.066 %; maior desvio **0.123 pp** (4 faces fora da barra). χ² = 15.27 (19 g.l.), p = 0.706. Pares seguidos: χ² = 444.1 (399 g.l.), p = 0.059. Registo ≠ simulação: **0** de 200000. Sequência: `seq-P.csv.gz` (SHA-256 do CSV: `c33caf2693b96bcab0bb942277cbb0f716c824a8951b009ddc9fed3547f86a94`).
- **R — sementes 1..N (repetível):** 200000 ataques em 846 s. Faces entre 4.915 % e 5.139 %; maior desvio **0.139 pp** (2 faces fora da barra). χ² = 15.07 (19 g.l.), p = 0.718. Pares seguidos: χ² = 423.9 (399 g.l.), p = 0.187. Registo ≠ simulação: **0** de 200000. Sequência: `seq-R.csv.gz` (SHA-256 do CSV: `51a8663d3a7b459bda1c98aac988b7608a88c631deb374709f2f76e4208818be`).
- σ esperado por face com N = 200000: 0.0487 pp; a barra ±0.06 pp = 1.23 σ.
- fim 2026-12-09T15:14:26.646Z

**Barra por face: há faces FORA (ver tabela) · Registo = simulação: SIM, em todos os ataques.**
