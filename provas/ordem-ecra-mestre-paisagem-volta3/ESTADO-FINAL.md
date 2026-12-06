# ESTADO FINAL — CORRECÇÃO DO ECRÃ DO MESTRE: PAISAGEM VOLTA 3 (papel) — FECHADA

**Ordem:** `ORDEM.md`. É o follow-up 1 da sentença da volta 2. Tudo o que a volta fez está, com horas, no `ESTADO.md` desta pasta.

## Base e commits

- 1.ª sessão (30/11): partiu de `a0741af`. Fez **`145ed9b`**, que só mexe em
  `provas/ordem-ecra-mestre-paisagem/ESTADO-FINAL-PAISAGEM.md` e `provas/ordem-ecra-mestre-paisagem/ESTADO.md`
  (a frase da transitória, a nota da porta HTML e «27 corridas em que a verificação existe no log»).
- 2.ª sessão (03/12): base **`254ac38`**, a ponta de então, já com a FU-1 volta 6 por cima. Fez **`2b6aeed`**,
  que só junta o `ESTADO.md` desta pasta.
- Retoma (04/12): três commits — `b045dad` junta ao `ESTADO.md` o CI do `2b6aeed`; `36fa828` traz este ficheiro; `8349c88` junta a última linha ao `ESTADO.md`. A ponta do ramo ficou `8349c88`.

## Conferência da série da porta HTML

`../ordem-ecra-mestre-paisagem-volta2/ci/porta-html-serie.txt` tem **40** corridas com log:
**26** ok + **1** FALHA (`0a3e846`, Aparelhos `46332018349`) + **13** sem a linha da verificação = 40.
São 27 corridas mensuráveis, e os dois documentos corrigidos dizem o mesmo.

## CI: verde 3/3 nos dois pushes

| push | Sonda de privacidade | Testes dos rascunhos | Aparelhos (F2) |
|---|---|---|---|
| `145ed9b` | `46423615459` success | `46423615612` success | `46423615467` success |
| `2b6aeed` | `47159221190` success | `47159221444` success | `47159221085` success (5h43m11s) |

## Fora desta volta

Código, testes, provas, export e abas não foram tocados. A FU-7 espera a palavra do Mestre. Ficam para a próxima
ordem: amostrar durante a espera de `assente`, uma linha `exit=` no fim de cada log do intermitente, e curar a
espera fixa de 4 s da porta HTML.
