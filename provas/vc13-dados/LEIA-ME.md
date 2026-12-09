# VC13 — D-AUD-15: a corrida grande dos dados (Plano 2, F1 ponto 6)

Corrida de 9/12/2026 sobre `fable/integracao-50` @ `8ebd492`, motor VLAB oficial SHA-256 `a91c021c…89993261`
(o mesmo da auditoria e da ORDEM-PLANO-2-F1). Nenhum código do motor, da sala ou do servidor foi tocado: só provas.

## Método — o caminho real, para TODAS as sementes

A ferramenta anterior (`provas/ordem-plano-2-f1/ferramentas/dados-justos.mjs`) passava pela sala só as 6 sementes da
auditoria e media a distribuição chamando o `Vlab.resolverAtaque` directamente. Aqui, **cada uma** das 400 006
sementes faz o percurso inteiro de uma batalha:

`montarMesa` (= `criarSala` do servidor, motor real embrulhado por `rascunhos/servidor/motores/embrulhar.mjs`,
fichas de teste) → entrar → iniciar o combate → `ROOM_INTENT atacar` (heroína, chicote `1d20+4`, contra o orc) →
sala → `Vlab.resolverAtaque` → evento `ataque` **no journal da sala** (`sala.depuracao.eventos()`).

A face contada é `soMestre.faces[0]` do evento lido do journal, ou seja, o registo. A sala tira a semente do
`rngSemente` injectado. Na série P é o mesmo gerador do servidor de produção (`rngNode`, `crypto.getRandomValues`,
`adaptadores/node/servidor-ws.js`); na série R são as sementes 1..N.

**Registo = simulação**, conferido em cada ataque:
- a `soMestre.semente` é a semente dada à sala;
- `dados.faces` (público) é igual a `soMestre.faces`;
- o recibo traz a face;
- a face registada é igual a `1 + ⌊mulberry32(semente)()·20⌋`, a simulação sem motor.

A conferência faz-se duas vezes: em Node, na corrida, e outra vez em Python a partir só dos CSV (`quantificar.py`).

## Ficheiros

| Ficheiro | O quê |
|---|---|
| `dados-vc13.mjs` | A ferramenta. `node provas/vc13-dados/dados-vc13.mjs --motor=<motores.mjs> --n=200000 --saida=provas/vc13-dados` (≈ 30 min). |
| `relatorio.md` | A saída da ferramenta: as 6 sementes da auditoria, a tabela das 20 faces × 2 séries, χ², pares, divergências. |
| `resultado.json` | O mesmo, em dados. |
| `seq-P.csv.gz`, `seq-R.csv.gz` | A sequência completa de cada série: `indice,semente,face_registada,face_simulada` (200 000 linhas). SHA-256 do CSV descomprimido: P `c33caf26…47f86a94`, R `51a8663d…4208818be`. A série P é a única forma de refazer a conta do CSPRNG. |
| `quantificar.py`, `quantificar.txt` | Recontagem independente (Python, só stdlib, só os CSV) + Monte Carlo com semente publicada (`random.Random(20261209)`) do que a barra ±0,06 pp dá a um d20 justo com N = 200 000. `python -I provas/vc13-dados/quantificar.py` (≈ 1 s). |
| `progresso-200k.txt` | O progresso da corrida (stderr). |

## Resultado (o veredicto está no ESTADO-FINAL-VOLTA-CODIGO-13 da sede)

- As 6 sementes da auditoria: 6/6 (faces 10, 18, 18, 18, 18, 19), com o recibo igual ao do journal da auditoria.
- Registo ≠ simulação: **0 em 200 000** (P) e **0 em 200 000** (R), em Node e em Python.
- Barra ±0,06 pp: **FORA em 4 faces na série P** (1, 2, 6, 14; a pior é a 14, −0,123 pp) e **em 2 faces na série R**
  (6, 16; a pior é a 16, +0,139 pp). χ² p = 0,706 (P) e 0,718 (R).
- Para um d20 justo com N = 200 000, a barra é 1,23 σ: as 20 faces caem todas dentro em **0,85 %** das corridas, e a
  média é de 4,33 faces fora (`quantificar.txt`).
