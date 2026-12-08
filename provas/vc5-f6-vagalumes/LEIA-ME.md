# Volta de Código 5, item 1: F6 §4 (V2.0c), os vagalumes passam para o mapa. **BLOQUEADO: não há vagalumes para passar**

PCDANASA, conta 1, 2026-12-08. Base: `1824bb6` (ramo `fable/integracao-50`).

## O que a ordem pedia
Mover os vagalumes, «com o mesmo comportamento», da Clareira de prova (`arte/cenas/clareira_prova.gd`) para o mapa
da floresta. A aceitação era vê-los no mapa numa captura nocturna.

## O que existe de facto
A Clareira de prova **não tem vagalumes**. O ficheiro só os nomeia num comentário, como coisa que **ainda vai
chegar**:

```
rascunhos/cliente/arte/cenas/clareira_prova.gd:8-10
## >>> TUDO o que é geometria aqui é PLACEHOLDER (cilindros, esferas, caixas e cápsulas).
## >>> Nada disto vai ao olho do Mestre: a V2.1 troca pelos assets FICA/LAPIDA, o T1 do chão,
## >>> a Besta Cristalina e os vagalumes da V2.0c. Sem chibi e sem marcador na entrega.
```

O que procurei, na base `1824bb6`:
- `grep -rli "vagalum|pirilamp|firefl"` no repo (sem `.git`) só devolve 4 ficheiros, e todos se limitam a
  mencionar a palavra: `clareira_prova.gd` (o comentário acima), `rascunhos/cliente/README.md:128` («Os assets
  verdadeiros (V2.1): … os vagalumes. Tudo o que lá está é placeholder»), `PLANO-2-FECHO-DO-JOGO.md:245` e
  `ANALISE-JOGO-2026-11-23.md:175`.
- `GPUParticles3D` e `CPUParticles3D` não aparecem em nenhum `.gd` nem `.tscn` do cliente. O cliente não tem
  partículas nenhumas.
- `clareira_prova.tscn` não tem nós de partículas nem luzes pequenas. As únicas `OmniLight3D` da Clareira são as
  tochas (`_criar_tochas`, `clareira_prova.gd:359-375`).
- No histórico (`git log --all -S"vagalume"` e todos os diffs de `rascunhos/cliente/arte/cenas/`), a única linha
  com «vagalume» é a do comentário, que entrou em `9cbaca8` (2026-11-07) e nunca mudou. Nunca houve partículas
  nesses ficheiros.

A linha da análise (`ANALISE-JOGO-2026-11-23.md:175`: «V2.0c … EM PARTE — Só existem na Clareira de prova») parte
de uma premissa que **não se confirma**. A V2.0c está **não começada**, não «em parte».

## Porque não os inventei
A ordem pede o **mesmo comportamento**, e não há comportamento nenhum para copiar. Fazer vagalumes de raiz seria
escolher eu a densidade, a cor, a luz, o voo, as horas e o custo em chamadas. Isso é arte nova: a V2.0c é
«Vagalumes no Godot», da trilha visual do Plano B. Não é uma mudança de sítio, e a ordem não a autoriza.

## O que fica para o coordenador
Decidir se a V2.0c passa a ser **feita de raiz** no mapa e, nesse caso, com que referência (cor, densidade, horas,
orçamento de chamadas). A medição B3 desta volta (`provas/vc5-f6-b3/`) dá a linha de base das chamadas nas 4 horas,
para medir esse custo.
