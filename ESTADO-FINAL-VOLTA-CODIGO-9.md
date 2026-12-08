# ESTADO-FINAL — Volta de Código 9 (follow-ups da conferência da Volta 6, sentença 875)

Data: 2026-12-08. PC do Pierre (DESKTOP-335QQAS), conta 1. Sede `C:\Users\pierre\RPG_Local\volta-codigo-9\`.
Repo: clone fresco, ramo `fable/integracao-50` (a `main` não foi tocada). Ponta de partida `b0e68ab`.
Antes de cada push: `git fetch` + rebase. Commit + push a cada item.

## Resumo

| Item | Estado | Commits (todos empurrados) |
|---|---|---|
| 1. Padrão da vigia apanha a raiz de `provas/` | FEITO: padrão + README corrigidos; provas positiva e negativas num artefacto verificável; mínimo de 11 imposto | `8e3a865` (código), `a76a97b` (artefacto) |
| 2. Corrida verificável do canário | FEITO: artefacto novo com data, ponta e rc gerado nesta volta | `076c30c`, `d79e411` |
| 3. Receita da negativa da VC3 | FEITO: receita cometida, corrida a partir do repo, rc=1 registado ao lado do artefacto | `ea2303e` (receita), `3cc135e` (rc) |

**O que NÃO ficou feito: os passos de CI.** O push com `.github/workflows/testes.yml` foi recusado:
`refusing to allow an OAuth App to create or update workflow .github/workflows/testes.yml without workflow scope`.
O token deste PC (o do `gh`) só tem `gist`, `read:org` e `repo`. É o mesmo bloqueio de ordens anteriores
(F51, F97, CAIXA-JANELA-CI e outras). Fiz o mesmo que elas: as provas ficam como **artefactos verificáveis**
(data, ponta empurrada, rc), que é a 2.ª via que a regra nova aceita, e os passos de CI ficam como remendos
cometidos e testados (aplicam-se em sequência e o YAML resultante é válido):

    git apply provas/ordem-f51-mutacao/remendo-ci-vc9-item1.yml.patch \
              provas/ordem-f51-mutacao/remendo-ci-vc9-item2.yml.patch \
              provas/ordem-f51-mutacao/remendo-ci-vc9-item3.yml.patch

Quem aplica tem de ter uma credencial com o âmbito `workflow` (por exemplo, `gh auth refresh -h github.com -s workflow`
no PC). Fica para o coordenador decidir.

## Item 1 — o padrão da vigia apanha a raiz de `provas/`

- `provas/ordem-f51-mutacao/vigiar-registos-ponta.sh`: o padrão passa de `^provas/.*/[^/]*(teste-nomes-relato|mutacoes)[^/]*\.log$`
  (exigia subpasta) para `^provas/(.*/)?[^/]*(teste-nomes-relato|mutacoes)[^/]*\.log$`. O mínimo continua imposto
  (`[ "$nmin" = 11 ]`, e cada um dos 11 do `081304e` tem de existir na ponta).
- README (`provas/ordem-f51-mutacao/README.md`): a frase «sob `provas/`» corresponde agora ao que o padrão faz (na raiz
  ou em qualquer subpasta), com o histórico do buraco.
- Prova: `provar-vigia-raiz.sh` (worktree descartável, commits locais nunca empurrados). Artefacto: `prova-vc9-item1.txt`,
  2026-12-08T17:37:42Z, ponta `8e3a865`, rc=0:
  - 0. ponta como está: 29 registos, rc=0;
  - A. positiva: `provas/teste-nomes-relato-vc9-raiz.log` (limpo) → padrão novo: 30 registos, «igual», rc=0;
    padrão antigo: 29 registos, a raiz fica de fora (o buraco);
  - B. negativa na raiz: o mesmo caminho com o registo cru de `081304e^` → padrão novo: DIFERE, 29 de 30, **rc=1**;
    padrão antigo: rc=0, cego;
  - C. negativa do mínimo: `git rm` de um dos 11 → FALTA na ponta, 28 de 29, **rc=1**.
- O CI que já existe (job `vigia-registos`) corre o guião com o padrão novo em cada push. Testes dos rascunhos em `a76a97b`:
  run 48120847653, 11/11 jobs success; `vigia-registos`: «29 de 29», com o padrão novo na linha da lista.

## Item 2 — corrida verificável do canário

- Corri `correr-mutacao-canario.sh` (Godot 4.7.2 win64 console) com saída numa pasta nova, `provas/ordem-f51-mutacao/vc9-canario/`:
  - `resumo.txt`: 2026-12-08T17:39Z, base `a76a97b` (empurrada antes da corrida); mutada **rc=1**, 23 de 26, as 3 FALHA,
    0 erros de script, ficheiro reposto, diff de uma linha, «esperado: sim»;
  - `corrida.txt`: data, ponta, **rc do guião 0**, sha256 do log novo `975f87d7…9068`, igual byte a byte ao
    `teste-nomes-relato.mutacao.log` já cometido. O `mutacao.diff` é igual ao cometido sem os CR (sha256 sem CR `a8a11c2c…`);
  - `teste-nomes-relato.mutacao.log` (CRLF, bytes exactos; `d79e411` corrige o `076c30c`, onde o autocrlf o tinha
    normalizado para LF) e `mutacao.diff`.
- Job de CI `canario-mutacao` (Godot linux, corre o guião, compara o log sem os CR e sobe o artefacto): está em
  `remendo-ci-vc9-item2.yml.patch`. Não foi empurrado por falta do âmbito `workflow`.

## Item 3 — receita da negativa da VC3

- `provas/ordem-f51-mutacao/reproduzir-negativa-vc3.sh <pasta-tmp>` faz isto numa worktree descartável: troca
  `ordem-caixa-janela/nomes/teste-nomes-relato.log` pelo registo cru de `081304e^`, faz um commit local, corre o
  guião da VC3 (`ca93181:…/vigiar-registos-ponta.sh`, lista dos 11) e compara a saída com o artefacto
  `vigia-ponta-negativa-vc3.log`.
- Corrida a partir do repo na ponta `ea2303e` (2026-12-08T17:43:15Z): o guião deu DIFERE no registo trocado, 10 de 11
  e **rc=1**. A saída é igual ao artefacto, com 0 linhas diferentes fora a da ponta. Com a linha da ponta posta em
  `3ad0569`, o sha256 da saída dá `492aecb3…2040`, **o mesmo do artefacto**. A receita saiu com rc=0 (reproduzido).
- O rc=1 está registado em `vigia-ponta-negativa-vc3.rc.txt`, ao lado do artefacto. O artefacto em si não muda, porque o
  sha256 é a identidade dele. O README tem a receita e a explicação.
- O passo de CI que corre a receita está em `remendo-ci-vc9-item3.yml.patch`.

## CI

Na ponta `3cc135e` (último commit de código/provas da volta):
- **Testes dos rascunhos**, run 48121700975: **11/11 jobs success**. O job `vigia-registos` corre com o padrão novo
  (`^provas/(.*/)?…`): «30 de 30» limpos. Entre os 30 está o log novo do canário,
  `vc9-canario/teste-nomes-relato.mutacao.log` («igual byte a byte», 3834 bytes).
- **Sonda de privacidade**, run 48121700778: success.
- **Aparelhos (F2)**, run 48121701063: ainda em curso quando escrevi isto. É o workflow dos aparelhos e não toca nada desta volta.
- Antes: Testes em `a76a97b` (run 48120847653) 11/11 success, com a vigia «29 de 29» já no padrão novo.
- Os três passos/jobs novos (prova do item 1, job `canario-mutacao`, receita do item 3) não correm no CI enquanto os
  remendos não forem aplicados por alguém com o âmbito `workflow`.

## Notas

- Os artefactos só têm caminhos, contagens e rc. Todos passam pelo `redigir-nomes.mjs` com 0 redigidas e saída 0.
- O registo cru de `081304e^`, que tem nomes, só existiu dentro das worktrees descartáveis e da pasta tmp da sede.
  Ambas foram apagadas no fim.
- As listas da retoma (`MANIFESTO-SHA256.txt`/`depois.txt`) não cobrem `provas/`. Os commits da VC6 nesta pasta
  também não as tocaram, por isso não as sincronizei.
