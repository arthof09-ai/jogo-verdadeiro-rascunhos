# ESTADO-FINAL — Plano 2, F4 §3: follow-ups da conferência (PC do Pierre, conta 1)

**Estado: FEITA.** Linha `fable/integracao-50`, clone fresco nesta sede. Ponta de código `c0c75e6`: CI **Testes dos
rascunhos** run `48097734557` **success, 11/11 jobs**; **Sonda de privacidade** run `48097734472` **success**.
A `main` está intacta em `2383737` (a mesma antes e depois). Nada no G:, nada no ecrã.

## Commits (base `d2e7091`)

| SHA | O quê |
|---|---|
| `ba060cc` | fronteiras exactas (item 3), `TECTO_SANIDADE_FACE` + ponte schema↔código (item 5), semântica registada (item 4), errata e adenda de fecho no ESTADO-FINAL da F4 §3 (itens 1 e 2) |
| `c0c75e6` | listas da retoma sincronizadas (`actualizar-listas`: 1 novo — `servidor/testes/tecto-faces-schema.test.mjs` —, 0 tirados) |
| (seguinte) | provas: `provas/ordem-plano2-f4-followups/` (LEIA-ME, logs com os caminhos do PC ocultados) e cópia deste ficheiro |

## Item 1 — Errata do «12/12 jobs»

Secção `## Errata (2026-12-08)` acrescentada no fim de `provas/ordem-plano2-f4-dados/ESTADO-FINAL-PLANO2-F4-DADOS.md`.
As linhas originais («12/12 jobs», duas vezes) **não foram apagadas nem reescritas**; a errata diz: são **11/11**.
Recontado nesta ordem pela API: `gh run view 48090703956 --json jobs` → 11 jobs, `success` ×11.

## Item 2 — Reconciliação sede ↔ repo

A linha `- 2026-12-08 12:22: push de fecho d2e7091 — Testes 48091954739 success, Sonda 48091954668 success.` entra na
mesma errata como adenda de fecho, com a data; conferida **byte a byte** contra a cópia da sede (`cmp`: idêntica).
Recontado pela API: `48091954739` (Testes) e `48091954668` (Sonda), ambos `success` na ponta `d2e7091…`.

| Cópia | Tamanho | SHA |
|---|---|---|
| sede antiga, `plano2-f4-dados-1\ESTADO-FINAL-PLANO2-F4-DADOS.md` (não mexida) | **4.183 B** | sha256 `49f8b37c…56d8a4` |
| repo em `d2e7091` (antes) | **4.082 B** | commit `d2e7091`, blob `83f2815`, sha256 `4004803f…e056eb` |
| repo em `ba060cc` (depois: original + errata + a linha) | **5.062 B** | commit `ba060cc`, blob `8ec2b87`, sha256 `d955d793…69eb94` |

O repo contém agora tudo o que a sede tinha (a única linha em falta entrou palavra a palavra) e mais a errata.

## Item 3 — Fronteiras exactas (o que os testes encontraram; nada «corrigido»)

`rascunhos/servidor/testes/dados-fisicos.test.mjs`, bloco «fronteiras»: 6 testes novos (bateria: 10 → 16).

| Caso | Encontrado |
|---|---|
| face 1.000.000 (e −1.000.000, e na 2.ª posição) | a forma **passa**; o intervalo recusa (`acao_invalida`) **COM registo** (RECUSADA na consulta, `recusa` ao Mestre, a jogadora não vê o detalhe) |
| face 1.000.001 (e −1.000.001, e na 2.ª posição) | a **forma** recusa: `formato` por `rejeicaoNaoGravada` — **SEM registo** (a consulta não diz RECUSADA; o Mestre não recebe `recusa`); a vez não se gasta |
| 10 faces | a forma **passa** (técnica `1d20`+`9d6`: cartão ao Mestre; chicote `1d20`/`1d6`: o intervalo recusa com registo, «faces a mais: 10») |
| 11 faces | a **forma** recusa (`formato`, sem registo), mesmo quando cabem nos dados (1 + d100 + 9d6) |
| `2d6` com a 2.ª face fora (7; e 0) | recusa **registada** (`acao_invalida`, posição 2 = 2.º d6 do ataque em todas as leituras) |
| «posição 2» / d100 (ataque `1d20`) | aceita até 100 mesmo depois de um 17 (leitura d100 possível); 101 recusa com registo; o detalhe diz `1..6 (posição 2)` (a primeira leitura), não `1..100` |

## Item 4 — Semântica registada (decisão estrita NÃO tomada)

Registada em comentário junto a `conferirFacesFisicas` (`dados-fisicos.js`) e no LEIA-ME das provas: recusa só quando a
face está fora **em todas as leituras** do motor — mais permissiva do que a letra «validada contra a expressão».
**A decisão estrita é [DECISÃO DO MESTRE]; a semântica não foi mudada.**

## Item 5 — O tecto exercitado no job `protocolo`

O schema (`comum.schema.json`, `dadosFisicos.faces.items`, ±1.000.000) **não é aplicado em runtime**; a ponte é o teste
`rascunhos/servidor/testes/tecto-faces-schema.test.mjs`: confere o `minimum`/`maximum` do schema contra
`TECTO_SANIDADE_FACE` (agora exportado de `dados-fisicos.js` e usado em `sala.js`, em vez do literal) **e** contra a sala
(no tecto a forma passa; um passo acima, `formato`).

- **Onde corre:** no job `protocolo`, passo «Recolher o tráfego dos testes do servidor», que corre
  `servidor/testes/*.test.mjs` sem `--permission` em cada push. CI `48097734557`, job `protocolo`: 490 testes, **490
  passam, 0 saltados** (os 3 do tecto ✔). No job `servidor` (leitura limitada a `rascunhos/servidor/*`) os 2 do schema
  saltam com o motivo escrito (476 passam, 14 saltados, 0 falhas); um terceiro teste **falha** se saltarem com
  `GITHUB_JOB=protocolo` (provado no PC: `logs/tecto-faces.log`).
- **Desvio declarado:** a ordem sugeria um passo no `testes.yml`; o push com o workflow mexido foi **recusado** pelo
  GitHub (o token do PC não tem a permissão `workflow`). O `testes.yml` ficou **intocado** e o teste vive onde a suite o
  corre sempre (a alternativa que a ordem admite).
- **Mutação** (`logs/mutacao-tecto.log`): schema max → 999.999: 2 falham; constante → 2.000.000: 2 falham; `sala.js`
  volta a `<= 100`: 1 falha; repostos: 3/3 passam.

## Item 6 — Prática de fecho (duas coisas distintas)

A **«Sonda de privacidade»** é a varredura de texto do repo: run `48097734472`, **success**, na ponta `c0c75e6`.

A **«privacidade do porquê»** é a cobertura dos testes do servidor: nos testes de recusa registada desta ordem, o
detalhe `DADOS_FISICOS_…` vai só ao Mestre e a jogadora não o vê — coberta na suite do servidor (job `servidor` e job
`protocolo` do run `48097734557`, 0 falhas).

## Números do PC (recontáveis em `provas/ordem-plano2-f4-followups/logs/`)

| Medição | Resultado |
|---|---|
| `dados-fisicos.test.mjs` | 16/16 |
| suite do servidor (sem `--permission`, `GITHUB_JOB=protocolo`) | 490: 489 passam, 1 falha — a fixture do ecrã do Mestre, só `\r\n` do clone com `core.autocrlf=true`; falha igual na ponta `d2e7091` sem as mudanças. No CI: 0 falhas |
| `conferir-schemas.py` sobre o tráfego | saída 0; as faces ±1.000.001 e as 11 faces aparecem como recusadas pelo schema, as ±1.000.000 não |
| `actualizar-listas.py` | depois.txt 488, MANIFESTO 531 (1 novo, 0 tirados) |

O CI do push de provas (o commit seguinte a `c0c75e6`) fica registado só na cópia da sede, em «Fecho», porque não pode
estar no commit que descreve — declarado aqui para não repetir a divergência do item 2.

A conferência é do coordenador.
