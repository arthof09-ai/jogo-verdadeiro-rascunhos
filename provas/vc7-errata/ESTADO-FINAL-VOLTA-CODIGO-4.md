# ESTADO-FINAL — VOLTA DE CÓDIGO 4 (F137 + Plano 2 F5, núcleo decidido)
PC: PC do cunhado, conta 1, 2026-12-08. Ramo `fable/integracao-50`: de `2e9f1fa` a **`1824bb6`** (8 commits). Cada item teve fetch, rebase e push próprios; o remoto nunca divergiu. A `main` não foi tocada (continua em `2383737`). Os itens [DECISÃO DO MESTRE] da F5 (§2 manequim provisório, §5 resíduo do afundamento e custo da água, §6 aspecto do machucado) não foram tocados.

| item | commits | resultado | CI (Testes / Sonda) |
|---|---|---|---|
| 1 — F137 | `62707b6` | **feito** | 47986717186 ✔ / 47986717236 ✔ |
| 1B — errata da Volta 2 | fora do repo | **feito** | — |
| 2 — F5 §3 D-AUD-11 | `a3225a3` + `dc6e26a` (listas) | **feito** | 47988618049 ✔ / 47988618066 ✔ |
| 3 — F5 §4 V1.2 | `511563a` + `192bd4f` (listas) | **feito** | 47989968063 ✔ / 47989967972 ✔ |
| 4 — F5 §5 D-AUD-02 | `8869610` + `c1fa58b` (listas) + `1824bb6` (LEIA-ME) | **feito** | 47991261773 ✔ e ponta 47991293429 ✔ / 47991261741 ✔, 47991293446 ✔ |

Nos itens 2, 3 e 4, o commit das listas (`MANIFESTO-SHA256.txt` e `retoma-i0004/depois.txt`, com `actualizar-listas.py`) foi empurrado junto com o do código. O CI correu na ponta de cada push, que inclui os dois. O «Aparelhos (F2)» demora mais de 1 h e não entra na aceitação; estava a correr no fecho.

## Item 1 — F137
- `provas/ordem-f51-mutacao/resumo.txt` = o candidato `volta-codigo-1\tmp\f138-saida\resumo.txt`. SHA-256 medido na sede: `ce254ea709ba610788c97fa85bda981efb3651019ddd084d0542182759327beb` (1846 B). O blob cometido tem o mesmo SHA, conferido com `git show :… | sha256sum`.
- A mensagem do commit descreve as **4 linhas** que mudam face à cópia velha (1795 B, `51c4a919…`): 1 (data 2026-11-23T08:45Z → 2026-12-08T02:59Z), 2 (base 457c73dc… → f4ed3f06…), 16 (redacção «7 redigidas — 10 nome(s)» → «0 redigidas — 0 nome(s)», mais dois campos novos: «0 sem a preposição» e «0 nome(s) sem a preposição») e 17 (sha do log 4560e8ce… → 975f87d7…). A mensagem diz explicitamente que **não** é «só o cabeçalho».
- Confirmei que o log ao lado (`teste-nomes-relato.mutacao.log`) já era `975f87d7…970c9068`.
- Nota: a ordem fala de «campo extra» na linha 16. Na verdade são **dois** campos novos; registei os dois.

## Item 1B — Errata
- `D:\RPG_Local\volta-codigo-2\ERRATA-ESTADO-FINAL-VOLTA-CODIGO-2.md` (novo, datado de 2026-12-08, sha256 `453730d3…`). Corrige (B): são 4 linhas, não «só o cabeçalho», e os tamanhos também diferem. Corrige (C): a perda do `tmp/` fica NÃO DETERMINADA, porque a LIMPEZA3 só apagava `<sede>\repo`; não houve caça forense. O original `ESTADO-FINAL-VOLTA-CODIGO-2.md` ficou intacto (SHA igual antes e depois).
- A errata foi escrita antes de existir o commit do F137 e diz que ele fechou em `62707b6`.

## Item 2 — D-AUD-11: um só modelo por figura
- **`cenas/comum/modelo_figura.gd`** (novo) é o único caminho de modelo. Com `visual.glb` (só `res://….glb`) o corpo é o GLB, escalado à altura da ficha e com os pés no chão. Sem GLB, ou com um GLB que não abre, cai no **recurso declarado**: o marcador do site. Anel, contacto, grupos (clima e contorno) e a regra da base inclinada (`assentar`, que antes estava só no Mestre) são os mesmos nos dois ecrãs.
- `arena.gd` (jogadora): a cápsula própria acabou. A cor própria/aliada/criatura passou para o **nome**, que não faz parte do modelo. `arena_mestre.gd` passa pelo mesmo módulo. O cabeçalho do `marcador_figura.gd` declara que é só o recurso. O `_y_minimo` passou a descer a árvore, para o GLB deitado assentar no chão.
- **Servidor:** `visualDaFigura(ficha)` = {glb, alturaM, marcador}. Só aparência: não leva vida, alma, CA nem RD. Vai **igual** à Party (figuraPublica **e** evento `colocacao`) e ao Mestre. Schemas actualizados (`comum` visualFigura, `ROOM_EVENT` dados_colocacao, com o `visual` opcional para journals antigos), mais `privacidade.test` (chaves exactas do visual), `d-aud-12` e a fixture do Mestre.
- Prova: `rodar_testes.gd` `_teste_um_so_modelo` (13 verificações). Verifica que `Marcador.criar(` só aparece em `modelo_figura.gd`, em todo o `res://cenas`, e que cada ecrã tem `ModeloFigura.criar` ×1, `assentar` ×1 e nenhuma cápsula. Cobre ainda o recurso, o GLB do manequim (2,250 m, pés a 0,000), o GLB deitado e os GLB recusados.
- ⚠ **Ponto para o coordenador:** o caminho `visual.glb` chega à jogadora. Se uma ficha nomear o GLB com o nome verdadeiro (ex. `…/nie-li.glb`) e esconder a figura com um `nomePublico`, o nome passa a ser lido pela jogadora. Hoje nenhuma ficha tem `glb`. A regra a decidir: nomes de GLB não identificativos, ou uma referência opaca resolvida no cliente.

## Item 3 — V1.2: feedback do golpe
- **`cenas/comum/feedback_golpe.gd`** (novo, na arena da jogadora) ouve **só** `Estado.evento_aplicado`. No `ataque`, o atacante investe para o alvo (o indício de intenção, já confirmado pelo servidor). No `dano`/`dano_ambiente`, o alvo tem flash, recua para longe de quem bateu e corre um VFX em **flipbook** (folha 4×2 gerada em código, sem arte nova). Usa só campos públicos que o evento já trazia.
- Os números de dano (`hud.gd` `tamanho_numero_dano`) medem **28–36 px reais** em qualquer janela. Antes saíam 41 px a 1080p e 82 px a 2160p.
- Prova: `testes/feedback_golpe.gd` (16/16 headless e com janela) e um passo novo no `testes.yml` (CI: «feedback_golpe: 16 de 16»). A intenção sai, fica em voo e, durante 12 quadros, **nada** aparece. Só o evento `ataque` traz a investida; o `dano` traz o flash, o recuo, o flipbook e o «7» com 28,0 px a 720p. O teste mede 9 janelas, de 640×360 a 3840×2160 (retrato incluído). A guarda estática confirma que o módulo não toca na Rede, na fila, no recibo, na intenção nem no toque.
- Capturas em `provas/vc4-f5-golpe/` (6 JPG, janela 1280×720 no GPU do PC, com o tempo a 1/6 só no modo de captura) + LEIA-ME + logs.
- Limite: o feedback está só no ecrã da jogadora. No ecrã do Mestre não foi posto.

## Item 4 — D-AUD-02: a figura vê-se na água
- **Causa encontrada:** as duas arenas pousavam a figura no **leito** do lago (`Assentamento.pegada` só lê o relevo; a funda tem até 2,45 m). A regra de boiar (`LagoFloresta.pe_na_agua`/`a_nadar`, `FLUTUA_M`) existia, mas nenhuma arena a chamava. Também tapavam a figura: o anel no leito, a sombra de contacto do leito (aparecia por cima da tona como uma meia-lua escura) e o nome da jogadora sem prioridade de desenho (a água tapava o «Lobo 1»).
- Correcção **sem mudar valores** (`FLUTUA_M = 1.25` intacto e verificado):
  - `assentamento.gd` `pegada_na_agua` é usada nos dois ecrãs: sem pé a figura bóia; com pé fica no leito, como antes;
  - o anel de identificação vai à tona e o anel da vez do Mestre também;
  - a sombra de contacto não se desenha na água;
  - o nome tem `render_priority` 10, a do Mestre.
- `servidor/dados/terreno-floresta.json` foi regenerado, porque o `peM` vem de `arena.pe_figura`. Mudam só as casas fundas, e no servidor o `peM` só aparece na depuração. `--conferir`: EM DIA.
- Prova: `testes/figuras_no_lago.gd` (23/23 headless no CI; 26/26 com janela). É a rodada 4 com 3 figuras na funda (heroína, orc e lobo). O «antes» reproduz o defeito: a heroína e o lobo ficavam todos submersos no leito. Agora cada uma bóia, fura a tona e tem o anel e o nome à vista. Com janela, esconder cada figura muda 916, 3249 e 3425 píxeis. A captura está em `provas/vc4-f5-agua/lago-3-figuras-rodada-4.jpg`.
- ⚠ **Para o Mestre (resíduo §5):** com 1,25 m, o lobo (1,35 m) fica só 0,10 m acima da água. Vê-se pelo cimo, pelo anel à tona e pelo nome. Uma figura caída ou morta na funda fica deitada a 1,25 m de fundo e só se vê pelo anel e pelo nome. Os dois casos são «quanto afunda» e não mexi neles.

## Suites locais no fecho (Godot 4.7.2, headless)
Servidor 459/459, conferir-schemas rc=0, prova-servidor OK. No Godot: rodar_testes 346/346, abrir_scripts 122/0, abrir_clareira 22, abrir_mestre 67, pecas_mestre 337, ecra_mestre_retrato 855, hud_acoes 70, caixa_jogadora 70, canario_privacidade 10, camera_segue 22, feedback_golpe 16, figuras_no_lago 23. Sonda local: o único achado é `rascunhos/cliente/.godot/editor/project_metadata.cfg`, que é ignorado pelo git e nunca entra no repo.

## Restos fora do repo
- `D:\RPG_Local\volta-codigo-4\tmp\golpe\`: os PNG das primeiras capturas do item 3, antes do zoom. Podem apagar-se.
