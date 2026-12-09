# Cliente Godot — Assimilação (missão JV2.1a)

> **Estado: RASCUNHO, NUNCA EXECUTADO.** Foi escrito no PCDANASA sob a NAC-OV-05: nada
> foi aberto no Godot, compilado nem rodado. A primeira execução (abrir no editor 4.7,
> rodar os testes sem tela, exportar) cabe a quem tiver uma janela LIVRE noutra máquina,
> ou ao CI da JV0.2.

Godot **4.7**, renderizador **Compatibility**, só GDScript.
Especificação: Plano A v1.1 (JV2.1a, JV2.2, JV2.3) e Protocolo v2 com as erratas v0.2 e v0.2.1.

**Princípio:** o cliente **nunca calcula regra**. Ele desenha o `ROOM_SNAPSHOT`, mostra o que
veio em `ROOM_OPTIONS`, envia `ROOM_INTENT` e trata recibos, recusas, `DESCONHECIDA`,
`RECEIPT_QUERY` e `ROOM_RESYNC`. As casas, os custos em metros e os alvos válidos vêm prontos do servidor.

## Arquivos

| Arquivo | O que faz |
| --- | --- |
| `project.godot` | 4.7, `gl_compatibility` (desktop e mobile), autoloads `Rede` e `Estado`, 1920×1080, stretch `canvas_items` + `expand`, paisagem no celular |
| `rede/rede.gd` | Autoload. `WebSocketPeer` para `ws://<mesma origem>/mesa` (`wss` se a página for https). Na web a origem vem de `JavaScriptBridge.eval("location.host", true)`. Reconexão com espera crescente (1 s → 30 s, com variação). `seatToken` em `user://lugar.cfg`. Ping de aplicação `"p"` a cada 20 s. Limites de 16 KB e 10 intenções por segundo. Fecho 4002 (outro aparelho) não religa sozinho |
| `rede/fila_intencoes.gd` | Estados ENVIADA, DESCONHECIDA, AGUARDANDO_MESTRE, APLICADA e RECUSADA. Ignora os recibos duplicados ou alheios. Na resposta DESCONHECIDA, reenvia o **mesmo** texto, com o mesmo `intentId`. Guarda as pendentes em `user://pendentes.json` |
| `rede/uuid.gd` | UUID v4 a partir de `Crypto.generate_random_bytes(16)` |
| `estado/estado.gd` | Autoload. Espelho do que o servidor projeta. Aplica os eventos pelo `seq` do lugar, guarda os adiantados, pede `ROOM_RESYNC` quando há um buraco (e repete aos 5 s), e o snapshot substitui tudo até ao seu `seq`. `ROOM_OPTIONS` só vale na revisão em que foi feito |
| `cenas/arena/arena.tscn`, `arena.gd` | Grelha parametrizável (20×20, 1,5 m por padrão; o `mapa` do snapshot manda). Destaca só as casas de `ROOM_OPTIONS.mover` e os alvos de `ataques`. Um toque ou clique vira intenção. Setas e Enter só no modo Mover, relativas à câmera. Perfis Baixo, Médio e Alto. Imprime `pronto` no console |
| `camera/camera_mesa.gd` | Fixa (**zoom 1,5 como padrão**), 360°, Panorama (afasta até os cantos da arena caberem no frustum), pinça (dois dedos ou gesto de trackpad), roda, arrastar |
| `hud/hud.tscn`, `hud.gd` | A barra com **Ataque · Mover · Consumível** e nada mais. A ⚙ (desenhada, sem depender de fonte) fica no canto superior esquerdo, com: gráficos, câmera, repor o zoom, tela vermelha e pulso (2 interruptores), encerrar a vez e sair da mesa. Painéis a 55%. Números de dano por tipo. Tela vermelha gradual desde 25% da vida dela. Safe-area (Android/iOS). Letra de 13 px reais ou mais |
| `testes/rodar_testes.gd` | Runner próprio (`extends SceneTree`). Testa: buraco → `ROOM_RESYNC`; recibo duplicado → ignorado (na fila e na `Rede`); evento repetido; snapshot; revisão; DESCONHECIDA; recusa repetida; UUID |

## Rodar os testes (fora do PCDANASA)

```
godot --headless --path cliente -s res://testes/rodar_testes.gd
```

O código de saída é 0 se tudo passar e 1 se alguma verificação falhar.

## Servidor (fallback fora da web)

Por ordem:

1. `godot --path cliente -- --servidor=192.168.0.10:8080 --sala=mesa`;
2. `user://rede.cfg`, secção `[servidor]`, com `host="IP:porta"` e `sala="..."`;
3. as definições `assimilacao/rede/host_padrao` e `sala_padrao` do `project.godot`.

Na web, a sala vem de `?sala=` no endereço (o QR do servidor).

## Exportar

Os presets e o CI são da **JV2.1b (Muse)**. A referência é esta:

- **Web**
  - preset Web com **Thread Support desligado** (`variant/thread_support=false`), o que dispensa COOP/COEP;
  - "VRAM Texture Compression → For Mobile" ligado, para os celulares;
  - o servidor de mesa serve o `index.html` e o `/mesa` **na mesma origem**, por http, na rede local.
- **Android**
  - permissão INTERNET;
  - arm64-v8a + x86_64;
  - keystore de release fixa num segredo do CI;
  - **a conferir:** o `ws://` em claro na rede local pode exigir `usesCleartextTraffic` ou uma `network_security_config` limitada à rede local (build Gradle).
- **Windows**
  - preset Windows Desktop x86_64, com o pck embutido;
  - num runner Windows.

## O que falta

1. ~~**Primeira execução** e correção de erros de compilação.~~ Feito no CI (08/11, ver abaixo). Falta a execução com servidor e o export.
2. **A-1:** os nomes dos campos marcados `PROVISÓRIO` têm de ser conferidos contra o TEST34–36. São: `minhaFiguraId`, `figuraId` no WELCOME, `x`/`y` ou `casa`, `para`, `vezId`, `partes`/`tipoDano`, `vida`/`vidaMax`/`vidaFracao`, `mapa.largura`/`altura`/`casaM`, `nome` nas opções e `texto` na reação.
3. **R0 (JV0.1):** falta o ângulo exato da Fixa (aceite ±2° e ±0,05), a forma de encerrar a vez e onde ficam Defender, Desvincular e Transformar, já que a barra só tem 3 botões.
4. **JV2.2:** câmera dinâmica e retrato (M-33); medir os rostos com 24 px ou mais no Panorama.
5. **JV2.3:** a faixa, o chip e a ficha completos; a paleta dos números (V1.2); a safe-area na web por CSS `env()`.
6. **JV3.1:** o lobby de verdade. Aqui há só nome e senha. Falta também o papel Mestre (JV0.5 c).
7. **Um servidor de teste** para o aceite "conecta e desenha o `ROOM_SNAPSHOT`".
8. Os perfis gráficos segundo o `docs/orcamento-perfis.md` (Plano B, V1.1).
9. O grep de regra do aceite (JV2.1a e JV2.4) tem de ser rodado no CI.

## Conferência de 08/11/2026 (CM-000008-I0004)

**Primeira execução real**, no CI do repositório (job `cliente`, Godot **4.7.2** oficial, sem janela):

- `--import` limpo;
- `testes/abrir_scripts.gd` (novo): os **11 scripts** do projeto compilam (o `gerar_rampas.gd` fica de fora: é um EditorScript, só existe no editor);
- `testes/rodar_testes.gd`: **40/40**;
- arranque da cena principal: a arena abre, vê que não há lugar e passa ao lobby; as duas imprimem `pronto`; zero `SCRIPT ERROR`.

**Textos (regra 12 e REF_22):** «Recarregue a página.» passou a «Atualiza a página.» (palavra do Mestre), no lobby e no HUD. Os outros achados de «carregar» e «press» são nomes de código (`_carregar_preferencias`, `pressed`), não texto visível.

**Achados, por resolver:**

1. ~~Falta a cena do Mestre.~~ **Feita a 08/11** (ver «Ecrã do Mestre» abaixo).
2. ~~**A desgraça e o teste de morte não aparecem à jogadora.**~~ **Resolvido (I0004, 08/11):** ver «Frases de batalha do site» abaixo.
3. ~~**Duas tabelas de perfis gráficos.**~~ **Resolvido (I0004, 08/11):** a arena passou a usar o `AplicadorPerfil` (nó `Perfis` na cena; `Sol` e `Ambiente` nos grupos `sol` e `ambiente`; o corpo das figuras no `figura`). Uma só tabela, guardada pelo teste «Uma só tabela de perfis gráficos». Muda o Baixo da arena: escala 3D de 0,75 para 0,5, como na tabela dos perfis.
4. ~~**A Clareira de prova não tem cena.**~~ **Resolvido (I0004, 08/11):** ver a secção «Clareira de prova» abaixo.
5. `docs/orcamento-perfis.md`, citado pelos perfis, não está no repositório.
6. **Registo da língua:** o cliente fala por «você» («Entre», «Escreva», «Espere», «Sua vez»); o site usa o imperativo de «tu» («aperta», «Atualiza»). Pergunta para o Mestre, pelo Muse.

## REF_18, REF_20 e REF_23 do site contra o cliente (I0004, 08/11/2026)

| REF | O site | O cliente | Pede mudança? |
| --- | --- | --- | --- |
| REF_18 (IBX-287) | Textos visíveis com «aperta» (sai «prime» e «carrega») e a família «quebrar» (sai «partir») | Nenhum texto visível tem «prime», «carrega» nem «partir»: os achados de `grep` são nomes de código (`pressed`, `_carregar_preferencias`, `_rotulo_quebrado`). O cliente não tem frases de instrução com o verbo do botão | **Não.** Fica a regra para as frases novas (desgraças, teste de morte) |
| REF_20 (IBX-290) | Painel ⚙ inutilizável em ecrãs baixos (a 844×390 só 29% visível); passou a folha lateral de duas colunas | O HUD escala por inteiro (`canvas_items` + `expand`, base 1920×1080) e a letra nunca desce de 13 px reais. **Medido no CI** (`testes/medir_painel_config.gd`, Godot 4.7.2): a 844×390 o «Fechar» acaba em 791 de 1080 unidades; a 780×360 em 830; a 1920×1080 em 605. Cabe sempre, sem rolagem | **Não.** A pendência F5-MESTRE-01 (vista do Mestre) não existe aqui porque não há cena do Mestre |
| REF_23 (IBX-295) | Limpeza visual v5: árvores pintadas como arte, chão sem malha xadrez (dither), crista limpa (anel de perto com `fAltAnel = 0,42`); palavra do Mestre «Boa. Perfeito» | A arena do cliente é provisória: chão de cor lisa (`COR_CHAO`, sem textura nem xadrez) e as linhas da grelha táctica; não há árvores, terreno nem crista. A Clareira de prova só tem primitivas | **Não, por agora.** Fica como referência aprovada pelo olho do Mestre para a Clareira final (V2.1). Atenção: a folhagem usa `usar_alpha_hash` (um pontilhado) nas copas que tapam figuras; o Mestre mandou tirar o pontilhado do chão do site, por isso o hash da folhagem tem de lhe ser mostrado antes de ficar |

## Clareira de prova (I0004, 08/11/2026)

**Abrir:** `arte/cenas/clareira_prova.tscn` no editor, ou sem janela pelo teste
`godot --headless --path cliente -s res://testes/abrir_clareira.gd`. Teclas da bancada: 1–4 (horas), P (perfil), C (ciclo), M (medição em JSON).

**O que a cena tem:**

| Nó | O que é |
| --- | --- |
| `ClareiraProva` | `Node3D` com o `clareira_prova.gd`, que monta o resto em código |
| `Ambiente` | `WorldEnvironment` (grupo `ambiente`): céu pelo `ceu_pintado.gdshader`, luz ambiente de cor (o color script escreve-a), neblina leve |
| `Sol` | `DirectionalLight3D` (grupo `sol`), com sombra, a iluminar o céu (`sky_mode` luz e céu) |
| `Camera` | `Camera3D` com o `camera_mesa.gd` (a mesma câmara da arena) |
| `Perfis` | o `AplicadorPerfil`, a mesma tabela que a arena usa |
| `Medicao/Rotulo` | rótulo com perfil, fps, chamadas, primitivas e hora |

Montado pelo script, tudo PLACEHOLDER: chão 44×44 m com textura de ruído, 6 árvores frondosas e 1 gigante, 60 arbustos numa MultiMesh, 6 rochas, 2 tochas sem sombra, 4 figuras de 1,80 m × 1,25 e a besta, com contorno.

**Pontilhado das copas (REF_23):** `USAR_PONTILHADO_COPAS = false` no `clareira_prova.gd`. As copas usam o recorte simples (alpha scissor), sem pontilhado. Ligar o pontilhado (alpha hash) nas copas que tapam figuras é **ponto para o olho do Mestre**: fica desligado até à palavra dele.

**Teste (`testes/abrir_clareira.gd`, no CI):** 22 verificações — a cena carrega e o `_ready` corre; os 5 nós existem; o céu é o shader pintado; os grupos estão cheios (1 sol, 1 ambiente, 5 figuras, 8 folhagens, 1 MultiMesh densa); o perfil médio entra no arranque; nenhuma copa tem pontilhado; as 4 horas-chave aplicam-se; Baixo tira o contorno e põe metade dos arbustos, Alto repõe; o rótulo actualiza-se.

**O que ainda lhe falta:**

1. **Os assets verdadeiros** (V2.1): FICA/LAPIDA, o T1 do chão, a Besta Cristalina, os vagalumes. Tudo o que lá está é placeholder. (Os vagalumes já existem no mapa desde o `99fe93b`, efeito `arte/clima/vagalumes.gd`; a cena de prova continua com os placeholders dela.)
2. **As rampas** (`rampa_<família>.png`): correr o `gerar_rampas.gd` no editor. Até lá, uma rampa genérica.
3. **A máscara de pincel** verdadeira (V0.1): hoje é ruído.
4. **Os shaders nunca foram compilados**: o Godot sem janela usa um renderizador vazio. Falta abrir a cena num computador com GPU (ou no telemóvel) para ver erros de shader e o aspecto.
5. **A medição de FPS** (B3) no Redmi Note 10 Pro, com os 3 perfis: só com o telemóvel.
6. **O olho do Mestre**: a luz das 4 horas, a cor das sombras e o pontilhado das copas.

## Frases de batalha do site (I0004, 08/11/2026)

As frases que a jogadora vê na desgraça, no relógio de morte e no fim são **as mesmas do site vivo**. Vieram do Muse e eu conferi-as contra o `jogo-t1/jogo.js` servido (REF_25, SHA `d022aae4…`): `vlabFraseDesgraca` (linha 1020), o relógio de morte (1083–1090) e o fim (2162–2165).

- **Onde estão:** `hud/frases_batalha.gd` (só texto, sem regra). O `estado.gd` escolhe a frase a partir do que o servidor projeta e emite `frase_batalha`; o `hud.gd` mostra-a no aviso durante 6 s.
- **Desgraça:** «Falha crítica · » + a frase do efeito. A arma é a do último `ataque` de quem falhou. «Perde um quarto da vida que tem agora.» só entra quando vem `perdeQuarto`, ou seja, só para a própria. Jogadora com artigo e no feminino («a Ong», «própria», «dela»); criatura com o nome e no masculino.
- **Relógio de morte (só dela):** ao entrar a morrer, «A Ong caiu — a batalha continua à volta dela.»; depois de cada `teste_morte`, o `estadoMorte` seguinte diz se foi «aguenta-se» (mais um sucesso) ou «piora visivelmente» (mais uma falha). A Party nunca vê a CD nem os números.
- **Fim:** morte, estabilizada e vitória. A frase de vitória não estava na lista do Muse: copiei-a do mesmo `jogo.js` (linha 2162).
- **Testes:** 18 de texto exacto contra as frases do site e 9 a partir de eventos (no `rodar_testes.gd`). O cliente está em 73/73.

**Duas diferenças conscientes:**

1. **Sem «Aperta Recomeçar para jogar outra vez.»** O site acaba as frases de fim com isto, mas o cliente não tem o botão Recomeçar, e o texto só promete o que a casca faz (a regra da REF_14). A cláusula está guardada em `CLAUSULA_RECOMECAR`; entra mudando `HA_BOTAO_RECOMECAR` para `true` quando o botão existir.
2. **«Estabilizada» como fim:** no site, estabilizar acaba a batalha; o servidor não a acaba (o `desfecho` só é `vitoria` ou `morte`), por isso a frase de fim estabilizada fica pronta mas não sai. É a pergunta 7 ao Mestre («Estabilizada é derrota?»).

**Tratamento:** as frases usam «tu», como no site. A pergunta tu/você está com o Mestre.

## Ecrã do Mestre (JV3.1, I0004, 08/11/2026)

O desenho foi aprovado com emendas pelo Muse (Notion: «JV3.1 — Ecrã do Mestre no cliente: desenho aprovado com emendas (rascunho 0.2)»). O código está em `cenas/mestre/`:

| Ficheiro | O que faz |
| --- | --- |
| `mestre.tscn`, `mestre.gd` | A cena. Recusa abrir para quem não é Mestre e volta ao lobby. À esquerda fica a arena 3D; à direita a folha do Mestre, em duas colunas: a coluna 1 é fixa (cartão activo com os botões, fila, sala, alertas, encolher); a coluna 2 tem abas que rolam por dentro. O aviso da 1.ª entrada aparece uma vez só. Nada se decide por tempo |
| `modelo_mestre.gd` | Funções puras: o texto das figuras, do ambiente, dos cartões e dos pontos de «voltar», e o comando de cada botão. A frase que a Party vai ler sai das frases do site |
| `textos_mestre.gd` | As palavras visíveis: as do site (Confirmar, Voltar, Registo da batalha, Exportar registo…) e a regra da casa. Inclui o `TODO(N4-TERMINAR)`: terminar ou recomeçar a batalha **não existe** até a resposta N4 do Mestre |
| `arena_mestre.gd` | A arena 3D num SubViewport, com a câmara da mesa. Mostra todas as figuras colocadas e um anel na figura da vez; destaca as casas que o servidor mandou e diz que casa se tocou |
| `aba_agir.gd` | O modo H10 da criatura da vez (MASTER_MODE). Mover, atacar e as acções vêm das ROOM_OPTIONS do servidor e saem como MASTER_ACT |
| `aba_mesa.gd` | Procurar fichas, «Guardar a mesa» (MASTER_LOBBY_SET), «Começar a batalha» com 2.º toque (MASTER_START) e «Colocar» a ficha numa casa (MASTER_PLACE, uma de cada vez) |
| `aba_registo.gd` | «Exportar registo» (MESTRE-ONLY no nome) e «Voltar até aqui». Os pontos vêm do servidor (L8). Escolher o ponto só pergunta; só o botão de confirmar o manda |

**Privacidade (segunda tranca):** `rede.gd` não guarda nenhum `MASTER_*` e `estado.gd` não guarda o bloco `mestre` fora do lugar do Mestre. A prova é `testes/canario_privacidade.gd`, que também varre o código.

**Testes no CI**, todos com mensagens reais do servidor (`servidor/dados-exemplo/mesa-mestre.json`):
- `abrir_mestre.gd`: recusa noutro papel, os 4 cartões, nada por tempo, a lista do «Escolher outra», as emendas 1 e 2.
- `pecas_mestre.gd`: arena 3D, «Voltar até aqui», aba Mesa, aba Agir, «Jogo eu» → aba Agir.
- `canario_privacidade.gd`.
- `medir_mestre.gd`: F5-MESTRE-01 a 844×390, 780×360 e 1920×1080.
- Os comandos que os testes montam são conferidos contra os schemas (`protocolo/ferramentas/validar-mensagens.py`).

**Lacunas fechadas depois (08/11, à tarde):**
- **L10:** «Escolher outra» no cartão de IA abre a aba Agir em modo de troca; a acção escolhida sai como MASTER_APPROVE editar {acao}.
- **L6 (D4):** numa marcha pura, o primeiro botão do cartão de IA é «Continuar a rodada»; a aba Agir diz quando as marchas desta rodada estão livres.
- **L9 (C-28):** o selo TESTE aparece na linha da sala; as estatísticas aparecem na aba Registo.
- **L5 (D5):** «Montar esquema» na aba Mesa junta as casas, e «Colocar o esquema» manda-as em série, cada uma depois do recibo da anterior.

**Ponta a ponta:** `testes/e2e_mestre.gd` faz de Mestre pela ligação de verdade, contra o servidor Node e uma jogadora Node (job `ponta-a-ponta` do CI).

**Por fazer:**
- Terminar ou recomeçar a batalha (N4).
- Os marcadores 3D definitivos (Plano B).
- Confirmar com o Muse a leitura da D4 (L6) e da C-28 (L9).

## Ordem 6 do CM-000009 — decisões do Mestre ao ecrã do Mestre (JV3.1), 09/11/2026

- **Decisão 9 — forma «você»:** todos os textos visíveis passam de «tu» a «você», como o site na REF_30 («Aperte», «A sua vez», «Escolha outra vez», «Atualize a página», «Entre com o nome da sua personagem…»). A nota «Tratamento: as frases usam «tu»» acima fica superada.
- **Decisão 4 — estabilizada (Q4, site REF_31):** estabilizar já não é fim. A frase é a do site: «A Ong caiu, mas estabilizou — ela volta com 1 de Vida e fica caída, sem lutar, até receber uma cura. A cura soma por cima desse 1.» (`Frases.estabilizou`, sai no `estado` dela depois do `teste_morte`). `Frases.fim_estabilizada` saiu; a nota «Estabilizada como fim» acima fica superada.
- **Decisão 1 — cartão de desgraça do monstro:** o cartão do ecrã do Mestre já era genérico (nome, género e frase a partir da figura do cartão); serve o monstro sem mudança.
- **Decisão 10 — câmara livre do Mestre (site REF_29):** `cenas/mestre/camara_livre.gd` (a mecânica do museu, valor a valor: olhar 0,0045 rad/px, andar 4,2 u/s, vertical 3,0 u/s, Shift ×2,2, 1×/2×/4×, dt preso a 0,08, bordas da arena + 3, altura 0,4–12) e `cenas/mestre/controlos_camara_livre.gd` («Entrar na câmera livre», manípulo, ▲▼ de segurar, «⟲ Voltar à câmera do jogo», dica; WASD/setas, E/Q, PageUp/PageDown). Só o ecrã do Mestre a constrói; a câmara da mesa fica congelada enquanto a livre está activa. Testes em `pecas_mestre.gd`; a Party nem a constrói (conferido no mesmo teste).
- **Decisão 2 — sem aparelho privilegiado:** os controlos da câmara livre usam os tamanhos do site em px REAIS e o `medir_mestre.gd` confere-os nas três janelas (dentro do tabuleiro, toque ≥ 44 px reais, nenhum tapa outro).

## Ordem 12 do CM-000009 — narração da caída atingida (09/11/2026)

Paridade da auditoria da ordem 10 (REF_35 do site). A mecânica não muda: golpe que acerta na heroína já a morrer soma +1 falha, e isso vem do motor (`vlab-completo.js`). O que faltava era a narração.

- **No site** (`jogo.js`, ramo `'falhaDeMorte'` da vez da IA e do golpe de oportunidade): narra «{monstro} acerta a Ong caída — ela piora visivelmente.» / «{nome} golpeia-a de oportunidade — ela, caída, piora visivelmente.» e regista `falha-de-morte-por-golpe` com os contadores. A decisão é contra a fase e as falhas **antes** do golpe: só se ela já estava `aMorrer` e as falhas subiram; a morte (`morteAdjudicada`) e a queda nova não entram.
- **No JV** o servidor não emite `estado` neste caso (a Vida fica a 0 e o visível fica «caida»), por isso o cliente ficava calado. A falha nova só chega ao Mestre no próprio `ataque`, em `soMestre.soDoMestre.alvoDepois.estadoMorte` (contrato fixado em `servidor/testes/ordem12-caida-atingida.test.mjs`).
- **Construído só no ecrã do Mestre** (`cenas/mestre/`; o lugar da jogadora nunca o carrega): `modelo_mestre.gd` guarda um espelho do `estadoMorte` por figura (a vista + o que os eventos `estado`/`ataque` trazem entre vistas) e compara-o com o `ataque` (`falha_por_golpe`), com as mesmas condições do site. A frase vai ao alerta do Mestre e fica na secção nova «Narração (só o Mestre)» da aba Registo, com a linha «Falha de morte por golpe: …, por … (de oportunidade) — sucessos s, falhas f.» O mesmo evento repetido não narra outra vez (o espelho já subiu).
- **Frases:** as do site, com o nome dela em vez de «-a» (a mesa pode ter mais de uma heroína) e «acerta» no lugar do verbo próprio de cada monstro (o JV não tem `verbos.acerto`). O núcleo «piora visivelmente.» é o mesmo.
- **Testes:** `pecas_mestre.gd`, secção «caída atingida» (golpe da vez, repetido, de oportunidade, golpe que mata, queda nova, `estado` do teste de morte, monstro atingido, ataque sem soMestre).
- **Omisso registado, sem mudança:** como não sai `estado`, o `propria.estadoMorte` da própria jogadora fica atrás até ao próximo teste de morte (que força o `estado`). A Party não mostra contadores, por isso nada se vê; fica para palavra do Mestre se a jogadora deve ouvir a frase do relógio («A Ong, caída, piora visivelmente.») também no golpe.

## Ordem 13 do CM-000009 — raio e fogo, verbo do golpe, export com a narração (10/11/2026)

- **Raio e fogo (dívida E1; regras no servidor, `nucleo/ambiente.js`).** Aba Ambiente do Mestre: as linhas do painel ganham a chuva, os raios, o raio à espera, as casas a arder com o combustível e quem arde; por baixo, os botões do clima (a chuva vem do clima: «Chuva» = pouca, «Tempestade» = forte), −1 h / +1 h, «Ligar/Desligar os raios» e «⚡ Raio agora» (com a frase do site «A tempestade junta-se — o raio cai no começo da rodada seguinte.»; apagado quando o servidor recusaria). A arena do Mestre e a da jogadora pintam as casas a arder. O raio, o tick do fogo e quem se apaga narram-se ao Mestre (alerta + «Narração (só o Mestre)» com a linha dos números: origem, dano sem RD, combustível, 1d8). A Party recebe as frases do site (`hud/frases_batalha.gd`: «Um raio atinge a Ong em cheio — ela fica a arder.», «… está a arder — o fogo morde.», «A chuva apaga a casa — e o fogo de …», «… sai da casa em chamas — a chuva apaga o fogo dela.») e o número do dano só a quem o sofreu; o fogo fica em `Estado.fogo`.
- **Verbo do golpe por monstro (omisso 2 da ordem 12).** A frase da caída atingida usa o verbo da ficha do monstro (`verbos.acerto`, na vista do Mestre): «Orc desferiu o machado a … caída — ela piora visivelmente.»; sem verbos, «acerta». A frase do golpe de oportunidade é a própria do site. Nenhuma mecânica muda.
- **«Exportar registo» com a narração (omisso 3 da ordem 12).** O ficheiro passa a ser `{formato: "registo-mestre/1", marca: "MESTRE-ONLY", registo, narracao}`: `registo` é o `MASTER_EXPORT.conteudo` do servidor INTACTO (texto assinado; o restauro precisa dos mesmos bytes) e `narracao` é a secção de narração deste ecrã, da mais antiga para a mais nova (caída atingida, raio, fogo).
- **Testes:** `pecas_mestre.gd` («verbo do golpe por monstro», «ambiente: raio e fogo», «Exportar registo com a narração»; os comandos do painel vão à conferência dos schemas) e `rodar_testes.gd` («Raio e fogo na Party»).

## Ordem 14 do CM-000009 — narração da falha do monstro (10/11/2026)

- **Falha do monstro com o verbo da ficha (omisso 4 da ordem 13; site `jogo.js` atacarIA, série de oportunidade e cartão em modo «monstro»).** Só no ecrã do Mestre, a partir do que o servidor já lhe manda (nenhuma mudança no servidor nem no protocolo):
  - **vez do monstro:** o `ataque` de uma criatura com `erro` narra «Orc tentou desferir o machado a Ong e falhou.» (`verbos.falha` da ficha; sem verbos, o do site: «tentou atacar»); o golpe de oportunidade, «Lobo tenta golpeá-la de oportunidade e falha.». Na falha crítica a frase espera pelo evento seguinte: a `desgraca` do mesmo atacante (journalSeq + 1) junta-lhe a frase dela («… e falhou. A arma (machado) caiu-lhe da mão.»), qualquer outro evento ou a vista seguinte fecha-a com «O golpe correu mal.» (o «Não acontece nada»). Vai ao alerta e à «Narração (só o Mestre)» com a linha «Ataque falhado: Orc contra Ong (de oportunidade) — falha crítica: …», e por isso também ao «Exportar registo».
  - **cartão de desgraça de um monstro:** a primeira linha passa a ser a da falha («Orc tentou desferir o machado a Ong e falhou.»; no golpe de oportunidade «Orc tentou golpeá-la de oportunidade ao sair e falhou.»), com o alvo e a oportunidade lidos do cartão interno da vista. O cartão da heroína fica como era (o site não o enquadra).
  - A Party não recebe esta frase: os verbos só vão na vista do Mestre e a Party do JV não narra os golpes dos monstros (nem o acerto). Omisso registado para palavra do Mestre.
- **Testes:** `pecas_mestre.gd` («falha do monstro com o verbo da ficha»; o «Exportar registo» passa a conferir também a falha).

## Ordem 15 do CM-000009 — título do cartão de oportunidade, apagar o fogo, nomes legíveis (10/11/2026)

- **Parte C — o cartão do Mestre diz «de oportunidade» no título** (palavra do Mestre, 2026-11-10). O cartão de desgraça de um ataque de oportunidade passa a ter o título «Ataque de oportunidade · falha crítica» (`Textos.TITULO_OPORTUNIDADE`, `Modelo.titulo_cartao`). O marcador vem do `ataqueDeOportunidade` do cartão interno da vista do Mestre. O `MASTER_CARD` não muda, nem a mecânica. Os outros cartões ficam como eram. Responde ao omisso 4 da ordem 9. Testes em `pecas_mestre.gd`: o título, os outros cartões, e o ecrã mostra-o em 2 linhas no máximo (`LINHAS_TITULO`).
- **Parte D — «Apagar o fogo»** (palavra do Mestre; site `rfPodeApagarFogo`). Quando o servidor oferece `apagar_fogo` (a arder, fora do fogo, sem chuva), a gaveta do Mover tem o botão «Apagar o fogo», que manda a intenção. O Mover abre mesmo sem casas para andar. No site o botão está na faixa base; aqui fica na gaveta do Mover porque a barra continua só com Ataque · Mover · Consumível · Encerrar (regra do Mestre) e é o movimento que paga. Mudar de sítio precisa da palavra do Mestre. A frase da mesa é a do site, «A Ong pára e apaga o fogo do corpo — isso gasta o movimento desta vez.» (`Frases.fogo_apagado`, `porque` `seco`). A narração do Mestre diz «sem chuva, gastou o movimento a apagar-se». Testes: `hud_acoes.gd`.
- **Parte F — os nomes das figuras juntas já não se sobrepõem.** `cenas/comum/nomes_sem_sobrepor.gd`: a cada quadro, projecta a caixa de cada nome (Label3D) pela câmara activa. Quando duas se tocam, sobe a de trás (a mais acima no ecrã) até ficar por cima da outra, com 4 px de folga. Só muda a altura do nome: a figura, a casa, a mecânica e o layout medido dos cartões ficam iguais. Funciona com a câmara da mesa (Fixa, 360°, panorama, zoom) e com a câmara livre. Usam-no a arena do Mestre (`arena_mestre.gd`, `arrumar_nomes()`) e a da jogadora (`arena.gd`).
  - Provas: `pecas_mestre.gd` («nomes das figuras juntas»: nenhuma caixa toca outra; pelo menos um nome subiu; as figuras ficam na casa) e `foto_mestre.gd` (nas fotos 1, 2 e 3 confere que nenhum nome toca outro, e as fotos novas vão para o ramo `i0004/fotos-mestre`).
  - A arena da jogadora usa o mesmo arrumador, mas não tem foto própria.

## Ordem 24 do CM-000009 — primeira varredura do cliente (11/11/2026)

- **V19 — a intenção à espera do Mestre que o servidor restaurado já não conhece.** `rede/fila_intencoes.gd`: o `RECEIPT_QUERY` que responde `DESCONHECIDA` a uma intenção `AGUARDANDO_MESTRE` (servidor restaurado de um journal sem o fim) reenvia o MESMO texto, como numa `DESCONHECIDA`; antes a fila ignorava-a e a barra ficava trancada para sempre. Prova: `testes/rodar_testes.gd`, «AGUARDANDO_MESTRE que o servidor restaurado não conhece» (falhava antes: 109 de 112). O resto da varredura e o que foi lido sem achados estão no README do servidor, secção «Ordem 24».

## Ordem 25 do CM-000009 — segunda tranche da varredura do cliente (11/11/2026)

Lidos contra os schemas e o contrato: `hud/hud.gd`, `hud/frases_batalha.gd`, `cenas/arena/arena.gd`, `cenas/mestre/arena_mestre.gd`, `cenas/mestre/textos_mestre.gd`, `cenas/comum/marcador_figura.gd`, `rede/uuid.gd`. **Nenhum achado para corrigir**; nenhum código do cliente mudou nesta ordem. Registado, sem correcção: **N25-2** — os tipos `cura`, `acao`, `ia`, `erro_motor`, `escala` e `recomeco` não têm nome no `NOME_EVENTO` (`textos_mestre.gd`) e aparecem crus na lista dos pontos de «voltar» do Mestre; dar-lhes nome é texto do ecrã, fica para quem o escreve. **→ Decidido pelo Mestre (11/11/2026) e feito na ordem 27:** «Cura», «Ação», «Ação do monstro», «Erro do motor», «Escalada», «Recomeço». O detalhe está no README do servidor, secção «Ordem 25».

## Ordem 26 do CM-000009 — terceira tranche da varredura do cliente (11/11/2026)

- **V22 — a pesquisa do Mestre saía fora do schema com mais de 64 caracteres.** `cenas/mestre/aba_mesa.gd`: o `MASTER_SEARCH.texto` tem `maxLength` 64, mas «Procurar» mandava o campo inteiro. Agora corta aos 64 caracteres depois de tirar os espaços (`MAX_PROCURA`), que é o que o servidor já pesquisava; a pesquisa curta sai igual. Prova: `testes/pecas_mestre.gd`, «V22: …» (falhava antes: 174 de 176).
- Registado, sem correcção: **N26-2** — o `ROOM_JOIN` pode sair fora do schema com o que se escreve no lobby (senha vazia, PIN que não é de 6 a 32 dígitos, nome acima de 64, senha acima de 128). Recusar no aparelho obriga a escolher o texto do aviso: fica para a palavra. O detalhe e o que foi lido sem achados estão no README do servidor, secção «Ordem 26».

## Ordem 27 do CM-000009 — N25-2 e quarta tranche da varredura (11/11/2026)

**N25-2 feito** (palavra do Mestre, 11/11/2026): no `NOME_EVENTO` (`cenas/mestre/textos_mestre.gd`), `cura` → «Cura», `acao` → «Ação», `ia` → «Ação do monstro», `erro_motor` → «Erro do motor», `escala` → «Escalada», `recomeco` → «Recomeço» (ç U+00E7, ã U+00E3, conferidos nos bytes). Tipo desconhecido continua cru. Com estes, todos os tipos do `ROOM_EVENT` `paraMestre` têm nome. Teste em `testes/pecas_mestre.gd` (177/185 antes, 185/185 depois).

**Quarta tranche da varredura** (outro ângulo: o que o servidor passou a fazer nesta ordem e os nomes de campo lidos pelo ecrã do Mestre): `project.godot` (autoloads `Rede`/`Estado`, cena principal), as `.tscn`; todos os nomes de campo lidos em `modelo_mestre.gd`, `mestre.gd`, `aba_*.gd` e `arena_mestre.gd` conferidos contra as propriedades dos schemas `protocolo/v2` (os que não estão no schema vêm de objectos livres: `soMestre`, cartão interno, figura do Mestre); todos os envios do `rede.gd` só saem em `NA_MESA` (depois do `ROOM_WELCOME`) — o cliente nunca manda nada sem lugar, por isso o travão novo do servidor (N25-1, fecho 1008 ao 5.º `sem_lugar`) nunca o apanha; o aviso do motor com `motorGravado`/`motorAgora` `null` (agora possível, N23-1) vai aos alertas uma vez (chave própria). **Nenhum achado para corrigir.**


## Ordem 28 do CM-000009 — quinta tranche da varredura (12/11/2026)

Lidos: `cenas/lobby/lobby.gd`, `cenas/mestre/aba_agir.gd`, `cenas/mestre/aba_registo.gd` e, no `estado/estado.gd`, as mudanças de fase que não passam pelo lobby («voltar» a um ponto do lobby, «Recomeçar» depois do fim, escala, pausa no lobby e em combate, sala de espera). **Nenhum achado para corrigir**; nenhum código do cliente mudou nesta ordem. Registado, sem correcção: **N28-2** — a aba «Agir» do Mestre não tem botão para as `curas` que o servidor oferece à criatura da vez (o `MASTER_ACT {curar}` é aceite); hoje nenhuma criatura das fichas tem cura. Fazer o botão é escolher o texto dele: fica para a palavra. O detalhe está no README do servidor, secção «Ordem 28».

## Ordem 29 do CM-000009 — sexta tranche da varredura (12/11/2026)

- **V25 — o recibo de um comando do Mestre perdido na queda da ligação trancava o cartão.** `cenas/mestre/mestre.gd`: um comando do Mestre fica em `_em_voo` até ao recibo, e enquanto houver um em voo os botões do cartão estão desligados («A enviar…») e o esquema de colocação (L5) espera. Se a ligação caía depois do envio, o recibo perdia-se e nada o pedia de novo: os botões do cartão ficavam desligados até ao fim da sessão (o cartão aberto trava a vez) e o esquema parado. É a V19 da jogadora, no ecrã do Mestre. Agora, ao voltar à mesa, o ecrã pergunta pelos ids em voo com o `RECEIPT_QUERY` que já existe (o servidor responde aos `cmdId`/`intentId` do Mestre — `sala.js`, `tratarConsulta`); o recibo que volta destranca como sempre (`RECUSADA` com o alerta de recusa de sempre). `DESCONHECIDA` (o servidor não o tem: não foi aplicado) também destranca, sem alerta; no esquema conta como não feita: o esquema pára e a colocação fica na lista, como numa recusa (texto que já existia). Nenhuma mensagem nova, nenhum texto novo, nada muda para a Party. Prova: `testes/pecas_mestre.gd`, «V25: …» (falhava antes: 189 de 194).
- Lidos sem mais achados: `cenas/mestre/modelo_mestre.gd` inteiro (os valores comparados com os enums dos schemas e do servidor: `resultado` do ataque, `decisao` do `cartao_fechado` e das estatísticas, `origem` do raio, `porque` do apagado e da casa extinta, `motivo` do `MASTER_ALERTA`; os comandos de cada botão do cartão contra `MASTER_APPROVE`/`MASTER_CONFIRM_DICE`), `cenas/mestre/aba_mesa.gd` além da pesquisa (`MASTER_LOBBY_SET`, `MASTER_START` com segundo toque, `MASTER_PLACE` e o esquema em série) e o resto do `mestre.gd` (escala, fim, ambiente, escolhas, aviso da primeira entrada). O detalhe da varredura do servidor está no README do servidor, secção «Ordem 29».

## Ordem 30 do CM-000009 — sétima tranche da varredura (12/11/2026)

A correr em vez de ler: a `Rede` (`rede/rede.gd`, com o `estado/estado.gd` e a `fila_intencoes.gd`) e o ecrã do Mestre contra o servidor de verdade a cortar a ligação de todas as maneiras que o adaptador corta (fechos 1000/1001/1002/1003/1007/1008/1009/4001, FIN sem quadro, RST, recibo perdido, intenção perdida antes de aplicar, e o 4002 para a jogadora). A jogadora voltou sempre à mesa, consultou os recibos em voo, reenviou o mesmo `intentId` só no `DESCONHECIDA`, e parou no 4002; o Mestre voltou sempre, sem comando preso em voo. **Nenhum achado para corrigir**; nenhum código do cliente mudou nesta ordem. Os guiões ficaram fora do repositório; o detalhe e os números estão no README do servidor, secção «Ordem 30».

## Ordem 31 do CM-000009 — oitava tranche da varredura (12/11/2026)

A correr em vez de ler, com o servidor a morrer: a `Rede` e o `Estado` de verdade (jogadora e ecrã do Mestre) contra o servidor real com journal em disco, morto (`SIGKILL`) e reaberto do ficheiro a cada 3 a 7 s. Com o servidor de `facae6c`, o Mestre ficava com todos os comandos recusados («O tabuleiro mudou») depois do primeiro restauro — defeito do servidor (V28), corrigido nesta ordem. Com a correcção: o Mestre voltou à mesa 11 vezes em 10 mortes, 51 comandos, nenhuma recusa, nada preso em voo; a jogadora voltou 10 vezes em 9 mortes, 64 intenções todas aplicadas, nenhuma presa. **Nenhum achado no cliente**; nenhum código do cliente mudou nesta ordem. Os guiões ficaram fora do repositório; o detalhe está no README do servidor, secção «Ordem 31».

## Ordem 32 do CM-000009 — nona tranche da varredura (12/11/2026)

A correr em vez de ler, agora pela ressincronização: a `Rede` e o `Estado` de verdade da heroína (Godot 4.7.2, cópia fora do repositório) atrás de um proxy TCP que o supervisor corta a meio da batalha, contra o servidor real (adaptador + sala no mesmo processo), enquanto um bot Mestre faz «voltar», «mudar a escala», «terminar»/«recomeçar», pausa e retomada — sobretudo com ela em baixo. Nos momentos quietos, a vista que o `Estado` tem (fase, pausa, escala, figuras e visível, Vida e PA da própria) compara-se com o snapshot da verdade. Com o servidor de `92b414b` o `Estado` ficava com o mundo velho depois de uma escala ou de um «voltar» perdidos — defeitos do servidor (V29-V31), corrigidos nesta ordem. Com a correcção: 9 sementes × 15 quedas, 279 conferências (cada volta e cada ciclo ligado), 120 voltas com snapshot, **nenhuma divergência**. Lido também o ecrã do Mestre (`mestre.gd`: o registo monta-se com os eventos que a `Rede` entrega; o mundo vem da `MASTER_VIEW`): foi isso que fixou a regra do servidor por papel (o Mestre continua a receber os eventos do intervalo). **Nenhum achado no cliente**; nenhum código do cliente mudou nesta ordem. Os guiões ficaram fora do repositório; o detalhe está no README do servidor, secção «Ordem 32».

## Ordem 33 do CM-000009 — décima tranche da varredura (12/11/2026)

O caminho das intenções da jogadora: o que o HUD e a arena mandam, com que revisão, e o que fazem com o recibo e com a recusa. O `testes/hud_acoes.gd` tem agora uma parte que monta a arena e liga a `Rede` a um servidor WebSocket local (loopback, `TCPServer` + `WebSocketPeer.accept_stream`, dentro do próprio teste), para ver o que sai mesmo pelo fio. **2 achados corrigidos com teste que falhava antes:**

- **V33 — o movimento do «Sair c/ segurança» saía com o recibo de outra acção.** `cenas/arena/arena.gd`: a arena manda primeiro o Desvincular e guarda o movimento (`_mover_depois`) para quando o recibo dele vier `APLICADA`. Mas soltava-o com **qualquer** recibo novo, e a recusa do servidor chega como `ROOM_REJECT` (`Rede.recusa_recebida`), que a arena não ouvia: com o Desvincular recusado (p. ex. «O tabuleiro mudou»), o movimento ficava guardado e saía com o recibo da acção seguinte que ela fizesse — ela andava sozinha para a casa de antes. Agora a arena guarda o `intentId` do Desvincular: só o recibo dele solta o movimento, e a recusa dele deixa-o cair. O caminho normal (Desvincular aceite → o movimento segue, com a revisão nova) é o teste de controlo. Prova: `testes/hud_acoes.gd`, «ordem 33: o movimento do «Sair c/ segurança»…» (falhava antes: 28 de 29).
- **V34 — o «Correr» recusado ficava pendurado.** `hud/hud.gd`: o pedido de Correr (`_correr_pedido`) só se largava num recibo; com o Correr recusado (`ROOM_REJECT`), o recibo `APLICADA` da acção seguinte marcava «A correr ✓», empurrava para o modo Mover e dizia «Você corre — pode andar até N m» sem ela ter corrido. Agora a recusa larga o pedido (só há uma intenção em voo de cada vez: o botão só liga sem nenhuma). Prova: `testes/hud_acoes.gd`, «ordem 33: «Correr» recusado não fica pendurado» (falhava antes: 30 de 32).

Lido sem mais achados: o envio das intenções (`arena.enviar_acao` com a `Estado.revisao`; casas e alvos só das `ROOM_OPTIONS` da revisão corrente; ataque com `alvoId` + `arma` da opção; o aparelho nunca manda `dadosFisicos`), os botões do HUD só ligados na mesa, sem pausa, sem intenção em voo e sem intenção à espera do Mestre, e o ecrã do Mestre (recibo e recusa pelo mesmo `comando_respondido`, com o id). Suites (Godot 4.7.2, cópia fora do repositório): `hud_acoes` 32/32, `abrir_scripts` 33 sem falhas, `rodar_testes` 112/112, `pecas_mestre` 194/194, `abrir_mestre` 51/51, `canario_privacidade` 10/10. A varredura do servidor desta ordem está no README do servidor, secção «Ordem 33».

## Ordem 34 do CM-000009 — o pacote da bancada (12/11/2026), do lado do cliente

**N26-2 — o `ROOM_JOIN` valida-se no aparelho, antes de enviar.** `rede/validar_entrada.gd` (novo) tem os limites do schema e as dicas adoptadas pela bancada: nome 1–64 caracteres (`String.length()` conta caracteres, não bytes: 64 letras com acento valem 64), senha 1–128 (vazia não envia), PIN a casar exactamente `^[0-9]{6,32}$` (só os algarismos 0–9; nem espaços, nem algarismos de outra escrita). No lobby (`cenas/lobby/lobby.gd`), enquanto um campo está fora: o botão de entrar fica inactivo, o campo fica marcado (moldura) e a dica aparece debaixo desse campo, enquanto ela escreve — «PIN: só números, 6 a 32», «Nome: até 64 letras», «Falta a senha», «Senha: até 128 letras». O Enter no campo não fura o botão inactivo, e o que ela escreveu fica no campo para corrigir. A `Rede` é a última porta do aparelho: `entrar`/`entrar_mestre` com um campo fora não ligam nem enviam (0 mensagens, 0 tentativas gastas) e voltam a pedir a entrada. O PIN deixou de ser aparado antes de sair (um espaço é um campo fora, não um PIN certo). Escolha desta ordem, dentro da sentença: os campos vazios também mostram a dica (o nome vazio mostra «Nome: até 64 letras», a única dica do nome que a bancada adoptou). Testes novos no `rodar_testes.gd` (validador, `Rede` e formulário do lobby): 113/115 antes, 138/138 depois. A rede de trás do servidor está no README do servidor, secção «Ordem 34».

**N26-1 — a pesquisa do Mestre: 64 caracteres no campo, com contador.** Na aba Mesa (`cenas/mestre/aba_mesa.gd`) o campo de pesquisa tem `max_length` 64 (caracteres, não bytes) e um contador à vista ao lado («12/64», `Textos.CONTADOR_PROCURA`): a escrita pára aos 64. «Procurar» com o campo vazio (ou só com espaços) não manda nada — o servidor recusa a pesquisa vazia (`ERRO formato`) e já não lista tudo com `''`; o que está no campo sai aparado e inteiro (nada se corta). A recusa do servidor é a rede de trás (README do servidor, «Ordem 34», item 2). Testes: `pecas_mestre.gd` 194 → 200 (antes: o vazio saía e o contador não existia); o ponta-a-ponta (`e2e_mestre.gd`) passou a escrever «orc» no campo antes de «Procurar», como o Mestre.

**N27-2 — o aviso do motor diz qual versão mudou, em palavras simples.** O ecrã do Mestre (`mestre.gd`, `texto_aviso_motor`) traduz cada nome de `quaisDiferem` (evento `aviso_motor` ou `avisoMotor` da vista): `vlabSha` → «o motor (VLAB) mudou», `dmgVersao` → «a versão de dano mudou», `levelupSha` → «a versão de subida de nível mudou» (`Textos.MOTOR_MUDOU`). Se diferem dois ou três, vão todos de uma vez, num alerta só («Sala restaurada com outra versão do motor — o motor (VLAB) mudou e a versão de subida de nível mudou. «Recomeçar» não vai funcionar.»). O hash cru nunca vai ao ecrã (fica no registo do servidor); sem o campo (evento de um journal antigo) fica o texto de sempre. Testes: `pecas_mestre.gd` 200 → 207.

**N32-1 — os avisos que o Mestre perdeu chegam num só bloco.** O ecrã do Mestre (`mestre.gd`) recebe o `MASTER_ALERTAS` (vem com a `MASTER_VIEW`) e mostra **um bloco**, por cima do tabuleiro: primeiro «perdidos por limite: N» (se houve perdas), depois «N avisos enquanto estavas fora:» e um aviso por linha, com a hora deste aparelho («21:05 — Muitas entradas erradas (ip).»); a lista rola se for comprida; **um toque** («Fechar») fecha-o — nunca uma janela por alerta (um bloco novo com o anterior ainda aberto junta-se a ele). Cada alerta confirma-se ao servidor por id (`Rede.confirmar_alertas` → `MASTER_ALERTA_ACK`), o do bloco e o que chega ao vivo; o duplicado (a ligação caiu antes da confirmação) resolve-se pelo id em `Rede.alertas_vistos` (fica na `Rede`, não na cena: a cena do Mestre fecha e reabre quando a ligação cai) — não volta a aparecer, mas confirma-se outra vez. A `Rede` só entrega o bloco no lugar do Mestre (privacidade, §7). Testes: `pecas_mestre.gd` 207 → 223.

## Ordem 35 do CM-000009 — a intermitência da ponta a ponta (13/11/2026)

**A falha:** a ponta a ponta falhou uma vez no CI e passou na repetição (run 43342487508, commit `fe12d46`, tentativa 1, motor falso). Falhou «a vista depois do «voltar» chegou (tempo esgotado)»: o Mestre ficou 30 s com a vista de antes do «voltar».

**A causa:** o limite do aparelho, 10 envios por segundo (§2, `Rede._dentro_do_limite`), deitava fora o pedido da `MASTER_VIEW` sem aviso, e o ecrã do Mestre não o voltava a pedir.
- **A rajada:** nessa corrida o lobby andou 0,2 s mais depressa («Guardar a mesa» em 0,1 s, contra 0,3 s nas três corridas boas). Entre a entrada do Mestre e o pedido da vista que sai 0,25 s depois do `revertido`, couberam 10 envios em menos de 1 s:
  - VIEW de abertura, SEARCH, LOBBY_SET e VIEW;
  - START e VIEW;
  - PLACE e VIEW;
  - APPROVE e SUPERVISOR «voltar».
- **O pedido perdido:** o pedido da vista era o 11.º envio. `pedir_vista_mestre()` não dizia se tinha saído e o temporizador de 0,25 s (`mestre.gd`, `_process`) não tinha nova tentativa.
- **Porque ficou assim:** depois do «voltar» não chega mais nenhum evento, por isso nada voltava a armar o pedido. O mesmo podia acontecer ao Mestre de verdade, depois de uma rajada de toques.

**A correcção:**
- `Rede.pedir_vista_mestre()` devolve se o pedido saiu.
- O ecrã do Mestre (`_pedir_vista_agora`) volta a armar o pedido daqui a 0,25 s quando ele não saiu (o limite, ou fora da mesa), até sair. Vale ao abrir, depois de cada evento ou recibo, e no botão «Atualizar».
- Uma função de pedido que não responde (`null`, as dos testes de ecrã) conta como saída.

**O teste endurecido:**
- **`testes/e2e_mestre.gd`:** logo a seguir ao «voltar» ter saído, a janela de 10 envios/s fica cheia de propósito, sem enviar nada. O caso que antes dependia do relógio acontece agora em todas as corridas.
  - A vista nova tem de chegar mesmo assim.
  - Verificação nova: o pedido esperou pela janela e voltou a ser feito, mais de 1 s depois. A ponta a ponta passa a ter 17 verificações (eram 16).
- **`testes/abrir_mestre.gd`:** com a janela cheia, a `Rede` diz que o pedido não saiu e não gasta mais nada da janela. O pedido que não sai volta a ser feito até sair, ao abrir e depois de um evento. São +6 verificações (57).
- **A prova:** com só os testes (commit `96c4c3d`), as três verificações novas do `abrir_mestre.gd` falharam no CI (run 43412302437). Depois da correcção, passam.
