# Provas do FU-INTEGRA-FU3 (follow-ups da conferência do FU-INTEGRA-1, 930/1000)

Estes logs são a prova arquivada que o juiz pediu. Correram no PC do Pierre a 2026-12-13, com `ensaio.sh` (está aqui, é
o mesmo arnês). Cada ensaio é um clone local com `core.autocrlf=false`, como no CI. O original do PC é simulado no
`9cbaca8`. Em cada ensaio aplica-se o cenário, corre-se o `retoma-i0004/actualizar-listas.py` quando o cenário o pede,
e depois o `retoma-i0004/aplicar-no-pc.ps1` em ensaio. Os caminhos da sede foram trocados por `<SEDE>`; o resto é a
saída tal como saiu. A última linha de cada log é o código do `aplicar-no-pc.ps1`.

`16842f2` é o commit do FU-3 (o `actualizar-listas.py` passa a ver as renomeações). `d4f9514` é a ponta anterior.

| log | ponta | o que prova |
|---|---|---|
| `antes-renomeia-base.log` | `d4f9514` | **O achado FU-3, reproduzido.** `util.js`, que vem do 9cbaca8, é renomeado e mexido. O git dá `R097`. O `actualizar-listas.py` antigo (`--diff-filter=AM`) não lista o nome novo, não pára e ainda tira o `util.js` do MANIFESTO. O passo 1b pára com `NOVO E POR LISTAR` (rc=1), mas o remédio que ele manda correr não resolve nada. |
| `fu3-renomeia-base.log` | `16842f2` | **FU-3 corrigido.** No mesmo cenário, o `actualizar-listas.py` novo vê o `R` e pára, nomeando os dois ficheiros: `PARAR: o ramo renomeia ficheiros do 9cbaca8 (…/util.js -> …/util_renomeado.js)`. Não escreve nada. O `aplicar-no-pc.ps1` continua a parar (rc=1). |
| `fu3-amr-literal.log` | `16842f2`, com uma linha trocada só no clone de ensaio | **Porque é que o `R` faz parar.** Aqui o `actualizar-listas.py` lista a renomeação e deixa passar (`AMR` à letra). O nome novo entra nas listas, o ensaio passa (rc=0) e o `-Aplicar` também passa (FEITO, 502). Mas o PC fica com os dois ficheiros, `util.js` e `util_renomeado.js`. O nome antigo fica lá sem ninguém dar por isso. |
| `fu3-renomeia-ramo.log` | `16842f2` | **Uma renomeação que pode passar.** `estatua.gd` é um ficheiro que o ramo criou (não vem do 9cbaca8); é renomeado e mexido. Entre commits o git dá `R098`; contra o 9cbaca8 dá `A`. O nome novo **aparece** em `depois.txt` e no MANIFESTO, o antigo sai, e o `aplicar-no-pc.ps1` passa (**rc=0**). |
| `fu1-negativo.log` | `16842f2` | **O FU-1, sentido negativo.** Um ficheiro novo em `rascunhos/` (`fantasma.gd`) é cometido sem correr o `actualizar-listas.py`. O `aplicar-no-pc.ps1` **falha (rc=1)** com `NOVO E POR LISTAR: rascunhos/cliente/testes/fantasma.gd`. |
| `fu3-limpo.log` | `16842f2` | O controlo: sem cenário nenhum, 501 listados, 40 iguais ao 9cbaca8, 0 fora das listas, rc=0. |

Para repetir: `sh ensaio.sh <nome> <commit> <cenario>`. O `ensaio.sh` tem de estar numa pasta `ferr/` da sede, com o
clone em `repo/` ao lado. Para a variante AMR à letra, `LITERAL=1 APLICAR=1`.
