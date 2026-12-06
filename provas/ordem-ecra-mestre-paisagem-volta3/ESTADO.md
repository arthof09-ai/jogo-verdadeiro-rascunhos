# ESTADO — CORRECÇÃO DO ECRÃ DO MESTRE: PAISAGEM VOLTA 3 (papel) — FEITA

**Ordem:** `ORDEM.md` (esta pasta). Follow-up 1 da sentença da volta 2 (995/1000): corrigir a frase das ll.78–81
do `ESTADO-FINAL-PAISAGEM.md`, pôr a nota da porta HTML no `ESTADO.md` e apertar «27 corridas com log».

## Base e história da volta

- A 1.ª sessão (30/11, ~09:55) partiu da ponta de então, `a0741af`. Fez o trabalho, deu commit e push em
  **`145ed9b`** (09:57) e ficou sem quota antes de escrever este ESTADO
  (`corrida-paisagem-volta3-antes-retoma-1140.log` e `…-1400.log` têm só a mensagem do limite).
- Esta sessão (03/12, ~14:08) partiu de `git rev-parse HEAD` = **`254ac38`**, a ponta do ramo, já com a volta 6 da FU-1
  por cima de `145ed9b`. `git ls-remote` dá a mesma ponta. Não mexi no trabalho da FU-1: este commit só junta este ficheiro.

## O que `145ed9b` mudou (só os dois documentos)

`git show --stat 145ed9b`: `provas/ordem-ecra-mestre-paisagem/ESTADO-FINAL-PAISAGEM.md` (+7 −3) e
`provas/ordem-ecra-mestre-paisagem/ESTADO.md` (+7 −1). Nada mais. `git diff 145ed9b 254ac38 -- provas/ordem-ecra-mestre-paisagem`
sai vazio, por isso os dois documentos continuam como `145ed9b` os deixou.

1. **ESTADO-FINAL, a frase da transitória** (agora ll.79–83): já não diz que os três chumbos dos Aparelhos «foram no
   retrato, "abas escondidas"» como se essa fosse a única falha. Agora diz que a transitória do Mestre *aparece* nos três
   (`0a3e846`, `a3dac82`, `7d90671`). Uma errata da volta 3 explica que no `0a3e846` houve também a falha da porta HTML,
   que é outra verificação, e manda para a tabela (l.57) e para a secção da porta (l.69). Assim a frase fica de acordo com as duas.
2. **ESTADO.md, a nota da porta HTML** (ll.131–137, no retoque da guarda web): o chumbo do `0a3e846` (Aparelhos
   `46332018349`) teve também «na arena, a porta HTML saiu da frente». É outra verificação, com uma espera fixa de 4 s
   depois do `ROOM_SNAPSHOT` (19,5 s), e a porta só se escondeu a 29,3 s. Foram 26 ok e 1 FALHA em 27, a falha não voltou
   em `a3dac82` nem em `7d90671`, e a espera não foi mexida. A nota aponta para a série e para o excerto da volta 2.
   Antes havia 0 ocorrências de «porta HTML» no ESTADO.md; agora há 2.
3. **«27 corridas com log» → «27 corridas em que a verificação existe no log»**: no ESTADO-FINAL (ll.72–73, com errata:
   «a série tem 40 corridas com log, e em 13 delas a linha da verificação não existe») e na nota nova do ESTADO.md.
   Hoje `grep "corridas com log"` só encontra a citação da frase antiga dentro da errata, e ela está partida entre a l.72 e a l.73.

## Conferência (nesta sessão)

- A série `../ordem-ecra-mestre-paisagem-volta2/ci/porta-html-serie.txt` tem **40** linhas de corridas: **26** «ok»,
  **1** «FALHA» (`0a3e846 46332018349`, «escondida DEPOIS da verificação») e **13** «sem a linha no log».
  26 + 1 = 27 mensuráveis, e com as 13 dá 40. Bate com o que os dois documentos dizem.
- **CI do push de `145ed9b`** (`gh run list --commit 145ed9b…`): Sonda de privacidade `46423615459` **success**,
  Testes dos rascunhos `46423615612` **success**, Aparelhos (F2) `46423615467` **success**. Verde 3/3.

## Não feito (fora desta ordem)

Código, testes, provas, export e abas ficaram sem mudança (a FU-7 espera a palavra do Mestre). Estes ficam para a
próxima ordem: (3) amostrar durante a espera de `assente`, (4) uma linha `exit=` no fim de cada log do intermitente e
(5) curar a espera fixa de 4 s da porta HTML.

## Retoma de 04/12 (~08:55): CI do push de `2b6aeed`

A sessão de 03/12 parou às 14:41 (o PC desligou-se ~14:46) com o CI de `2b6aeed` ainda a correr. Na retoma
(`RETOMA-04-12.md`), `git ls-remote origin refs/heads/fable/integracao-50` = **`2b6aeed`** = `git rev-parse HEAD`.
Não chegou nenhum commit novo depois deste (a FU-1 volta 6 não mexeu na ponta).

`gh run list --branch fable/integracao-50 --limit 6` e `gh run view 47159221085` (headSha `2b6aeed…`), todos lançados a 2026-12-03T17:10:01Z:

- Sonda de privacidade `47159221190`: **success** (1m1s).
- Testes dos rascunhos `47159221444`: **success** (3m13s).
- Aparelhos (F2) `47159221085`: **success** (5h43m11s).

O resultado é verde 3/3. O fecho da volta está em `ESTADO-FINAL.md` (esta pasta).

- 04/12 ~08:57: commit `b045dad` (esta secção), depois `36fa828` (`ESTADO-FINAL.md`) e por fim `8349c88` (esta linha). Os três foram empurrados, e `git ls-remote` dá `8349c88`.
