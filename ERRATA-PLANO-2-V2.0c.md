# Errata datada (08/12/2026) ao `PLANO-2-FECHO-DO-JOGO.md`: a V2.0c (vagalumes) NUNCA COMEÇOU

**Data:** 2026-12-08. **Autoridade:** a sentença da conferência da Volta de Código 5 (conferência 640). Registada na
Volta de Código 8, item 2. **O plano não foi editado**; esta nota fica ao lado dele.

## O que estava escrito, e está errado
- `ANALISE-JOGO-2026-11-23.md:175` dá a V2.0c «Vagalumes no Godot» como **EM PARTE** e diz que os vagalumes «só
  existem na Clareira de prova (`arte/cenas/clareira_prova.gd`), não no mapa do jogo».
- `PLANO-2-FECHO-DO-JOGO.md:245` (F6 §4) copiou isso: «**V2.0c:** os vagalumes passam da Clareira de prova
  (`arte/cenas/clareira_prova.gd`) para o mapa».

Os dois estão errados. **Não há vagalumes na Clareira de prova.** A palavra só aparece num **comentário**, como asset
futuro, em `rascunhos/cliente/arte/cenas/clareira_prova.gd:10`:

> `## >>> a Besta Cristalina e os vagalumes da V2.0c. Sem chibi e sem marcador na entrega.`

Essa linha entrou em `9cbaca8` (2026-11-07) e nunca mudou. Em 2026-12-08, `git grep -i vagalum` no ramo
`fable/integracao-50` só devolve: esse comentário; a nota de assets futuros de `rascunhos/cliente/README.md:128`; a
análise; o plano; e o LEIA-ME do bloqueio (`provas/vc5-f6-vagalumes/LEIA-ME.md`, Volta de Código 5, item 1). Não há
nenhum código, cena, shader nem partícula.

## O estado certo
- A **V2.0c está NÃO COMEÇADA**. Não é «EM PARTE» nem «passar de um sítio para outro»: é fazer vagalumes de raiz.
- **Não há partículas de vagalumes no projecto**, nem na Clareira de prova nem no mapa.
- **A infra a reusar** é o sistema de partículas do clima: `rascunhos/cliente/arte/clima/clima.gd`. As partículas
  são MultiMesh com a conta toda no vértice (sem trabalho por partícula na CPU). Por exemplo, `_chuva`, `_flocos`,
  `_salpicos` e `_veu` são `MultiMeshInstance3D`, e `_mostrar()` controla quantas instâncias se vêem. Na arena
  entra pela extensão `rascunhos/cliente/cenas/arena/clima_arena.gd`.

## O que isto muda no plano
O F6 §4 deve ler-se como «**V2.0c: fazer os vagalumes no mapa, de raiz, sobre a infra de partículas do clima**». Isto
é trabalho novo e precisa de ordem própria. O F6 §4 não é uma mudança de sítio. O resto do plano fica como está.
