# ADITAMENTO à ERRATA-VC7-ITEM4.md — o 6503 vive no LEIA-ME original; o 7617 está nos artefactos

Data: 2026-12-08. Follow-up 2 da conferência da Volta de Código 10 (item 1 dos follow-ups). Ficheiro novo. Não editei
a `ERRATA-VC7-ITEM4.md` (cometida em `9b97cf8`), nem o `LEIA-ME.md` original, nem nenhum artefacto da VC7.

## A frase errada

A `ERRATA-VC7-ITEM4.md`, na linha 19, diz:

> Nenhum ficheiro cometido tem 6503.

**A frase é falsa.** A própria errata contradiz-se: na linha 8 cita o `LEIA-ME.md` desta pasta, linha 14, com o 6503.

## A verdade completa

**Onde vive o 6503.** Está em `provas/vc7-agua-mestre/LEIA-ME.md`, **linha 14**, o LEIA-ME original da VC7 item 4:

> Sem filtro, entre duas capturas seguidas mudam 6503 px no tabuleiro: é a água, que anda com `TIME`.

O ficheiro foi cometido em `a0b1f65` (VC7 item 4, 2026-12-08 05:49 −03:00) e continua intacto, como devia: o único
commit que o toca é esse (`git log -- provas/vc7-agua-mestre/LEIA-ME.md`). `git blame -L14,14` também dá `a0b1f65`.
Fiz `git grep -nwI 6503` na ponta `8ecf951`. Fora deste aditamento, o número aparece como palavra inteira em dois
ficheiros:
- `provas/vc7-agua-mestre/LEIA-ME.md:14`, que é a origem do número;
- `provas/vc7-agua-mestre/ERRATA-VC7-ITEM4.md`, nas linhas 1, 10, 19 e 24. Aqui o número só aparece como citação do
  erro, não como medida.

Nenhum artefacto de medida (log ou contagens) tem 6503.

**Onde está provado o 7617.** Está em dois artefactos cometidos **no mesmo commit `a0b1f65`** que o LEIA-ME:
- `provas/vc7-agua-mestre/contagens.txt`, linha 4:
  `# ruído bruto no tabuleiro (duas capturas seguidas, sem filtro): 7617 px — é a água a andar (TIME)`
- `provas/vc7-agua-mestre/agua_mestre.janela-1280x720.log`, linha 21: a mesma linha, com 7617 px.

No `a0b1f65`, portanto, o texto (LEIA-ME, 6503) e a corrida (contagens e log, 7617) já não batiam. Com o que está
cometido não se consegue saber de onde veio o 6503: pode ser de uma corrida anterior que não foi cometida, ou de um erro
de cópia. Por isso não é uma medida conferível.

## Correcção

Na `ERRATA-VC7-ITEM4.md`, linha 19, onde se lê «Nenhum ficheiro cometido tem 6503.», deve ler-se:

> O 6503 só existe no `LEIA-ME.md` original da VC7 (linha 14, `a0b1f65`), que é o texto corrigido por esta errata.
> Nenhum artefacto de medida cometido o tem. O número das provas é 7617 px (`contagens.txt:4` e
> `agua_mestre.janela-1280x720.log:21`, do mesmo commit `a0b1f65`).

O resto da errata mantém-se: a correcção 6503 → 7617 vale, o ruído na zona de cada figura continua a 0 px e as
contagens não mudam.

## Como conferir

```
git grep -nwI 6503                                   # LEIA-ME.md:14, as citações na ERRATA e este aditamento
git grep -nwI 7617 -- provas/vc7-agua-mestre         # contagens.txt:4 e o .log:21 (mais as citações)
git log --format='%h %ad %s' --date=iso -- provas/vc7-agua-mestre/LEIA-ME.md provas/vc7-agua-mestre/contagens.txt provas/vc7-agua-mestre/agua_mestre.janela-1280x720.log
git blame -L14,14 provas/vc7-agua-mestre/LEIA-ME.md  # a0b1f65
```
