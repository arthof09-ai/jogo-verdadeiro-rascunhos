# ESTADO-FINAL — ECRÃ DO MESTRE: FU-1 VOLTA 6 — FEITA

Executor: conta 2 (Opus 5.5), PC do cunhado, `fable/integracao-50`. Sessões: 02/12 19:47 (morreu ao arranque no limite
de 5 h), 03/12 09:07–12:04 (limite de 5 h), 03/12 14:10–14:42 (o PC desligou-se), 04/12 08:55–fecho. Responde à ordem
`ORDEM.md`: os follow-ups 1–4 e 7 da sentença da volta 5 e o averbamento pendente (FU-8). Não toquei na cedência em retrato
(FU-4 da sentença, do Mestre), no ensaio no celular (FU-5) nem nas abas em paisagem (FU-7 das abas, do Mestre). Pormenor
de cada passo e de cada retoma: `ESTADO.md`.

**Base:** `96fd1d6` (= `origin`, conferido a 03/12 09:09). **Código final: `9e5ca21`** (passo 1 `d6a57fd` + passo 1b);
listas em `254ac38`. Os commits por cima (`2b6aeed`, `b045dad`, `36fa828`, `8349c88`) são papel de outra ordem
(paisagem volta 3) e não tocam em código: `git diff 9e5ca21 8349c88 -- rascunhos .github` vazio.
Export final: `<casa>/fable-mapa/build-ecra-mestre-fu1v6-final/web`, `index.pck` SHA-256 `125d5482aa8a5a3b…`
(o mesmo do export g1). Export mutado: `build-ecra-mestre-fu1v6-mutado-l1/web`, `21ec9cf8ff6d6a2a…`.

**Nenhuma mecânica mudou.** Mudaram a medida do ecrã do Mestre (`mestre.gd`), o teste dele, a prova web e o CI.

## O que mudou (ficheiro + linhas no `9e5ca21` + commit)

| Ficheiro | Linhas (no `9e5ca21`) | Commit | O quê |
|---|---|---|---|
| `rascunhos/cliente/cenas/mestre/mestre.gd` | 2241, 2297–2299, 2532–2536, 2584–2595, 2602–2626 | `d6a57fd` | `colados_id` na medida e na consola; na câmara livre, os centros de Subir/Descer/Manipulo e «Olhar» |
| `rascunhos/cliente/testes/ecra_mestre_retrato.gd` | 496–497, 500–501, 506–508, 510 | `d6a57fd` | um id por colado, sem repetir entre colados/descolados/escondidos |
| `rascunhos/servidor/aparelhos/prova-web.mjs` | 111–133, 135, 228–232, 263–268, 310, 325–334, 423–441, 488–604, 637–650 | `d6a57fd`, `9e5ca21` | exige `colados_id`; porta assente; `--grelha`; estado novo «olhar arrastado (20,-20)» |
| `.github/workflows/f2-aparelhos.yml` | 163–389 (30 blocos) | `d6a57fd`, `9e5ca21` | «FALHA:» = as falhas do relatório; conferência à parte; job `web-grelha` (tecto 360 min) |

## As 6 corridas da guarda (todas no export `125d5482…`) e a mutação

Recontagem por programa: `ferramentas/recontar-corridas.py` → `f2-guarda/recontagem.txt`; assente:
`ferramentas/recontar-assente.py` (34 medidas que valem por corrida, 0 lidas sem o ecrã assente, nas 7).

| Corrida | Quando | Porta: escondida / esperou | Falhas (do Mestre) | Passo do CI |
|---|---|---|---|---|
| final-gpu-1 (`--grelha`) | 03/12 10:03 | 9,41 s / 10,97 s | 0 (0) | exit=0; grelha exit=0 |
| final-swiftshader-1 (`--grelha`) | 03/12 10:14 | 2,77 s / 15,72 s | 0 (0) | exit=0; grelha exit=0 |
| final-swiftshader-2 | 03/12 11:48 | 2,74 s / 14,84 s | 0 (0) | exit=0 |
| final-gpu-3 | 03/12 12:00 | 10,71 s / 12,21 s | 0 (0) | exit=0 |
| final-gpu-4 | 04/12 08:56 | 9,22 s / 10,80 s | 0 (0) | exit=0 |
| final-gpu-2 | 04/12 08:59 | 8,93 s / 10,52 s | 0 (0) | exit=0 |
| mutado-l1-gpu | 04/12 09:02 | 9,27 s / 10,76 s | **6 (6)** | **exit=1**, FALHA: 6 cadeias = as 6 falhas, uma a uma |

As corridas final-gpu-4 e final-gpu-2 foram interrompidas a 03/12, uma pelo limite e a outra pela morte da sessão
(exit=143). Ficaram de lado em `_scripts-fu1v6/interrompida-*` e foram refeitas do zero a 04/12. As corridas no
`d6a57fd` ficaram de lado (`_scripts-fu1v6/d6a57fd-*`) e não contam. CI do `254ac38`, guarda (`ci/ci-254ac38-guarda/`):
falhas [], porta escondida 8,43 s / esperou 11,02 s, 34 medidas assentes.

## Item a item, com os critérios

| # | Critério da ordem | Resultado | Veredicto |
|---|---|---|---|
| 1 | FU-1: a guarda da câmara livre com abas visíveis MORDE, ou o ESTADO-FINAL declara com a razão | **Declarado** (abaixo). A grelha (66 variações com abas visíveis × 3 corridas) dá retrato no máximo 1 à vista, sempre descolado, e paisagem 0. Em vez disso, a guarda ganhou em retrato o estado «câmara livre (abas escondidas), olhar arrastado (20,-20)», que dá 2/3 à vista, todos colados, nas 6 corridas. A l1 morde nele (falhas 3 e 4 do mutado) | PASSA (pela declaração) |
| 2 | FU-2: colado com id; «a Arqueira à vista é a Batedora» por medida directa; teste 855/855; nenhuma linha de resumo a meio | `colados_id` na medida, na consola, no relatório e no CI. `f2-guarda/colados-por-lugar.txt`: em retrato, na câmara livre (abas escondidas), o colado é a **Batedora de Bancada** `[id]` nas 6 corridas, por `coladosIds` + `figuras`. `suites/ecra_mestre_retrato.log` **855/855**. `conferir-resumos.py`: **6 resumos, 428 linhas, 157 com descolado, 0 a meio ou sem o passo** | PASSA |
| 3 | FU-3: a FALHA lista exactamente as falhas; mutado-l1 «5 cadeias e exit=1»; `prova-web.json` para cada uma das 6 corridas; o commit cita as mesmas 6 | Mutado-l1 desta volta: **6 cadeias = 6 falhas, exit=1** (`contar-falha.js`). O «5» da ordem era o relatório da volta 5 (4 do Mestre + a porta). Sobre esse relatório, o passo novo dá 5 cadeias iguais às 5 falhas e exit=1 (03/12). Nesta volta a porta não falha e o estado novo do item 1 acrescenta 2 falhas do Mestre. Os 6 `prova-web.json` estão em `f2-guarda/<corrida>/` (mais o do mutado). O commit das provas cita as mesmas 6 | PASSA; o número 6 em vez de 5 está explicado acima |
| 4 | FU-4: a grelha nova corre nas 3 corridas (SwiftShader, `--gpu`, CI); citar N e o máximo de nomes à vista com colados | **N = 33 variações** por entrada e geometria (132 medidas): arrastos de 5 a 60 px nos 4 sentidos, diagonais finas (±5 px) e largas, pinça (zoom), manípulo, e arrasto combinado com «+»/«−». Corre nas 3 corridas: final-swiftshader-1, final-gpu-1 e CI `web-grelha` (run 47111803495). Máximos iguais nas 3: **abas visíveis**, retrato 1 à vista e 0 com todos colados, paisagem 0/0; **abas escondidas**, 2 à vista e 2 com todos colados nas duas geometrias. Em paisagem com abas escondidas, 10 variações dão 2 colados no PC e 9 no CI (no CI fica de fora «arrasto (0,10) px + «+»»). Resumos em `experiencias-camara-livre/grelha-*-resumo.txt` e `*-passos.json`. Leitura: **nas 33 tentadas** por entrada e geometria; não afirmo «nenhuma» para todos os enquadramentos | PASSA |
| 5 | FU-7: porta assente em 6/6 e «falhas do Mestre: []» em todas | Espera pela porta assente: o registo «entrada: escondida» mais a classe fora, durante 1,5 s seguidos, com tecto de 60 s. **6/6 assentes no PC** (2,74–10,71 s) e 1/1 no CI (8,43 s). **«falhas do Mestre: []» nas 6.** No mutado a porta também assenta (9,27 s), por isso as 6 falhas são só do Mestre | PASSA |
| 6 | FU-8: averbamento formal à sentença da paisagem-volta2 | `provas/ordem-ecra-mestre-paisagem-volta2/AVERBAMENTO-1.md` + `averbamento-d456bec/` (recontado do artefacto do run 46399769292: 28 medidas, 1 sem assente) | PASSA |

### Declaração do item 1 (câmara livre com as abas visíveis)
Com as abas visíveis, a câmara livre fica sem nomes à vista, e a guarda mede esse estado mas **não o exercita**: dá
«0/3 0» nas duas geometrias, nas 6 corridas e no CI. Razão: com as abas visíveis, a folha ocupa a parte de baixo
(retrato `[0,230,360,410]`) ou a direita (paisagem `[276,0,364,360]`). A pose de entrada da câmara livre é fixa e põe
as três figuras atrás da folha. Na grelha de final-gpu-1, das 66 medidas com abas visíveis, 51 têm os 3 nomes escondidos
sob a folha. Das outras 15, 10 têm os nomes escondidos ou fora do quadro e 5 têm 1 nome à vista, sempre
descolado. Nenhuma das 33 variações por geometria dá um nome
à vista e colado. Pôr nomes à vista aí obrigava a mudar a pose da câmara livre ou o arranjo, e isso é desenho, não
medida. Fica para o Mestre decidir. A guarda morde no estado vizinho, que se alcança com as mesmas abas escondidas.

## Suites no HEAD `8349c88` (código igual ao `9e5ca21`), `suites/`
ecra_mestre_retrato 855/855 · rodar_testes 333/333 · pecas_mestre 337/337 · abrir_mestre 67/67 · medir_mestre 0 falhas,
0 sem medida · aparelhos_f2 46/46 · hud_acoes 70/70 · caixa_jogadora 70/70 · caixa_janela 123/123 · camera_segue 22/22 ·
canario_privacidade 10/10 · abrir_scripts 118 scripts, 0 falhas · medir_painel_config 0 falhas · abrir_clareira 22/22 ·
servidor pass 459 / fail 0. Todas exit=0.

## CI
`254ac38` (código = `9e5ca21`; o `9e5ca21` foi empurrado junto e não tem run próprio): **18/18 success**, verificado
por API a 04/12 (`ci/check-runs-254ac38.tsv`). São os 17 de antes mais o `web-grelha` novo.

## Provas guardadas
- `f2-guarda/`: as 6 corridas e o mutado, cada uma com `prova-web.json`, `consola-da-prova.txt`,
  `nomes-por-estado.txt` e as fotos em jpg (as 08b/12b e a 08c nova, «olhar arrastado»); os `passo-ci-*.txt` e
  `passo-ci-grelha-*.txt`; `recontagem.txt`; `colados-por-lugar.txt`.
- `ci/`: a guarda e a grelha do CI do `254ac38` (fotos em jpg) e `check-runs-254ac38.tsv`.
- `experiencias-camara-livre/`: os resumos e passos das 3 grelhas e os 3 resumos da volta 5 refeitos.
- `mutacoes/l1-camara-livre-nomes-empurrados-v6.diff`: a l1, que morde na guarda nova (exit=1, 6 falhas).
  A l1 mexe em toda a câmara livre, por isso a guarda da volta 5 também a chumba (era essa a l1 da volta 5). Nesta
  volta não se corre a «passa na velha»: a mordida nova que interessa é a do estado «olhar arrastado».
- `suites/`, `ferramentas/` (incluindo `orcamento.ps1`, `lote2b.sh` e `lote3b.sh`, a regra do PC de 04/12).

## O que fica em aberto (declarado)
- **Sentença da volta 5:** não a tive. Não está no PC nem na casa, e o pedido ficou em `PEDIDO-SENTENCA-VOLTA5.txt`.
  Trabalhei pelos follow-ups enumerados na ordem. Por isso não confiro os descontos D1–D8 um a um.
- **Vídeo:** não gravei vídeo nesta volta. As provas são as fotos e os números.
- **CI vermelho do `96fd1d6`** (a ponta da volta 5): ficou vermelho só pela porta (run 46500675306, «falhas do Mestre:
  []»). É o defeito que o FU-7 fecha.
- A câmara livre com abas visíveis fica como declarado no item 1, para decisão do Mestre.
