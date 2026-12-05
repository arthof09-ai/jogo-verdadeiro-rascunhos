# ORDEM — FU-1 FECHO DA VOLTA 7 (commit das provas + papel)

*(Cópia redigida de `ORDEM-FECHO-VOLTA7.md`: os caminhos do PC passam a `<clone>`; o original fica fora do repositório.)*

Sede: `<clone>\provas\ordem-ecra-mestre-fu1-volta7\` (trabalhas dentro do clone `<clone>`)
Origem: a conferência da volta 7, **NÃO APROVADO 928, 1 FALHA** (sentença do coordenador). O trabalho passou todo — a porta está curada, a Sonda verde, a guarda 6/6 + mutado 7/7, suites 855/855. **A FALHA é só esta: a entrega não está fechada no repo.** Na ponta `217549c`, a pasta da volta 7 tem 2 ficheiros; as provas e o ESTADO-FINAL estão só neste clone, por commitar (`git status` com 153 linhas: 92 staged, 60 untracked, 1 modificado). **Não se refaz corrida nenhuma.**

## O trabalho (follow-ups 1 e 2 da sentença, na íntegra)

1. **Commit + push das provas:** commita e empurra os 92 ficheiros staged + o `ESTADO.md` + o `ESTADO-FINAL-FU1-VOLTA7.md`, em commit(s) **separados do código** (só provas e papel da volta 7). No fim: `git status` com **0 linhas** nos caminhos da volta 7 e a árvore da ponta nova com a pasta completa (provas, suites, ferramentas, ESTADO-FINAL).
2. **§6 no ESTADO-FINAL** (errata datada ou secção nova assinada, sem apagar o que lá está): a contagem final da Sonda — **347 no total / 347 na base de 348 / 0 novas** — e o run da Sonda da ponta `217549c`: **47381871241 (success)**; depois do push, acrescenta o run da Sonda da ponta nova, com número e estado.
3. **Corrigir as linhas das esperas** onde o ESTADO-FINAL as cita: os valores certos são **422/448/655**, mais a espera de **800 ms na linha 425** que faltava na lista.

## Critério de fecho

- A ponta nova do ramo `fable/integracao-50` tem a pasta da volta 7 completa (verificável por API).
- CI da ponta nova: **0 check-runs em falha** e a Sonda **success**.
- `git status` limpo nos caminhos da volta 7.
- `ESTADO-FINAL-FU1-VOLTA7.md` com o §6 e as linhas corrigidas, empurrado.

Cumprido isto, o coordenador re-verifica a ponta nova e a volta 7 fecha **sem nova conferência completa**. Escreve o fecho no ESTADO.md da sede (partes ≤ ~8.000 B, leitura da cauda) e regista os SHAs completos (64 hex) de tudo o que empurrares.
