# ESTADO — ECRÃ DO MESTRE: PAISAGEM VOLTA 2 (ORDEM-PAISAGEM-VOLTA2, volta curta)

Responde à sentença da conferência CORRECCAO-ECRA-PAISAGEM (NÃO APROVADO 810/1000): follow-ups 1–6 e 9 da §8. A FU-7
(a área das abas em paisagem) é do Mestre e não se toca. Executor: conta 1 (Opus 5.5), 30/11/2026, início 06:40. Uma só
sessão neste clone (conferido às 06:41: nenhuma outra sessão do Claude a correr nele, nenhuma retoma agendada; a
FU-1 volta 3 parou às 04:34 no limite de 5 h).

**Base:** `e423d5c`, o último commit da FU-1 volta 3 (código final dela: `d6eb512`). O coordenador não disse qual
era; é a ponta do ramo, com CI verde nos três fluxos (`46371703223`, `46371703225`, `46371703374`). Estava por commitar
uma linha da volta 3: o tecto do job `web-chromium` de 30 para 45 min (`f2-aparelhos.yml`; o run `46368356365` levou
25 min 34 s). Foi no commit do passo 1, dito na mensagem.

## Passo 1 — F1: o indicador nunca cruza um controlo (feito: `9a6ef8c`, listas `36e8153`, manifesto `7d79733`)

**O que a volta 3 já tinha:** `_sitio_aviso_nomes` procura o sítio livre mais perto do canto de cima, à direita, se
este tocar num controlo; `medir_ecra` dá `aviso_sobre` (o controlo que o indicador **à vista** cobre). As fotos 04f
da volta 3 já o mostram livre nas duas geometrias.

**O buraco que faltava fechar:** `aviso_sobre` só mede o indicador quando está à vista. Nos estados sem nomes
escondidos dá sempre «nenhum» e não prova nada. E o teste «nenhum controlo por cima de outro» (câmara livre) não
contava com o indicador.

**O que mudou:**
- `mestre.gd`: `medir_ecra` dá também `aviso_sitio` e `aviso_sitio_sobre`, o controlo que o **sítio reservado** do
  indicador cobre, à vista ou não (é o rectângulo que já se reserva para os nomes não lhe passarem por baixo). A
  consola imprime `aviso_sitio_sobre=`. Os dois comentários que diziam «canto de baixo, à esquerda» dizem agora o sítio
  real (em cima, à direita, ou o livre mais perto).
- Teste (`ecra_mestre_retrato.gd`): em cada medida do critério, o sítio tem de vir medido e não cobrir nenhum controlo
  (+62 verificações: 733 → **795**). No teste de sobreposição da câmara livre entram o sítio do indicador (sempre) e
  o rectângulo dele (se está à vista).
- Prova web e passo do CI: `aviso_sitio_sobre` tem de ser «nenhum» em todos os estados (fail-closed: sem o campo na
  consola, chumba).

**A mutação v1 (o indicador posto por cima do 1×/2×/4× sempre que este se vê):**
- Teste sem cabeça: **784/795**, 11 falhas, nas duas geometrias (`mutacoes/v1-indicador-por-cima-do-zoom-1.log`). Em
  «abas escondidas, câmara livre» (retrato) o indicador estava apagado, e só as guardas novas do sítio o apanham.
- Navegador (`--gpu`, export mutado `5606c43c…`): **PROVA WEB FALHOU (4)**, câmara livre em retrato («1×/2×/4×») e
  em paisagem («dica»: o sítio cai sobre o 1×/2×/4× e a dica ao mesmo tempo, e a medida dá o primeiro da lista). Passo
  do CI copiado à letra: **exit=1**.
- Código final, o mesmo: teste **795/795**; navegador `--gpu` **PROVA WEB OK**, passo do CI **exit=0**.

**Fotos 04f refeitas** (export final `bd4ae838…`, mesa de prova, `--gpu`), em `prova-final/mestre-retrato/` e
`prova-final/mestre-paisagem/` (14 fotos por geometria, cada uma com a medida da consola em `roteiro.json`). Nas duas
04f: «+3 nomes ocultos» à vista e livre do 1×/2×/4×, do «+» e do «−», legíveis. A medida dessas fotos dá
`aviso_nomes=sim aviso_sobre=nenhum aviso_sitio_sobre=nenhum … assente=sim`.

## Passo 2 — documentos da PAISAGEM corrigidos (feito: `61cb90b`)

As erratas estão escritas no sítio, marcadas «errata da PAISAGEM VOLTA 2», sem apagar o que lá estava:
- **A porta HTML** (`0a3e846`, Aparelhos `46332018349`): era uma 2.ª falha, que faltava na tabela. É outra
  verificação (4 s fixos depois do `ROOM_SNAPSHOT`), não a transitória do Mestre. Em **27** corridas dos Aparelhos deste
  ramo com log: **26 «ok», 1 «FALHA»**. Só nessa a linha «entrada: escondida» sai depois da verificação
  (`ci/porta-html-serie.txt`, `ci/aparelhos-46332018349-0a3e846-porta.txt`). Não voltou em `a3dac82` nem em `7d90671`, e
  está verde desde `e55e656`.
- **Números:** «paisagem 32» → **31** (31 linhas do critério; a 32.ª «MEDIDA paisagem» é a contagem com um cartão
  aberto). «189 a 512 s» → **189 a 616 s** (o log do run `46339332497`: 188,9 s a 616,2 s). «2 de 8» → **1 de 6**
  (`intermitente/antes/`: só a corrida 1, 0,98 px). O **13,9966** foi retirado: não aparece em log nenhum, e o teste
  mede 14,0000.
- **Os 3 commits sem runs** (`3a6d319`, `2f2cc4f`, `d74ac86`): a API dá 0 runs para cada um. Cada um foi no mesmo push
  que as listas a seguir, e o CI corre na ponta do push (`ci/pushes-integracao-50.txt`).
- O «resolvido» do intermitente saiu. As corridas estão no passo 3.
- Item 6: a p1 foi juntada a `mutacoes/resumo.txt`, e a cada `passo-ci-mestre-*.txt` foi acrescentado o `exit=`. O
  passo do CI dessa pasta, corrido outra vez sobre o relatório guardado, deu a mesma saída byte a byte: final 0,
  mutado-p1 1, mutado-p2 1, swiftshader-assente 0.

## Passo 3 — provas no código final (feito)

Código final: o de `9a6ef8c` (os commits seguintes só mudam listas, manifesto e documentos). As corridas, as
mutações e as suites foram feitas com HEAD `61cb90b`, e cada log diz o HEAD na 1.ª linha.

- **Intermitente (item 4):** **12 de 12** corridas completas a **795/795**, exit 0. O `fora` é **0,00** em «abas
  escondidas, fixa nas figuras, zoom 3,0», em retrato e em paisagem, nas 12. Não há nenhuma falha de `fora`
  (`intermitente/corrida-1…12.log`, `intermitente/resumo.txt`, guião `ferramentas/corridas.sh`). As 10 rondas da
  FU-1 volta 3 (733/733) foram feitas noutro código (`d6eb512`) e não entram nesta conta.
- **Mutações no código final (item 6),** uma de cada vez, só a linha mutada, cada uma reposta e conferida
  (`mutacoes/`, `ferramentas/mutacoes-p.sh`): p1 **645/795**, p2 **761/795**, p3 **792/795**, p4 **756/795**, p5
  **794/795**, p6 **793/795**, p7 **794/795**, p8 **761/795**, v1 **784/795**. Todas chumbam.
- **Guarda web** (export final `bd4ae838…`): SwiftShader (como o CI) **PROVA WEB OK**, passo do CI **exit=0**; `--gpu`
  **PROVA WEB OK**, exit=0; mutado v1 (`5606c43c…`) **FALHOU (4)**, exit=1 (`f2-guarda/`).
- **Rasto (item 5):** `f2-guarda/final-swiftshader/rasto-por-estado.txt` dá, por estado, a série toda das medidas
  entre o toque e a medida que vale. São **28 estados e 48 medidas** antes das que valem, até 12 num estado (o Lobo
  posto). Todas as que valem têm `assente=sim`. O maior `fora` a meio de uma transição foi **64,72**. (A série já era
  guardada inteira desde a FU-1 volta 3, F6. Aqui fica legível por estado.)
- **Suites** (`suites/`, `suites/resumo.txt`): ecra_mestre_retrato **795/795**, rodar_testes 333/333, pecas_mestre
  337/337, abrir_mestre 67/67, medir_mestre «0 falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70,
  caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário 10/10, abrir_scripts 118 scripts 0 falhas,
  medir_painel_config «0 falha(s)», abrir_clareira 22/22, servidor **459/459**. Todas com exit 0.
- **CI de `61cb90b`:** Testes `46395954237` success, Aparelhos `46395954331` success (web-chromium 18 min 11 s; «falhas
  do Mestre: []», `aviso_sitio_sobre=nenhum` na linha de entrada, a porta HTML «ok»), Sonda `46395954328` success
  (`ci/aparelhos-46395954331-61cb90b-mestre.txt`).
