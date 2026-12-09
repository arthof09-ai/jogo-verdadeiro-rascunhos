# ERRATA — ESTADO-FINAL-VOLTA-CODIGO-2.md
Data: 2026-12-08. Escrita na Volta de Código 4 (item 1B), follow-up 2 da sentença da conferência da Volta de Código 2 (710).
O original `ESTADO-FINAL-VOLTA-CODIGO-2.md` NÃO foi editado; esta errata prevalece sobre os pontos abaixo.

## (B) As diferenças do candidato são 4 linhas, não «só o cabeçalho»
O original diz que o resumo da F138 (`D:\RPG_Local\volta-codigo-1\tmp\f138-saida\resumo.txt`, 1846 B, sha256 `ce254ea7…27beb`) «muda só o cabeçalho de data/base». **É falso.** Face à cópia velha do repo (`provas/ordem-f51-mutacao/resumo.txt`, 1795 B, `51c4a919…`) mudam 4 linhas:
1. linha 1 — data: 2026-11-23T08:45Z → 2026-12-08T02:59Z;
2. linha 2 — base: 457c73dc… → f4ed3f06…;
3. linha 16 — redacção: «7 redigidas — 10 nome(s) inteiro(s)» → «0 redigidas — 0 nome(s) inteiro(s)», mais dois campos novos («0 sem a preposição» e «0 nome(s) sem a preposição»);
4. linha 17 — sha256 do log: 4560e8ce… → 975f87d7….
(Os tamanhos também não são iguais: 1795 B contra 1846 B.)

## (C) A perda do `tmp/` fica NÃO DETERMINADA
O original atribui o desaparecimento da origem à LIMPEZA3 («APAGADO ordem-f125-frase-f89-mutacao-log-pc»). O guião da LIMPEZA3 só apagava `<sede>\repo`, nunca o `tmp\`. Por isso a causa da perda de `ordem-f125-frase-f89-mutacao-log-pc\tmp\mut-saida\` fica **NÃO DETERMINADA**. Por decisão da sentença, não se fará caça forense.

## Desfecho
O F137 fechou na Volta de Código 4 com o candidato aceite, commit `62707b6` em `fable/integracao-50`.
