# provas/vc7-errata — arquivo da Volta de Código 4 (VC10, item 5)

Data: 2026-12-09. Para a bancada poder conferir o item 3 da Volta 7 sem depender do PC onde a Volta 4 correu.
Os três ficheiros vieram das sedes da Volta 4 e da Volta 2 nesse PC. Os SHA-256 foram calculados nas cópias, aqui.

| Ficheiro | Origem (sede) | Bytes da cópia | SHA-256 da cópia | Igual ao original? |
| --- | --- | --- | --- | --- |
| `ERRATA-ESTADO-FINAL-VOLTA-CODIGO-2.md` | sede da Volta 2 | 1588 | `453730d30a58cd5c21430b8c7fda86c84efa4bbf8dbc47c03ac5c53516a6fd5f` | **Sim, byte a byte.** Bate no `453730d3…` registado no item 1B da VC4. |
| `ESTADO-FINAL-VOLTA-CODIGO-4.md` | sede da Volta 4 | 8538 | `14f3ff57292f019224ed29bc55a7bac1f8371f2d8e1e7c69cec84ed14b4bf7d6` | **Não: uma troca, abaixo.** O original tem 8533 B e SHA-256 `92ec805f29f721ec8f9c208252cfab2db45712a11c45332527db3b05a1369568`. |

## A única troca no ESTADO-FINAL da Volta 4
Na linha 2, o nome da máquina (8 caracteres, logo a seguir a `PC: `) passou a `PC do cunhado`. É o mesmo critério do
expurgo da VC9 (`3323a4c`): o nome da máquina não entra em ficheiros novos do repo. Não mudou mais nada: as outras
linhas são iguais byte a byte, e a diferença de +5 B vem só desta troca (13 − 8). Quem tiver o nome da máquina pode
desfazer a troca na linha 2 e voltar a obter `92ec805f…69568`.

Os caminhos `D:\…` das linhas 21 e 53 ficaram como estavam. Não são da forma que a Sonda procura e já aparecem
noutros ficheiros do ramo.

## A errata da Volta 4 (antes «O que não está aqui»)
Esta secção dizia que a `ERRATA-ESTADO-FINAL-VOLTA-CODIGO-4.md` da sede da Volta 4 não tinha sido copiada. Já não é
assim: a errata foi arquivada nesta pasta, ao lado do ESTADO-FINAL, no commit `a5dd30a` (FU-1 da conferência 915),
byte a byte. Corrige uma frase da secção «Item 1B — Errata» do ESTADO-FINAL acima: a errata da Volta 2 foi escrita
**14 s depois** do commit do F137, não antes.

| Ficheiro | Origem (sede) | Bytes da cópia | SHA-256 da cópia | Igual ao original? |
| --- | --- | --- | --- | --- |
| `ERRATA-ESTADO-FINAL-VOLTA-CODIGO-4.md` | sede da Volta 4 | 1054 | `6b2ad754110bf543e5e19bf7133f2fbf6719a2fda32a0f30654dc731e51362e3` | **Não: uma troca, abaixo.** O original da sede tem 1049 B e SHA-256 `1fd48216737598b64b924544be90d5a73243e71ae84328a9db80211ce4833b8a` (é o que `a5dd30a` cometeu). |

### A única troca na errata da Volta 4 (VC7 LEIA-ME, FU-1 da conferência 915)
Na linha 2, o nome da máquina (8 caracteres, entre `(item 3), ` e `, conta 1`) passou a `PC do cunhado`. É o mesmo
critério do expurgo da VC9 (`3323a4c`): o nome da máquina não entra em ficheiros novos do repo. É também o mesmo
procedimento do ESTADO-FINAL da Volta 4 acima (`78a692b`). Não mudou mais nada: as outras linhas são iguais byte a
byte, e a diferença de +5 B vem só desta troca (13 − 8). Quem tiver o nome da máquina pode desfazer a troca na linha 2
e voltar a obter `1fd48216…3b8a` (verificado antes do commit).

O original continua no histórico do ramo, no commit `a5dd30a`. Esta troca só limpa a ponta.
