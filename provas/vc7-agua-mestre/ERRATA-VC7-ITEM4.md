# ERRATA — VC7 item 4 (a água no ecrã do Mestre): o ruído bruto é 7617 px, não 6503 px

Data: 2026-12-08. Volta de Código 10, item 2 (follow-up da conferência da Volta 7). Ficheiro novo: o ESTADO-FINAL da
Volta 7 e o `LEIA-ME.md` desta pasta **não foram editados**.

## O erro

O ESTADO-FINAL da Volta 7 (segundo a conferência) e este `LEIA-ME.md` (linha 14) dizem:

> Sem filtro, entre duas capturas seguidas mudam **6503 px** no tabuleiro: é a água, que anda com `TIME`.

## O que os artefactos cometidos dizem

Os dois artefactos da corrida cometida (`a0b1f65`) dão **7617 px**:

- `contagens.txt`, linha 4: `# ruído bruto no tabuleiro (duas capturas seguidas, sem filtro): 7617 px — é a água a andar (TIME)`
- `agua_mestre.janela-1280x720.log`, linha 21: a mesma linha, 7617 px.

Nenhum ficheiro cometido tem 6503. Daqui não se consegue conferir de onde veio esse número. Quem o conferir não deve
tratá-lo como medida.

## Correcção

Onde se lê **6503 px**, leia-se **7617 px** (ruído bruto no tabuleiro, duas capturas seguidas, sem filtro, na corrida
cometida em `a0b1f65`).

O que muda: só o número do ruído **bruto**. O que a VC7 concluiu não muda:
- o **ruído na zona de cada figura** continua a 0 px (com o filtro dos píxeis estáveis), nas três figuras;
- as contagens corpo / anel + nome / figura inteira não mudam (1676 | 3618 | 5277; 3872 | 3913 | 7786; 108 | 2033 | 2143).

O ruído bruto só serve para mostrar que a água anda e que o filtro é preciso. Nenhuma verificação do guião depende dele.
