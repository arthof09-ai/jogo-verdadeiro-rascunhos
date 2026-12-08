# Provas — Ordem F51 da sentença da F25 (23/11/2026, Claude conta 1, PC)

Duas provas da F25 que só existiam em testemunho passam a ter artefacto cometido. O relato está em
`ESTADO-FINAL-ORDEM-F51-MUTACAO-FERRAMENTA.md`, na raiz.

- `correr-mutacao-canario.sh <godot> <pasta-tmp>` repete a mutação do §3 da F25: põe `false and` em
  `nomes_relato.gd:59`, só na cópia de trabalho, corre o canário e repõe o ficheiro com `git checkout`. Escreve:
  - `mutacao.diff`: a mutação posta;
  - `teste-nomes-relato.mutacao.log`: o log da corrida, redigido pelo `redigir-nomes.mjs` (a saída crua traz os
    nomes verdadeiros de propósito e fica na pasta tmp);
  - `resumo.txt`: rc=1, 23 de 26, as 3 FALHA.
  - Desde a F68 (sentença da F51), o guião também afirma que o `mutacao.diff` tem exactamente uma linha mudada: uma
    «-» (a linha 59 como estava) e uma «+» (a mutação). As FALHA distintas contam-se com `sort -u`, e não com `uniq`,
    que só junta as repetidas seguidas. Neste log a troca é preventiva (F92): as duas cópias de uma FALHA saem
    seguidas, e o `uniq` também dá 3.
  - Desde a F91 (sentença da F66+F68), contam-se todas as linhas «-» e «+» do diff menos os cabeçalhos «--- » e
    «+++ ». Assim, uma linha só com «-» ou só com «+» também conta. A contagem tem de coincidir com o
    `git diff --numstat` («1 1»), que apanha a linha tirada que começa por «-- » e que a 1.ª conta confundiria com
    um cabeçalho.
- `reproduzir-redaccao-f25.sh <pasta-tmp>` prova que o `redigir-nomes.mjs` reproduz a redacção do §2 da F25. O
  resultado está em `reproducao-f25.log`: os 11 de 11 iguais byte a byte.

- `remendo-ci-testes.yml.patch` é o passo novo do job `cliente`: o auto-teste do `redigir-nomes.mjs` e a comparação da
  saída do canário com o registo limpo. Foi aplicado em `74f5fa9` (F65) e fica aqui como registo.

A ferramenta e o seu uso estão documentados em `provas/ordem-caixa-relato/README.md`, na secção da F51.

- `vigiar-registos-ponta.sh <pasta-tmp>` (Volta de Código 3, item 1; follow-up 1 da sentença da conferência da Volta
  de Código 1, 830, 2026-12-08): desde a F122 o `reproduzir-redaccao-f25.sh` compara com `081304e:<registo>` e fica
  congelado na história. Este guião vigia os 11 registos como estão na PONTA (`HEAD:<registo>`): cada um tem de ser
  ponto fixo da redacção (0 linhas redigidas, igual byte a byte ao seu redigido, saída 0 do `redigir-nomes.mjs`, sem
  suspeitos). O resultado está em `vigia-ponta.log` (ponta 132416b: 11 de 11 limpos). Prova negativa (feita numa
  worktree descartável, commit local nunca empurrado): com o registo cru de `081304e^` posto na ponta em
  `ordem-caixa-janela/nomes/teste-nomes-relato.log`, o guião deu DIFERE (1.ª linha diferente: 6; 4 linhas redigidas) e
  saiu com 1. Desde a Volta de Código 6 (item 1) a vigia corre no CI em cada push: job `vigia-registos` do
  `testes.yml`, com `fetch-depth: 0` (precisa do 081304e). O `vigia-ponta.log` fica como registo histórico.
  Desde o item 2 da mesma volta a lista não é congelada: é a união dos 11 do 081304e (mínimo; se um faltar, falha)
  com todos os ficheiros da árvore da ponta sob `provas/` cujo nome contém `teste-nomes-relato` ou `mutacoes` e
  acaba em `.log` (29 na ponta 3302168). Um registo novo no padrão entra sozinho. Prova positiva e negativa em
  `prova-vc6-item2.txt`.
  Volta de Código 9, item 1 (sentença 875): até aqui o padrão (`^provas/.*/[^/]*…`) exigia pelo menos uma subpasta
  e um ficheiro directo na raiz de `provas/` ficava de fora, ao contrário do que a frase acima prometia. O padrão
  passou a `^provas/(.*/)?[^/]*(teste-nomes-relato|mutacoes)[^/]*\.log$`: «sob `provas/`» quer dizer agora, de
  facto, na raiz de `provas/` OU em qualquer subpasta. O mínimo dos 11 continua imposto. As provas estão no guião
  cometido `provar-vigia-raiz.sh` (worktree descartável, commits locais nunca empurrados), que qualquer um re-corre:
  positiva (um registo limpo em `provas/teste-nomes-relato-vc9-raiz.log` entra na lista e dá «igual», rc=0; o
  padrão antigo não o via), negativa na raiz (o registo cru de `081304e^` no mesmo caminho dá DIFERE, rc=1; o
  padrão antigo deixava rc=0) e negativa do mínimo (`git rm` de um dos 11 dá FALTA, rc=1). A saída de cada corrida
  fica em `prova-vc9-item1.txt` (data, ponta empurrada, rc). O passo de CI que corre esta prova no job
  `vigia-registos` está em `remendo-ci-vc9-item1.yml.patch`: o token do PC não tem o âmbito `workflow` e o push com
  o `testes.yml` foi recusado; aplica-o quem tiver esse âmbito (`git apply`). Até lá, o job `vigia-registos` já corre
  em cada push o guião com o padrão novo.
- `vigia-ponta-negativa-vc3.log` (cometido na Volta de Código 6, item 3; sentença 880): o artefacto da prova negativa
  do item 1 da Volta de Código 3, copiado byte a byte da saída guardada no PC nessa volta (sha256 `492aecb3…2040`,
  5307 bytes, escrito em 2026-12-08 01:09 -03). O que prova: com o guião da VC3 (lista dos 11) numa ponta local
  `3ad0569` — commit de uma worktree descartável, nunca empurrado, já não existe — onde
  `provas/ordem-caixa-janela/nomes/teste-nomes-relato.log` foi trocado pelo registo cru de `081304e^`, a vigia deu
  DIFERE nesse registo (1.ª linha diferente: 6; 4 linhas redigidas, 8 nomes inteiros; saída da ferramenta 1) e
  «10 de 11» limpos, o que faz o guião sair com 1 (a saída rc=1 foi registada no ESTADO-FINAL da VC3, não no ficheiro).
  Os outros 10 registos deram igual byte a byte. O ficheiro só tem caminhos e contagens: passa pelo `redigir-nomes.mjs`
  com 0 redigidas e saída 0.

- Volta de Código 3, item 2 (follow-up 2 da sentença 830): o `integro()` do `correr-mutacao-canario.sh` exige a última
  linha completa (acaba em `\n`) e ancora a linha pedida à última linha (ERE inteira; no resumo, a linha
  «esperado (…): sim|nao»); o `mutacao.diff` passa também por `.tmp` + conferência + `mv`. As provas negativas
  foram feitas com um gancho de teste no guião (commit 5822334); a Volta de Código 6 (item 4, sentença 880) tirou-o
  da produção. Corrida real, 3 provas negativas e a prova da âncora em `prova-vc3-item2.txt`.

- Volta de Código 9, item 2 (sentença 875): a «corrida limpa verde» do canário da Volta de Código 6 era só
  testemunho (log byte-igual ao já cometido). Nesta volta o `correr-mutacao-canario.sh` correu de novo, com saída
  numa pasta nova, `vc9-canario/` (Godot 4.7.2 win64, PC do Pierre, conta 1): `resumo.txt` com a data
  (2026-12-08T17:39Z), a ponta empurrada (`a76a97b`) e o rc da corrida mutada (rc=1, 23 de 26, as 3 FALHA,
  «esperado: sim»), o `mutacao.diff` e o log redigido. `corrida.txt` regista o rc do guião (0), o sha256 do log novo
  (`975f87d7…`, igual byte a byte ao `teste-nomes-relato.mutacao.log` cometido) e a comparação do `mutacao.diff`
  (igual sem os CR). O job de CI `canario-mutacao` (corre o guião em cada push, compara o log sem os CR e sobe o
  artefacto `canario-mutacao`) está em `remendo-ci-vc9-item2.yml.patch`. Aplica-se depois do remendo do item 1
  (`git apply remendo-ci-vc9-item1.yml.patch remendo-ci-vc9-item2.yml.patch`) e precisa do âmbito `workflow`.

- Volta de Código 9, item 3 (sentença 875): receita para re-correr, a partir do repo, a prova negativa do artefacto
  `vigia-ponta-negativa-vc3.log` (sha256 `492aecb3…2040`): `bash provas/ordem-f51-mutacao/reproduzir-negativa-vc3.sh
  <pasta-tmp>`. Numa worktree descartável (commit local nunca empurrado) troca o
  `ordem-caixa-janela/nomes/teste-nomes-relato.log` pelo registo cru de `081304e^`, corre o guião da vigia como era
  na VC3 (`ca93181:provas/ordem-f51-mutacao/vigiar-registos-ponta.sh`, a lista dos 11) e compara a saída com o
  artefacto. Só a linha «ponta: …» muda (o sha do commit local); com ela posta em `3ad0569`, o sha256 da saída
  dá `492aecb3…2040`, o mesmo do artefacto. O rc do guião é **1**. O registo desse rc e da corrida desta volta está
  em `vigia-ponta-negativa-vc3.rc.txt`, ao lado do artefacto (que não muda: o sha256 é a sua identidade). O passo
  de CI que corre a receita no job `vigia-registos` está em `remendo-ci-vc9-item3.yml.patch` (aplica-se depois dos
  remendos dos itens 1 e 2).
