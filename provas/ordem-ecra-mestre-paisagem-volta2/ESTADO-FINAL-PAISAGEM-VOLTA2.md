# ESTADO-FINAL — ECRÃ DO MESTRE: PAISAGEM VOLTA 2 (ORDEM-PAISAGEM-VOLTA2, volta curta)

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`, 30/11/2026, início às 06:40. Uma só sessão
neste clone. Responde à sentença CORRECCAO-ECRA-PAISAGEM (NÃO APROVADO 810/1000), follow-ups 1–6 e 9 da §8. Sede:
`provas/ordem-ecra-mestre-paisagem-volta2/`. Pormenor de cada passo: `ESTADO.md`.

**Base:** `e423d5c` (a ponta da FU-1 volta 3, CI verde). **Código final: `9a6ef8c`** (os commits seguintes só mudam
listas, manifesto e documentos). Export final: `<casa>/fable-mapa/build-ecra-mestre-paisagem-volta2-final/web`,
`index.pck` SHA-256 `bd4ae83844f54f93d23ca2261071958cb8f59a6645adb75af552eba4eac1ebbe`.

**Nenhuma mecânica mudou.** Mudaram só a medida do ecrã do Mestre (`mestre.gd`: `aviso_sitio`, `aviso_sitio_sobre` e
dois comentários), o teste dele, a prova web e o passo do CI. **A FU-7 (as abas em paisagem) não foi tocada:** espera
a palavra do Mestre.

## O que a sentença pedia, e o que está feito

| # | Pedido | Feito | Prova |
|---|---|---|---|
| 1 | Indicador (F1): o sítio nunca cruza um controlo nas duas geometrias; o `_aviso_nomes` no teste de sobreposição e na prova web; uma mutação que o põe sobre o zoom e TEM de chumbar; 04f refeitas | A volta 3 já o tirava de cima dos controlos, mas a guarda só o media **à vista**: com o indicador apagado, dava «nenhum» sem provar nada. Agora mede-se o **sítio reservado** (`aviso_sitio_sobre`), à vista ou não, em todas as medidas do teste (+62 verificações, 733 → **795**), na prova web e no CI (fail-closed). O teste de sobreposição da câmara livre conta o sítio e o rectângulo à vista. **v1** (o indicador sobre o 1×/2×/4×): teste **784/795** (11 falhas, retrato e paisagem); navegador **PROVA WEB FALHOU (4)**, passo do CI **exit=1** | `mutacoes/v1-*`; `f2-guarda/mutado-v1-gpu/`, `passo-ci-mestre-mutado-v1-gpu.txt` |
| 1 | 04f em paisagem e em retrato | Refeitas com o export final. O «+3 nomes ocultos» está à vista e livre do 1×/2×/4×, do «+» e do «−», tudo legível. Medida das duas: `aviso_nomes=sim aviso_sobre=nenhum aviso_sitio_sobre=nenhum assente=sim` | `prova-final/mestre-paisagem/04f-abas-visiveis-camara-livre.jpg`, `prova-final/mestre-retrato/04f-…jpg`, `roteiro.json` |
| 2 | A falha «a porta HTML saiu da frente» do `0a3e846` e o seu destino | Listada no ESTADO-FINAL da paisagem (errata). É **outra** verificação (espera fixa de 4 s depois do `ROOM_SNAPSHOT`), não a transitória do Mestre. Em **27** corridas dos Aparelhos com log: **26 ok, 1 FALHA** (só no `0a3e846` a porta se esconde depois da verificação: 29,3 s, com o snapshot a 19,5 s). Não voltou em `a3dac82` nem em `7d90671`, e está verde desde `e55e656`. «ok» também no CI final | `ci/porta-html-serie.txt`, `ci/aparelhos-46332018349-0a3e846-porta.txt` |
| 3 | Números | ESTADO.md da paisagem: «paisagem 32» → **31**, «2 de 8» → **1 de 6** (só a corrida 1 das 6 de `intermitente/antes/`, 0,98 px; o «0,48», o «2 de 8» e o «2 de 7» não têm log). ESTADO-FINAL: «189 a 512 s» → **189 a 616 s** (log do run `46339332497`: 188,9 a 616,2 s). O **13,9966** foi retirado dos dois (não está em log nenhum; o teste mede 14,0000). Os **3 commits sem runs** (`3a6d319`, `2f2cc4f`, `d74ac86`): a API dá 0 runs, e cada um foi no push das listas a seguir; o CI corre na ponta do push | erratas marcadas nos dois documentos de `../ordem-ecra-mestre-paisagem/`; `ci/pushes-integracao-50.txt` |
| 4 | 12+ corridas pós-cura no código final, com logs, antes de dizer «resolvido» | **12 de 12** corridas completas a **795/795**, exit 0. `fora` **0,00** em «abas escondidas, fixa nas figuras, zoom 3,0», em retrato e em paisagem, nas 12. As 10 rondas da volta 3 foram feitas noutro código e não entram na conta. Com isto, e com a causa e a cura da volta 3 (o ciclo do enquadramento, 52/52 partidas param), o intermitente fica **sem ocorrência em 12 corridas no código final**. O «resolvido» do ESTADO-FINAL da paisagem foi retirado | `intermitente/corrida-1…12.log` (HEAD na 1.ª linha), `intermitente/resumo.txt` |
| 5 | Rasto da transitória: a série inteira até ao `assente=sim` | A prova guarda, por estado, todas as medidas entre o toque e a que vale (`transitoria`, desde a volta 3). Aqui fica legível por estado: **28 estados, 48 medidas** antes das que valem (SwiftShader), até 12 num estado. Todas as que valem têm `assente=sim`. O maior `fora` a meio de uma transição foi **64,72** | `f2-guarda/final-swiftshader/rasto-por-estado.txt`, `prova-web.json` |
| 6 | Arrumação | A p1 foi juntada a `../ordem-ecra-mestre-paisagem/mutacoes/resumo.txt`. O `exit=` foi acrescentado aos 4 `passo-ci-mestre-*.txt` da paisagem (o passo corrido outra vez sobre o relatório guardado deu a mesma saída byte a byte: final 0, mutado-p1 1, mutado-p2 1, swiftshader-assente 0). Os diffs **p1–p8 foram refeitos no código final** só com a linha mutada (os antigos p3, p4, p6 e p8 levavam código por commitar, e o p5 não tinha hunk): p1 **645**, p2 **761**, p3 **792**, p4 **756**, p5 **794**, p6 **793**, p7 **794**, p8 **761** de 795, todas chumbam. Cada log de suite e de corrida tem o `git rev-parse HEAD` na 1.ª linha | `mutacoes/`, `mutacoes/resumo.txt`, `suites/` |
| 9 | Comentário stale (l.1934) | `mestre.gd`: «canto de baixo, à esquerda» → «canto de cima, à direita (ou o sítio livre mais perto)». O mesmo erro estava também no comentário da variável (l.215), corrigido igual | `9a6ef8c` |

## Guarda web (export final `bd4ae838…`, mesa de prova com 3 figuras + o Lobo na fase dos cartões)

| Modo | Resultado | Passo do CI copiado à letra (`f2-guarda/passo-ci-mestre.js`) |
|---|---|---|
| SwiftShader (como o CI) | **PROVA WEB OK**, 28 estados | **exit=0**, «falhas do Mestre: []» |
| `--gpu` | **PROVA WEB OK** | **exit=0** |
| `--gpu`, mutado v1 (`5606c43c…`) | **PROVA WEB FALHOU (4)**: câmara livre, retrato «1×/2×/4×» e paisagem «dica» (o sítio cai sobre o 1×/2×/4× e a dica; a medida dá o primeiro controlo da lista) | **exit=1** |

## Suites no PC (HEAD `61cb90b`, código `9a6ef8c`, `suites/`)

ecra_mestre_retrato **795/795**, rodar_testes 333/333, pecas_mestre 337/337, abrir_mestre 67/67, medir_mestre «0
falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123,
camera_segue 22/22, canário 10/10, abrir_scripts 118 scripts 0 falhas, medir_painel_config «0 falha(s)»,
abrir_clareira 22/22, servidor **459/459**. Todas com exit 0.

## CI (`arthof09-ai/jogo-verdadeiro-rascunhos`, `fable/integracao-50`)

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `36e8153` passo 1 + listas (o push levou `9a6ef8c`) | `46394217529` success | `46394217388` success | `46394217429` success |
| `7d79733` manifesto | `46394346653` success | `46394346704` success | `46394346588` success |
| `61cb90b` erratas da paisagem | `46395954237` success | `46395954331` success: «falhas do Mestre: []», `aviso_sitio_sobre=nenhum`, a porta «ok», web-chromium 18 min 11 s | `46395954328` success |
| `baa1cea` provas | ver o relatório da corrida | | |

O commit que traz este ficheiro não se pode citar a si próprio; o CI dele vai no relatório da corrida.

## Exports guardados (nenhum apagado)

`<casa>/fable-mapa/build-ecra-mestre-paisagem-volta2-final/web` (`bd4ae838…`, o das provas e das fotos) e
`-mutado-v1/web` (`5606c43c…`). Os anteriores (`-paisagem-*`, `-fu1v3-*`, …) estão todos lá.

## Para a conferência

1. **Só emulação** (Chromium com o celular emulado). O ensaio no celular real continua por fazer.
2. **FU-7 pendente:** a área das abas em paisagem (cerca de 2 linhas, faixa de ~127 px) espera a decisão do Mestre.
3. Duas mesas de prova de sessões antigas (`servir-mesa.mjs` da FU-1 volta 2 na porta 8591, e da volta 3 na 8593)
   continuam vivas no PC. Não lhes toquei. As provas desta volta usaram a porta 8595, com o export novo.
4. `provas/ordem-ecra-mestre-fu1-volta3/ci/` é da volta 3 e ficou por seguir no git. Não é desta ordem e não lhe toquei.
