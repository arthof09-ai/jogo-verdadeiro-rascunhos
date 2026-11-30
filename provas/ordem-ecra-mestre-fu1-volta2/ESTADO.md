# ESTADO — ORDEM CORRECÇÃO DO ECRÃ DO MESTRE: FU-1 VOLTA 2 + RESSALVAS R1–R10

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Origem: sentença
`correccao-ecra-mestre-fu1-fu2/SENTENCA.md` (NÃO APROVADO 860, 29/11/2026 00:50). Ponto de partida `6468f20`.
Resumo para a conferência: `ESTADO-FINAL-FU1-VOLTA2.md`.

## Corridas

- **1.ª corrida** (29/11, a partir de 00:52, com retomas até ~20:07; parou de cada vez no limite de 5 h da conta —
  `corrida-fu1v2-antes-retoma-*.log`): commits `a4acfeb`, `c96cbec`, `a0c2671`, `423689b` (CI verde no `423689b`:
  Testes `46319362129`, Aparelhos `46319362075`, Sonda `46319362042`). Deixou por guardar: o R1 (o dedo rola as
  listas), o R7 (a 11b renomeada), a sede de provas desta ordem (não versionada) e um servidor de mesa órfão na porta
  8591 a servir o export antigo.
- **Retoma** (29/11, 20:30): uma só sessão desta ordem no clone (os ficheiros não mudaram enquanto eu lia; as
  últimas escritas eram das 20:04). A árvore suja era a da corrida anterior desta mesma ordem, não de outra — por isso
  continuei em vez de parar. Matei o servidor órfão (PID 2644, `--estatica=…/build-ecra-mestre-fu1v2/web`): a 1.ª
  corrida do retrato na retoma tinha ido a esse export antigo e foi deitada fora.

## O que a retoma mudou

1. **R1 só em retrato.** `_ao_no_novo` punha `PASS` nos botões novos das listas também fora do retrato; agora só com
   `retrato_web` (fora do retrato, o de sempre).
2. **Nenhum nome fora da vista em silêncio.** Na prova no navegador, depois de arrastar o tabuleiro (08c), 2 das 3
   figuras saíam da câmara e os nomes iam com elas **sem marca** (`nomes_vistos=1/3`, `escondidos=0`,
   `aviso_nomes=nao`). O indicador passou a contar também os nomes das figuras fora da câmara (`META_FORA`), com o
   texto «+N nomes ocultos» (o «+N nomes fora da vista» era mais comprido, a reserva do indicador alargava e
   empurrava a «Aliada Teste» 2,78 px CSS para fora no zoom 3 — o teste apanhou-o). Consola: `nomes_fora=n`. O teste,
   a guarda web e o passo do CI exigem o indicador sempre que `escondidos + fora > 0`.
3. **A guarda web lê o ecrã assente.** Com o SwiftShader (o mesmo do CI), a 1.ª medida depois de «Esconder as abas»
   saía a meio do reenquadramento da câmara (2/3 nomes, `fora_css=19.72`) e a seguinte, 3 s depois, era 3/3 / 0,00. A
   guarda espera 3,5 s e lê a última medida do estado; a transitória fica no relatório (`transitoria`). **Não é
   tolerância:** o critério continua 0,0 / total, só no ecrã parado.
4. Ferramentas: `roteiro-toque.mjs` grava a medida da consola em cada foto (`medida`) e o início do screencast
   (`video.inicio_s`); `legendas-da-consola.py` faz as legendas do vídeo a partir da consola (denominador total).
5. Export novo, provas no navegador refeitas (04, 08, Sala/Gráficos), vídeo refeito, mutações refeitas (m1–m6 contra
   o código final, m7 e m8 novas), suites e CI.

Pormenor das medidas, provas e erratas: `ESTADO-FINAL-FU1-VOLTA2.md`.
