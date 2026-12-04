# ESTADO — ECRÃ DO MESTRE: FU-1 VOLTA 6 (pormenor, passo a passo; ponto de retoma)

Conta 2 (Opus 5.5), PC do cunhado, `fable/integracao-50`. 1.ª tentativa a 02/12 19:47 morreu no limite de 5 h logo
ao arranque (`corrida-ecra-mestre-fu1-volta6-antes-retoma.log`), deixando por commitar o começo do FU-2 em
`mestre.gd` e `ecra_mestre_retrato.gd` (o `colados_id`). Retoma a 03/12/2026 09:07 (hora do PC).

**Base conferida:** `git rev-parse HEAD` = `96fd1d6` = `git ls-remote origin` (09:09). Código da volta 5 `a5da338`,
listas `e69df86`.

**Sentença da volta 5:** não está no PC nem na casa (procurei `SENTENCA*` no Drive e em `fable-mapa/`). Trabalho a
partir da ordem, que enumera os follow-ups; pedido deixado na casa (`PEDIDO-SENTENCA-VOLTA5.txt`).

## Passos (estado às 09:35)
- [~] 2. FU-2: `colados_id` em `mestre.gd` (medida e consola), no teste, na guarda (`ler`, `criterio`) e no passo do CI.
  Ferramenta dos resumos refeita (`_scripts-fu1v6/resumo-exp.py`: descolados completos + «| passo: <passos.json>#<estado>»)
  e o verificador `conferir-resumos.py` (os 3 resumos da volta 5 refeitos: 32 linhas, 13 com descolado, 0 a meio).
- [ ] 1. FU-1 câmara livre com abas visíveis — à espera da grelha.
- [~] 3. FU-3: passo do CI: `FALHA:` = `r.falhas` exactas; a conferência própria do passo só mostra (linha
  «CONFERÊNCIA DO PASSO») o que o relatório não chumbou já no mesmo estado. Testado nos relatórios da volta 5.
- [~] 4. FU-4: `prova-web.mjs --grelha` (33 variações × 2 entradas × 2 geometrias = 132) + `mestre.gd` dá os
  centros de Subir/Descer/Manipulo/Olhar na câmara livre + job `web-grelha` no CI. 1.ª corrida `--gpu` (g1) a correr.
- [~] 5. FU-7: porta assente (registo «entrada: escondida» + classe fora, 1,5 s seguidos, tecto 60 s). g1: 9,66 s.
- [x] 6. FU-8: `provas/ordem-ecra-mestre-paisagem-volta2/AVERBAMENTO-1.md` + `averbamento-d456bec/` (recontado do
  artefacto do run 46399769292: 28 medidas, 1 sem assente).

Pasta de trabalho fora do repo: `<casa>/fable-mapa/_scripts-fu1v6/`. Export g1: `build-ecra-mestre-fu1v6-g1`
(`125d5482…`), código por commitar na cópia de trabalho.

## 09:45 — código final `d6a57fd`, listas `d0f1bc7` (pushed; CI a correr)
- 1.ª grelha (g1, `--gpu`, 132 medidas, PROVA WEB OK): abas visíveis — retrato máx. 1 à vista (sempre descolado),
  paisagem 0; abas escondidas — retrato **2/3 todos colados com a diagonal (20,−20)**, paisagem 2/3 todos colados em
  10 variações. A pinça na câmara livre MEXE o olhar (não é engolida como diz o comentário de `camara_livre.gd`).
- Por isso: FU-1 declarado para as abas visíveis; e a guarda ganhou, em retrato, «câmara livre (abas escondidas),
  olhar arrastado (20,-20)» (≥ 2 à vista, todos colados). 34 medidas por corrida.
- teste sem cabeça 855/855 (`_scripts-fu1v6/teste-wip.log`).
- Export final `build-ecra-mestre-fu1v6-final` `125d5482…` (igual ao g1); mutado l1 `build-ecra-mestre-fu1v6-mutado-l1`
  `21ec9cf8…` (aplicada e reposta: `git diff` vazio).
- As 6 corridas (`_scripts-fu1v6/seis.sh`): final-gpu-1 (grelha), final-swiftshader-1 (grelha), final-gpu-2,
  final-swiftshader-2, final-gpu-3, final-gpu-4. Depois: mutado-l1-gpu.

## 10:25 — código final passa a `9e5ca21` (listas `254ac38`, pushed)
- No SwiftShader do PC a grelha levava ~67 s por variação (≈2,5 h): tirei as esperas pelo ecrã assente antes do gesto
  e depois do «Voltar» (a pose de entrada na livre é fixa; vale a medida assente depois do gesto) e o tecto do job
  web-grelha passou a 360 min. A guarda sem `--grelha` não mudou. Agora ~42 s por variação no SwiftShader.
- As corridas feitas no `d6a57fd` ficaram à parte (`_scripts-fu1v6/d6a57fd-*`); as 6 refazem-se no `9e5ca21`.
- final-gpu-1 (grelha): PROVA WEB OK, passo do CI exit=0 (conferência 0), grelha 132/132, porta 9,41 s.
- Achado: o CI do `96fd1d6` (a ponta da volta 5) ficou vermelho só pela porta (run 46500675306, «falhas do Mestre: []»).
- CI do `d0f1bc7`: web-chromium success (12:38–13:02Z).

## 14:10 — retoma (a sessão anterior morreu às ~12:04 pelo limite de 5 h, a meio da final-gpu-4)
- Feitas no `9e5ca21` (HEAD `254ac38`, export `125d5482…`): final-gpu-1 (grelha), final-swiftshader-1 (grelha),
  final-swiftshader-2, final-gpu-3 — todas PROVA WEB OK, passo do CI exit=0, porta assente (9,41 / 2,77 / 2,74 / 10,71 s).
- Postas de lado em `_scripts-fu1v6/`: `interrompida-1204-prova-web-final-gpu-4*`, `interrompida-*final-gpu-2*` (exit=143).
- PC OCUPADO às 14:09 (o dono a jogar e a transmitir: gta_sa + TikTok LIVE Studio). Critério LIVRE novo (o sensor da
  Oficina3D já não existe): `_scripts-fu1v6/livre.ps1` — sem jogo/transmissão e GPU < 30 %; registo em `livre.log`.
- Em espera do LIVRE: `lote2.sh` (final-gpu-4, final-gpu-2, mutado-l1-gpu) → `lote3.sh` (suites no HEAD, png→jpg).
- CI `254ac38`: 17/17 success + `web-grelha` (18.º, novo) a correr; `d0f1bc7` web-grelha cancelado (substituído).
- A grelha (33 variações por entrada e geometria; 132 medidas) já tem pinça (zoom), diagonal fina (±5 px) e
  arrasto+«+»/«−» — cobre o FU-4 da sentença.

## 14:42 — CI do `254ac38` verde 18/18 (17 + `web-grelha` novo, run 47111803495, 13:06–17:39Z)
- Grelha no CI (artefacto `prova-web-grelha`, em `_scripts-fu1v6/ci-254ac38-grelha/`): 132 medidas; máximos iguais aos do
  PC (abas visíveis: retrato 1 à vista / 0 com todos colados, paisagem 0/0; abas escondidas: 2/2 nas duas). Paisagem
  escondidas: 9 variações com 2 colados no CI vs 10 no PC (a «arrasto (0,10) px + «+»» fica de fora no CI).
- Guarda do CI (`prova-web`, em `ci-254ac38-guarda/`): falhas [], porta assente (escondida 8,43 s, esperou 11,02 s).
- PC ainda OCUPADO (o dono passou do gta_sa ao javaw/Minecraft, sempre com o TikTok LIVE).

## 04/12 08:55 — retoma (a sessão de 03/12 morreu ~14:40 porque o PC se desligou; não foi o limite)
- HEAD agora `2b6aeed` (papel da paisagem volta 3 por cima do `254ac38`; só `provas/ordem-ecra-mestre-paisagem-volta3/ESTADO.md`).
  Código final continua `9e5ca21`; exports conferidos: final `125d5482…`, mutado l1 `21ec9cf8…`.
- Regra nova do PC: não se espera pelo LIVRE. `_scripts-fu1v6/orcamento.ps1` → DENTRO (sem jogo/transmissão e GPU ≤ 90 %),
  FORA, ou PAUSA (jogo aberto). `lote2b.sh`: cada corrida arranca DENTRO; se aparecer jogo a meio, mata a corrida,
  põe-na de lado como `pausada-HHMM-*` e refaz do zero depois. Registo em `orcamento.log`.
- 08:56 arranca `lote2b.sh`: final-gpu-4 (do zero) → final-gpu-2 (do zero) → mutado-l1-gpu. GPU 0 %, VRAM 968 MiB.

## 09:05 — lote 2 feito (PC dentro do orçamento, sem pausas)
- final-gpu-4 e final-gpu-2 (do zero, export `125d5482…`): PROVA WEB OK, passo do CI exit=0.
- mutado-l1-gpu (export `21ec9cf8…`): PROVA WEB FALHOU (6), passo exit=1; `contar-falha.js`: 6 cadeias na FALHA, iguais uma
  a uma às 6 falhas do relatório. As 6 são do Mestre (retrato livre escondidas ×2, retrato olhar arrastado ×2, paisagem
  livre escondidas ×2); a porta passa (9,27 s). Nota: a ordem diz «5 cadeias» — eram as 4 do Mestre + a porta da volta 5;
  agora a porta não falha e o estado novo dá 2. As «5 cadeias» literais saem do relatório mutado da volta 5 (feito a 03/12).
- 09:05 lote3b.sh (suites no HEAD `2b6aeed` + png→jpg) a correr.

## 09:40 — lote 3 feito e fecho
- Suites no HEAD `8349c88` (código = `9e5ca21`): todas exit=0 (855/855 no ecra_mestre_retrato; servidor 459/0).
- png→jpg nas 7 corridas (21 fotos cada) e nas 2 pastas do CI.
- Provas montadas na sede: `f2-guarda/` (6 corridas + mutado, `recontagem.txt`, `colados-por-lugar.txt`), `ci/` (guarda e
  grelha do `254ac38`, check-runs 18/18 success por API a 04/12), `suites/`, resumo da grelha do CI. `conferir-resumos.py`:
  6 resumos, 428 linhas, 157 com descolado, 0 a meio.
- `ESTADO-FINAL-FU1-VOLTA6.md` escrito. Commits de provas e papéis a seguir (sem código).
- Commits `f8c64fe` (provas) e `c0979c0` (papel), empurrados (origin = `c0979c0`); pacote copiado para a casa (área 13). VOLTA FEITA.
