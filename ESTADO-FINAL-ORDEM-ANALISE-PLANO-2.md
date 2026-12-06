# ESTADO-FINAL — ORDEM-ANALISE-PLANO-2

**Cadeira:** Claude conta 1 (PC), Opus 5.5 · **Data:** 2026-11-23 · **Ordem do Mestre:** 15:51, passada pelo
coordenador CM-000009.
**Sede:** `RPG_Local\jogo-verdadeiro\ordem-analise-plano-2-pc\` (PC do cunhado; clone fresco em `repo\`).

## Ponta de partida

- `git ls-remote https://github.com/arthof09-ai/jogo-verdadeiro-rascunhos.git fable/integracao-50` →
  **`8e9bf81479708b73506fee2aed1ef11949601a2b`** («AUDITORIA-LINHA: nota do CI…», 2026-11-23 15:49 -0300). Foi
  conferida no arranque e outra vez antes do commit, e não andou entretanto. Nessa ponta a linha tem 821 commits (822 com o commit desta entrega, `e08f908`).
- `main` = `2383737` (não tocada).

## Método

Fiz só leitura: o código, os documentos do repositório, o `git log` e as páginas do plano no Notion. **Não executei**
o jogo, as suites, o servidor nem o Godot. Os números «a correr» são todos da auditoria da conta 2 de hoje
(`ESTADO-FINAL-ORDEM-AUDITORIA-LINHA.md`, `e37e16f`), que já estava fechada na linha quando comecei.

## O plano original (os documentos identificados)

**Não está no repositório.** O repositório só o cita (`git show 1325b0b:rascunhos/cliente/README.md`, linha 8:
«Plano A v1.1 … e Protocolo v2»). Li-o no Notion, no «Laboratório do Claude»:

1. **Planos do Jogo Verdadeiro — Criação, Visual e Oficina 3D (v1.1, 06/11/2026)**, `410c2b32-4ede-819e-8a7f-e5b9ce16e15d` (página-mãe).
2. **Plano A — Criação do Jogo Verdadeiro no Godot (v1.1)**, `410c2b32-4ede-8159-bfbb-c792e1a5a6fb` (A0, A1, 28 missões JV, errata v1.2).
3. **Plano B — Visual no estilo Arcane (v1.1)**, `410c2b32-4ede-8137-b98b-f7e75afa7e89` (15 missões V, protocolo B3).
4. Como visão que os três servem: **NAC-OV-06**, `410c2b32-4ede-8191-a2a8-d863fb6d4a26` (Mestre-only; só cito a regra).

Os itens 1, 2 e 3 são «o plano original». O Plano C (Oficina 3D) só entra onde toca o jogo (V3.1). Também conta
como início do plano o primeiro commit, `1325b0b` (06/11, subida inicial: cliente, servidor e validador GLB).

**Âncora:** 4,7/10 para a v3 em 30/10 (anterior ao plano). Os eixos dessa nota e o `GOAL.md` estão em [FALTA]. A
auditoria de hoje deu **4,6/10**.

## Os ficheiros entregues (raiz da linha)

| Ficheiro | Bytes | Conteúdo |
|---|---|---|
| `ANALISE-JOGO-2026-11-23.md` | 25 892 | §0 o plano; §1 o jogo para quem joga; §2 item a item: A0 (3), Plano A (28), Plano B (15), com a contagem; §3 onde o rumo se perdeu (commits e ficheiros por tema e por período); §4 melhorias por ordem de importância |
| `PLANO-2-FECHO-DO-JOGO.md` | 19 818 | A regra de rumo; as fases F1–F8, cada uma com a entrega visível, as dependências e o critério de aceitação; a tabela «pontas da análise → onde fecham» |
| `ESTADO-FINAL-ORDEM-ANALISE-PLANO-2.md` | este ficheiro | — |

O perímetro foi respeitado: só estes três ficheiros, sem código, provas nem outros ficheiros. Também não há nomes
verdadeiros de pessoas: as jogadoras do plano aparecem como «as jogadoras».

## Resultado em três linhas

- **Medida item a item** (análise §2.4):
  - Plano A: 6 FEITO, 12 EM PARTE, 8 NÃO COMEÇADO, 1 DESVIADO e 1 [FALTA], de 28.
  - Plano B: 1 FEITO, 5 EM PARTE, 3 NÃO COMEÇADO, 1 DESVIADO e 5 [FALTA], de 15.
  - A0: 0 de 3 critérios cumpridos (1 em parte).
- **O rumo perdeu-se em duas curvas:**
  - o mapa da floresta cresceu no lugar da Clareira aprovada (V2.1);
  - de 20 a 23/11, a caixa da ordem (142 commits) e as ferramentas de prova (60 commits F-n) ocuparam a casa. De 21 a
    23/11 só **15 de 286** commits tocaram código do jogo.
  
  Nunca houve nenhuma ordem de export: o jogo **não corre em nenhum aparelho de jogadora**.
- **Plano 2:** primeiro a batalha que se vê (F1) e os aparelhos (F2), em paralelo; depois a HUD e os dados com a
  fórmula (F3), as acções que faltam (F4), as figuras de corpo inteiro (F5), o olho do Mestre (F6) e a sessão real
  (F7). Por fim, F8 para lapidar.

## [FALTA] encontradas

1. O texto do plano original **dentro do repositório** (só está no Notion). **Fecho (errata):** adiamento declarado — nenhuma fase do Plano 2 o produz; dono: o coordenador, se e quando houver uma ordem de publicação do plano.
2. O `GOAL.md` («Régua crítica») e as notas por eixo da v3 (4,7 em 30/10) **dentro do repositório ou no PC** — os ficheiros existem na VM do Muse (`goals/jogo-campo-de-batalha-do-rpg-assimila-o/GOAL.md`); a [FALTA] é só de sítio. A comparação por eixo auditoria (4,6) × v3 (4,7) entrou na análise §0 por errata.
3. A página «Régua R0» (JV0.1): não a encontrei no Notion.
4. As sentenças da bancada JV0.5 (a)–(e), incluindo a (c), que autorizaria o ecrã do Mestre no app em vez da C-17. **Fecho (errata):** (a), (b) e (c) fecham na F2/bancada; **(d) e (e) ficam adiadas, com dono nomeado: a bancada JV0.5, pelo coordenador — nenhuma fase do Plano 2 as cobre.**
5. O pacote real de fichas (JV0.6b).
6. A re-corrida independente dos canários pelo Muse (JV1.2). **Fecho (errata):** fecha na **F1** — o critério da F1 já pede os canários a 10/10 e a re-corrida independente pelo Muse é a prova; dono: o Muse (coordenador).
7. O teste de 3 bots com 25 s sem rede (JV3.4).
8. O deslizador da hora no servidor (JV3.3a). **Fecho (errata):** adiamento declarado — entra com a obra do ambiente da **F4** (JV3.3a); dono: o coordenador.
9. Os testes HUD-SM-01 a 12 (JV3.2). **Fecho (errata):** fecham na **F8**, na linha da JV3.2 (a ratificação exige os testes escritos e corridos).
10. A checklist HUD da R0 (JV2.3). **Fecho (errata):** fecha na **F3** (a JV2.3 é trabalho da F3; a checklist entra no critério quando a R0 for lida ou as perguntas virarem decisão).
11. A aprovação do Mestre sobre **a cena** visual (Clareira ou mapa da floresta). (Ele aprovou uma **referência** visual: REF_23, «Boa. Perfeito», para a Clareira final — README do cliente, l. 102. O que falta é a aprovação da cena.)
12. O guia de estilo V0.1, a triagem V0.2, o bloco T1 V2.0a, a lapidação V2.0b e o kit V4.1 (todos do Muse).
13. A lista D-01 a D-13 da vida ambiente (V4.2).
14. O raio pintado e o fogo em flipbook (V4.3).
15. O texto da M-33 (câmara dinâmica e retrato). **Fecho (errata):** produção do texto com dono nomeado: **o Muse (coordenador)**, antes de a F1 fechar o D-AUD-05 (o modo «dinâmica e retrato» da M-33 consome-se na F1 e na F5).
16. O texto da C-43 (machucado). **Fecho (errata):** produção do texto com dono nomeado: **o Muse (coordenador)**, antes da F5 (o machucado da JV4.3 consome a C-43).
17. O `DESENHO-CONTADOR-VD-v2.md` (está na VM do Muse).
18. O estado do Plano C (personagens prontos para a V3.1). **Fecho (errata):** dono nomeado: a frente do Plano C (Oficina 3D); o coordenador regista o estado quando a F5 arrancar.

## [DECISÃO DO MESTRE] levantadas no Plano 2

(Lista corrigida pela errata da conferência: **2 retirados** por já decididos — 8 e 19; **5 reencaminhados**
para a bancada ou para medição — 3, 4, 20, 21, 22, e a regra de rumo nº 2 do ponto 1; **7 estreitados** ao
resíduo — 1, 6, 7, 10, 14, 15, 18; o ponto 2 corrigido e o 11 marcado como adiado. Balanço final:
**JÁ DECIDIDO 2 · PARCIAL 7 · POR DECIDIR 8 · NÃO É DO MESTRE 5.**)

1. A regra de rumo — **PARCIAL**: a regra 3 tem fonte (P1 §8); a regra 1 é proposta nova do coordenador, sem
   fonte (fica marcada como proposta); a regra 2 (prova proporcional e tecto de correcções) **não é dele: é da
   bancada** (P1 §2, regra 8).
2. D-AUD-01 — **POR DECIDIR, estreitado**: o defeito está corrigido (ORDEM-D-AUD-01 FEITA: exclusão mútua;
   commits `9e4660b`/`1d3441b`/`5ab2aea`). Só fica a escolha do ramo: «desarma depois de pôr», «Mover tem
   prioridade» ou «manter a exclusão mútua».
3. D-AUD-03 — **NÃO É DO MESTRE**: no modo dinâmico, o «na vez» é decisão semântica do coordenador via bancada
   (auditoria §7).
4. A máquina do servidor (JV0.5 (b)) — **NÃO É DO MESTRE**: bancada com medição (P1 §7, item 2: «preferir uma
   máquina que não seja o PCDANASA»).
5. A posição da caixa no ecrã da jogadora (D-AUD-06) — **POR DECIDIR**: vai com as 5 capturas da investigação
   (ORDEM-D-AUD-INVESTIGA) e o olho dele.
6. A vida e os PA da jogadora na HUD (D-AUD-09) — **PARCIAL**: Vida e Alma já decididas (vão na plaquinha da
   ficha: DESENHO-CONTADOR-VD-v2 §2). Resíduo: o **PA e a colocação exacta**.
7. A fórmula do dado no ecrã — **PARCIAL**: mostrar a fórmula já está decidido (DESENHO-CONTADOR-VD-v2 §7.3;
   R06). Resíduo: só o **desenho** (onde, quanto tempo, se as rolagens dos outros também aparecem).
8. ~~As perguntas P-VD-1 a 4 do contador de Vantagem/Desvantagem.~~ — **RETIRADO: já decidido** (questionário
   de 17/11, Q1–Q4; DESENHO-CONTADOR-VD-v2 §9). A reconciliação P-VD-4 fica registada sem re-perguntar: a
   13/11 ele disse «magia não tem vantagem ou desvantagem»; a 17/11 respondeu «vale para tudo», com a regra
   nova da cd — governa o registo formal posterior (17/11, com artefacto e incorporação na especificação §7.4).
9. O conteúdo dos consumíveis — **POR DECIDIR**: o conteúdo vem do pacote dele (JV0.6b); pergunta-se quando
   houver pacote para mostrar.
10. A janela de reacção (A-4) e o valor do Defender — **PARCIAL**: o valor do Defender já está decidido
    (C-39 do suplemento de auditoria: a Defesa de reacção = 6+CON+Armadura+Fortitude só entra quando a
    reacção é declarada antes; cânone VLAB + IBX-190 R02). Resíduo: só a **janela A-4**.
11. O valor final do dano do raio (hoje 15, provisório) — **POR DECIDIR, ADIADO POR ELE** («depois eu
    resolvo»): não se pergunta agora; fica pendente do tempo dele.
12. As perguntas R0 abertas no servidor (correr depois de andar, arma sem reserva, levantar o monstro,
    ajudante, defesa na AoO, margem de crítico) — **POR DECIDIR**: primeiro lê-se o site (R0/JV0.1); só o que
    o site não fechar sobe a ele.
13. Usar o manequim da casa no lugar dos marcadores — **POR DECIDIR**: o corpo na arena é provisório, até aos
    pilotos do Plano C; é olho dele.
14. A fundura da água (D-AUD-02) — **PARCIAL**: que as casas de água funda são casas de água já está decidido
    (DECISÃO mapa-jogável §0: «entra-se, ocupa-se e atravessa-se»; LAGO-MAIOR: fundura > 1,25 m = sem pé).
    Resíduo: **quanto a figura afunda (`FLUTUA_M`) e o custo da água**.
15. O aspecto do machucado (JV4.3) — **PARCIAL**: a direcção dele já existe (02/11: ~3 versões do personagem,
    cada vez mais machucado ao cruzar limiares de vida, cada vez mais forte, expresso por arte e nunca por
    número/barra). Resíduo: o **aspecto concreto** no Godot; o texto da C-43 continua [FALTA].
16. Aceitar o mapa da floresta no lugar da clareira pequena (V2.1) — **POR DECIDIR**: vai com as 9 fotos
    CAPTURAS-MAPA (20/11) e a razão da bancada para a Q99.
17. A velocidade do ciclo de dia e noite e a tabela do clima (D-AUD-13) — **POR DECIDIR**: dele, expressa
    (auditoria §6).
18. A prévia de tiro (JV4.1) — **PARCIAL**: a Q-02 já está decidida («não»: desenho da prévia de tiro v2,
    §7.1). Resíduo: só a **Q-01**.
19. ~~O conteúdo da ficha interactiva (C-20).~~ — **RETIRADO: já decidido em substância** (R05/IBX-190 fixa o
    conteúdo: ficha base interactiva com 26 perícias, títulos cumulativos, atributos, Vida/Alma, PA,
    equipamentos, formas alternantes e secção Mestre-only).
20. O exame da IA (JV3.5b) — **NÃO É DO MESTRE**: o Muse define as métricas (passo 1) e a bancada aprova.
21. Jogar pela internet (JV1.5) — **NÃO É PERGUNTA**: é medição com critério escrito antes (recomendar
    Cloudflare só se o p99 de produção for ≤ 5 ms e nenhuma invocação passar de 10 ms).
22. O ecrã do Mestre no app Godot no lugar da C-17 (JV3.2) — **NÃO É DO MESTRE, por defeito**: vai à bancada
    JV0.5 (c) (P1 §7, item 6); só sobe a ele se a bancada a remeter. Quem aprovou o desenho JV3.1 foi o Muse
    (CM-000009), não ele (README do cliente, l. 154).

**Ordem de ida ao Mestre** (cada ponto vai como entrega, com o seu material — capturas, fotos, vídeo — nunca
como pergunta nua com opções): **1.º lote** (desbloqueia F1–F3): 2 · 6-resíduo · 7-resíduo · 5 · 14-resíduo.
**2.º lote** (F4–F5): 10-resíduo · 9 (só quando o pacote existir) · 12 (só o que o site não fechar) · 13 ·
15-resíduo. **3.º lote** (F6–F8): 17 · 16 · 18-Q-01. **Adiado:** 11. **Nunca vão a ele:** 8 e 19 (decididos);
1-regra 2, 3, 4, 20, 21, 22 (bancada ou medição).

## Commit

Os três ficheiros entram num só commit em `fable/integracao-50`. O hash e o CI ficam na mensagem da corrida.

## Errata (conferência de 2026-11-23, aplicada pelo coordenador via API em 2026-12-06)

Da sentença da conferência da ORDEM-ANALISE-PLANO-2 (600/1000, ENTRA COM CORRECÇÕES): a [FALTA] #11 foi
reescrita (o que falta é a aprovação **da cena**; a REF_23 está aprovada) e a [FALTA] #2 corrigida (o
`GOAL.md` existe na VM do Muse — a falta é de sítio); os números foram corrigidos (821→822 com o commit da
entrega; caixa 128→142; 285→286); as pontas [FALTA] #1, #4 (d)(e), #6, #8, #9, #10, #15, #16 e #18 ganharam
fecho com fase nomeada ou adiamento declarado, e dono os textos M-33 e C-43; a lista dos 22 pontos foi
corrigida (2 retirados, 5 reencaminhados, 7 estreitados, ponto 2 corrigido, ponto 11 adiado), com a ordem de
ida ao Mestre. A sede acima deixou de trazer o caminho com o nome de utilizador do PC. O endereço do
repositório no `git ls-remote` da «Ponta de partida» mantém-se: é o endereço público do repo (público por
regra da casa) e é a prova do comando corrido — presença justificada, nos termos da sentença.

**Nota do CI das erratas** (sobre a ponta de conteúdo `5fb06932`): Testes dos rascunhos `47673476246`,
Sonda de privacidade `47673476152` e Aparelhos (F2) `47673476282` ficaram **queued** à hora desta nota — a
fila do CI está parada hoje em todos os runs, incluindo os de commits anteriores a estas erratas. Não se
declara verde que a API não confirma; as erratas só tocam papel (três documentos), sem código nem testes
alterados.
