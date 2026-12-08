# VC10 item 1 — endurecer o canal GLB (follow-up da conferência da Volta 7)

Três mudanças, todas em `rascunhos/servidor/testes/`:

1. **O canário do GLB entra na suite de privacidade.** `privacidade.test.mjs` corre `canarioGlb` (ajudantes.mjs) em
   `conferirCanariosDoMestre`, sobre tudo o que chegou a cada papel (heroína, aliada, espectador e Mestre) no guião
   inteiro. Exige que o canário veja chaves `glb` (não varre o vazio) e zero achados. Há um teste novo que corre o
   guião inteiro com o orc a ter um GLB opaco: o valor chega a todos os papéis e o canário fica limpo.
2. **A ponte schema↔código do padrão.** `glb-opaco-schema.test.mjs` (novo) lê
   `protocolo/v2/comum.schema.json` → `$defs.visualFigura.properties.glb.pattern` e exige que seja **o mesmo texto**
   de `PADRAO_GLB_OPACO` (`nucleo/glb-opaco.js`), e que decida igual ao `glbOpaco` numa bateria de 13 valores (3 bons,
   10 maus). Tal como `tecto-faces-schema.test.mjs`, salta no job `servidor` (o `--permission` não deixa ler fora de
   `rascunhos/servidor/`) e corre no job `protocolo`. Se saltar DENTRO do job `protocolo`, falha.
3. **Mínimo de comprimento no pedaço `id`.** Antes, o id inteiro entrava sempre na lista de pedaços, fosse qual fosse
   o tamanho. Um id curto só de hex (`a1`, `c3d4`) cabe dentro dos 12 hex de uma referência opaca legítima e dava
   falso positivo. Agora um pedaço do id só entra com `MIN_PEDACO` (3) letras ou mais. Se for só de hex, precisa de
   `MIN_PEDACO_ID_SO_HEX` (13) ou mais: mais comprido do que o código, nunca cabe nele. Não se perde cobertura, porque um
   valor fora da referência opaca continua acusado pela regra opaca. O teste `VC10 item 1: um id curto só de hex…`
   (glb-opaco.test.mjs) prova o caso.

## Prova por mutação — `mutacoes.sh`, corrida em `corrida/`

`bash provas/vc10-glb-canal/mutacoes.sh <pasta>`, a partir da raiz do repo. Muda um ficheiro de cada vez (com cópia de
segurança, reposta e conferida com `cmp`), corre os três ficheiros de teste sem `--permission` e regista o rc e as
falhas. `corrida/resumo.txt` (rc do guião 0):

| mutação | o que muda | resultado |
|---|---|---|
| base | nada | rc=0, 0 falhas |
| M1 | o padrão do **schema** passa a `{11}` | rc=1; caem os 2 testes da ponte nova (e só eles) |
| M2 | a **constante JS** passa a `{11}` | rc=1; cai a ponte nova (e os testes VC7 que usam a referência de 12) |
| M3 | sem o mínimo do pedaço `id` | rc=1; cai só o teste VC10 do falso positivo |
| M4a | `visualDaFigura` manda `res://modelos/figuras/<id da ficha>.glb` | rc=1; a suite de privacidade cai pelo canário de textos de sempre (o id já é texto proibido) |
| M4b | `visualDaFigura` manda o nome verdadeiro em minúsculas com `_` (`orc_verdadeiro_teste`) | rc=1; a suite de privacidade cai **pelo canário do GLB** («GLB identificativo para …»), e o canário de sempre **não** dispara |

A M4b é a prova de que o canário dentro da suite apanha uma fuga que a suite de antes deixava passar. No fim,
`rascunhos/` fica igual ao do início. Nos logs, os caminhos do PC aparecem como `$REPO`.
