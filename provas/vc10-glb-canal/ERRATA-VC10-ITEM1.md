# ERRATA — VC10 item 1 (canal GLB): os 3 testes da ponte, as 8 falhas da M2, a proveniência da corrida, as listas

Data: 2026-12-08. Follow-up 3 da conferência da Volta de Código 10 (item 2 dos follow-ups). Ficheiro novo. Não editei
o `LEIA-ME.md` desta pasta, a `corrida/`, o `mutacoes.sh` nem o ESTADO-FINAL da VC10, que fica na sede e não no repo.
As linhas de código citadas são as de `6b340e7`. Os quatro ficheiros de teste e o `nucleo/glb-opaco.js` não mudaram
desde esse commit até `8ecf951`.

## 1. A ponte schema↔código tem 3 testes, não 2

**O que a entrega disse.** O ESTADO-FINAL da VC10 diz que a ponte «corre no job `protocolo`, onde passou nos 2
testes», e na tabela do CI escreve «`protocolo` (ponte 2/2)».

**Correcção.** O `rascunhos/servidor/testes/glb-opaco-schema.test.mjs` tem **3** testes:

| linha | teste | o que faz |
|---|---|---|
| 31 | `GLB opaco: no job \`protocolo\` a ponte NUNCA salta` | é a guarda: dentro do job `protocolo` (`GITHUB_JOB=protocolo`), falha se o schema não se puder ler. Nunca salta |
| 35 | `GLB opaco: o padrão do schema (comum.schema.json) é o mesmo texto da constante do código (glb-opaco.js)` | a ponte compara os dois textos. Salta quando o schema não se pode ler |
| 39 | `GLB opaco: o padrão do schema decide como o código numa bateria de valores` | a ponte compara as decisões sobre 13 valores. Salta quando o schema não se pode ler |

**Fonte: CI de `6b340e7`**, run «Testes dos rascunhos» 48152051524.
- **Job `protocolo`** (147781451520, success): **3 ✔**, os três testes acima.
- **Job `servidor`** (147781451965, success): a guarda dá ✔, e os dois de comparação dão `﹣` (saltados), com o
  motivo «o schema está fora da leitura permitida (job `servidor`)».

As duas frases da entrega acertavam numa coisa: os testes que **comparam** schema e código são 2, e são esses que caem
na M1. Mas «a ponte», como ficheiro e como rede, são 3 testes, e no `protocolo` passaram 3 em 3. A guarda não cai em
nenhuma mutação, porque o `mutacoes.sh` corre fora do CI, sem `GITHUB_JOB`. Nas corridas `base` e `M1` a `M4b`, o
`ℹ tests 21` conta-a como passada.

## 2. M2: o inventário completo das 8 falhas

**O que a entrega disse.** O ESTADO-FINAL dizia «M2 | a constante JS passa a `{11}` | rc 1; cai a ponte». O `LEIA-ME.md`
dizia «cai a ponte nova (e os testes VC7 que usam a referência de 12)». As duas versões deixam de fora as falhas que não
são da ponte. O LEIA-ME deixa de fora, ainda, o teste VC10 do falso positivo e o teste novo dos canários.

**Correcção.** Fonte: `corrida/M2-constante-js.log`, linhas 22–27, que dão `ℹ tests 21`, `ℹ pass 13`, `ℹ fail 8` e
`ℹ skipped 0`. A lista `✖ failing tests:` começa na linha 31, e `corrida/resumo.txt` repete-a na linha 8 (`linhas ✖: 17`
conta também as linhas de detalhe). Ao todo caem **8 testes**. Os 2 primeiros são da ponte, como se esperava. Os outros
6 caem por arrasto: o `glbOpaco` passa a recusar a referência legítima de 12 hex que as fixtures usam.

| # | teste (ficheiro:linha da asserção) | porque cai com `{11}` na constante JS |
|---|---|---|
| 1 | `GLB opaco: o padrão do schema … é o mesmo texto da constante do código` (`glb-opaco-schema.test.mjs:36`) | **ponte**: o schema diz `{12}` e a constante diz `{11}` |
| 2 | `GLB opaco: o padrão do schema decide como o código numa bateria de valores` (`glb-opaco-schema.test.mjs:49`) | **ponte**: para `res://modelos/figuras/0a1b2c3d4e5f.glb`, o schema diz sim e o código diz não |
| 3 | `VC7 item 1: a regra da referência opaca` (`glb-opaco.test.mjs:42`) | colateral: o teste fixa o texto da constante em `{12}` |
| 4 | `VC7 item 1: o carregador recusa a ficha com GLB identificativo; as fichas actuais carregam como antes` (`glb-opaco.test.mjs:56`) | colateral: «a referência opaca carrega» dá `false` |
| 5 | `VC7 item 1: o canário do valor APANHA um GLB identificativo de teste` (`glb-opaco.test.mjs:103`) | colateral: o canário passa a acusar a referência legítima, e os achados deixam de ser `[]` |
| 6 | `VC7 item 1: com GLB opaco, o canal funciona e o canário não é vácuo` (`glb-opaco.test.mjs:108`) | colateral: a referência de 12 deixa de ser opaca (`false`) |
| 7 | `VC10 item 1: um id curto só de hex não dá falso positivo dentro de uma referência opaca legítima` (`glb-opaco.test.mjs:138`) | colateral: `0a1b2c3d4e5f` deixa de ser referência legítima, por isso a regra opaca acusa-a (achados ≠ `[]`) |
| 8 | `canários: com um GLB opaco no orc, o guião inteiro passa e o canário do GLB vê o valor (não é vácuo)` (`privacidade.test.mjs:262`) | colateral: a projecção manda `null` em vez do GLB, e «heroina: o GLB opaco chegou (0)» |

Leitura correcta da M2: o critério do `mutacoes.sh` («cai a ponte») cumpre-se. A divergência JS→schema é apanhada pela
ponte, mas não só por ela: 6 testes que já existiam também a apanham, porque usam a referência de 12 hex. Na M1, só os
2 testes de comparação da ponte caem (`M1-schema.log`: `ℹ pass 19`, `ℹ fail 2`). A ponte só é a **única** rede na M1,
quando muda o schema, que o código não lê.

*Nota de contagem:* a sentença fala em «8 falhas colaterais». O log mostra 8 falhas **no total** na M2, e 6 delas são
colaterais à ponte. Fica aqui o inventário das 8, cada uma com a sua classe.

## 3. Proveniência pré-commit da corrida do canário

**O que correu, e quando.** A `corrida/` (os logs e o `resumo.txt`) foi gerada **antes** do commit `6b340e7`, numa
cópia de trabalho assente em `414cceb` e com as mudanças por cometer. O `resumo.txt` mostra-o:
- linha 1: `2026-12-08T20:15:20Z, ponta 414cceb, node v26.13.1`. O `mutacoes.sh` (linha 25) regista o `HEAD`, e o `HEAD`
  ainda era `414cceb`;
- linha 3: `diff contra a ponta sha256 64c86df0f82cf083… (5 ficheiros mudados …)`. São os primeiros 16 hex do SHA-256
  de `git diff -- rascunhos`, e a contagem de `git status --porcelain -- rascunhos`.

O commit `6b340e7` tem data de autor e de commit `2026-12-08T17:17:24-03:00`, ou seja 20:17:24Z, **2 min 04 s depois
da corrida**.

**Como se prova que o código testado é o código cometido.** Reproduzi o hash a partir do repo, sem nada da sede da
VC10:

```
git diff 414cceb 6b340e7 -- rascunhos | sha256sum | cut -c1-16      # → 64c86df0f82cf083
```

Também o refiz como cópia de trabalho, que é o que o guião mediu:

```
git worktree add <pasta> 414cceb && cd <pasta>
git checkout 6b340e7 -- rascunhos && git reset -q
git add -N rascunhos/servidor/testes/glb-opaco-schema.test.mjs      # o ficheiro novo, com intenção de adicionar
git diff -- rascunhos | sha256sum | cut -c1-16                      # → 64c86df0f82cf083
```

Os dois dão **`64c86df0f82cf083`**, igual à linha 3 do `resumo.txt`. Portanto o conteúdo de `rascunhos/` que o guião
testou (as 3 alterações e o ficheiro novo da ponte) é, byte a byte depois da normalização do git, o que `6b340e7`
cometeu em `rascunhos/`. A prova vale até ao truncamento de 64 bits. Sem o `add -N`, o ficheiro novo não entra no diff,
e o hash dá `19e24e8738b75a68`. Isto mostra que, na corrida, o ficheiro novo já estava marcado com intenção de
adicionar.

**O que não fica provado.**
- **O 5.º ficheiro.** O `git status` contou 5 ficheiros, e o diff só cobre 4: os 3 ` M` e o ` A` da ponte. O 5.º era
  um ficheiro por seguir (`??`), que não entra no hash. Na minha reprodução, pus o
  `rascunhos/cliente/testes/agua_mestre_sobreposicao.gd` do item 4 (`6f4b0fd`) como ficheiro por seguir, e a contagem
  dá 5. A hipótese é compatível com os dados, mas **não está provada**. O que se pode afirmar é que esse ficheiro não
  muda a corrida: os 3 ficheiros de teste e o que eles importam estão todos dentro do hash. Se dependessem de um
  ficheiro fora do commit, o CI de `6b340e7` teria caído, e o job `protocolo` 147781451520 passou com o código
  cometido.
- **Os próprios artefactos.** Os logs e o `resumo.txt` ficam fora de `rascunhos/` e não têm hash na sede. A garantia é
  que entraram no mesmo commit `6b340e7`, 2 minutos depois. O CI desse commit voltou a correr os mesmos testes sobre o
  código cometido e deu verde, mas não repetiu as mutações.

## 4. As listas da retoma que `e07083e` corrigiu de facto

**O que a entrega disse.** O ESTADO-FINAL fala em sincronizar «`MANIFESTO-SHA256.txt` e as listas
`retoma-i0004/{antes,depois}.txt`».

**Correcção.** O `e07083e` só muda **2** ficheiros (`git show --stat e07083e`):
- `MANIFESTO-SHA256.txt` (+5 / −3): entram 2 linhas novas, `rascunhos/cliente/testes/agua_mestre_sobreposicao.gd` e
  `rascunhos/servidor/testes/glb-opaco-schema.test.mjs`, e mudam 3 SHA, os de `rascunhos/servidor/testes/ajudantes.mjs`,
  `glb-opaco.test.mjs` e `privacidade.test.mjs`;
- `retoma-i0004/depois.txt` (+6 / −4): as mesmas 2 linhas novas, os mesmos 3 SHA, e o cabeçalho passa de 488 para 490
  ficheiros.

O **`retoma-i0004/antes.txt` não foi tocado, e não tinha de ser.** Guarda o SHA dos ficheiros em `9cbaca8`. Os dois
novos não existem lá. Dos três mudados, `ajudantes.mjs` e `privacidade.test.mjs` já estavam na lista com o SHA da base,
que não muda, e `glb-opaco.test.mjs` não existe em `9cbaca8`.

**Fonte, conferida agora.** Corri `retoma-i0004/actualizar-listas.py` numa worktree limpa, em cada ponta, e li o
`git diff --numstat`:

| ponta | MANIFESTO | depois.txt | antes.txt | listas em ordem? |
|---|---|---|---|---|
| `6b340e7` (item 1) | +4 / −3 | +5 / −4 | 0 | **não**: faltam a ponte nova e os 3 SHA |
| `6f4b0fd` (item 4) | +5 / −3 | +6 / −4 | 0 | **não**: falta também o `agua_mestre_sobreposicao.gd` |
| `e07083e` (listas) | 0 | 0 | 0 | **sim** |
| `8ecf951` (a ponta antes destes follow-ups) | 0 | 0 | 0 | **sim** |

No CI, o job `retoma-pc` do run 48152815054 (`e07083e`) é o 147784159568, e deu **success**. Nas pontas dos itens 1 a
4 da VC10, o mesmo job deu failure, como o ESTADO-FINAL já tinha declarado. Os itens 2 e 3 (`9b97cf8`, `03ed1d1`) não
tocam `rascunhos/` e só herdaram o desacerto do item 1.

**A regra daqui para a frente** (sentença da conferência da VC10, follow-up 1): as listas da retoma sincronizam-se **no
mesmo commit** do item que toca ficheiros listados, e o CI da ponta de cada item lê-se verde antes do item seguinte.
