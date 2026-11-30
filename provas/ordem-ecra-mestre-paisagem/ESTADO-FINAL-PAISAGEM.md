# ESTADO-FINAL — ECRÃ DO MESTRE: PAISAGEM ≥ 13 px (ORDEM-PAISAGEM, decisão do Mestre 28/11 19:45)

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Início: 29/11/2026, 21:40, depois de a
FU-1 volta 2 fechar (`6344c00`, 21:32). Fecho: 30/11/2026, retoma das 01:30 (a corrida parou às 23:24 no limite de
5 h, com o código e as provas já feitos e à espera do CI de `e55e656`). Uma só sessão neste clone. Sede:
`provas/ordem-ecra-mestre-paisagem/`. Pormenor de cada passo: `ESTADO.md`.

**Nenhuma mecânica mudou.** Desde `6344c00` mudaram só: o ecrã do Mestre (`mestre.gd`, `arena_mestre.gd`: só a ordem do
`_process`; `controlos_camara_livre.gd`: onde se põe o «1×/2×/4×»), a câmara (`camera_mesa.gd`: afasta-se com o zoom
por omissão em paisagem na web), o teste (`ecra_mestre_retrato.gd`), a prova web (`aparelhos/prova-web.mjs`) e o CI
(`f2-aparelhos.yml`). Nenhum toque em `rede.gd`, `validar_entrada.gd` nem no servidor de jogo.

## O que a ordem pedia, e o que está feito

| Pedido | Feito | Prova |
|---|---|---|
| 1. Paisagem (640×360 CSS): menor letra **≥ 13 px CSS** (era 7,3), menor toque **≥ 44** — folha, abas, caixa da ordem e botões | Letra e toque em px CSS nas duas orientações (`web_css`). Em paisagem a folha fica à direita, a toda a altura, com a caixa da ordem na faixa do topo; a coluna 1 rola. Paisagem: **14,0000 / 44,0000** no teste sem cabeça, **13,99 / 44,00** no navegador e no CI | `ESTADO.md` passo 1; `suites/ecra_mestre_retrato.log`; `ci/aparelhos-46339332497-mestre.txt` |
| 1. O retrato não pode piorar: folha 360/360, 13,9964 / 44,0043 mantidos | Retrato **14,0013 / 44,0043** no teste (iguais aos da FU-1 volta 2; o teste falha se descerem destes), folha `[0,230,360,410]` = **360/360** no navegador e no CI | idem |
| 2. Guarda alargada às duas geometrias, com a medida de glifos do FU-2 | Teste sem cabeça: a bateria corre em retrato e em paisagem; `_minimos_por_geometria` falha se qualquer mínimo cair. Prova web e CI: 10 estados por geometria, fail-closed (sem a paisagem no relatório, chumba). Guarda nova `textos_sob_caixa` | `ESTADO.md` passo 2; mutações p1–p8 (todas chumbam) |
| 3. Re-prova: paisagem (folha aberta, encolhida, abas visíveis e escondidas) e retrato repetido; nomes 3D × caixa continua desfeito | 14 fotos por geometria, cada uma com a medida da consola que valia nela (`assente=sim`). Em todas: `nomes_sobre_caixas=0`, `fora_css=0.00`, `textos_sob_caixa=0`, `glifos_em_falta=0` | `prova-final/mestre-paisagem/`, `prova-final/mestre-retrato/`, `roteiro.json` |

## Medidas das duas geometrias

**Teste sem cabeça** (`ecra_mestre_retrato.gd`, código final `e55e656`, **657/657**):

| Geometria | Medidas | Menor letra (px CSS) | Menor toque (px CSS) | fora máx | nomes sobre caixas |
|---|---|---|---|---|---|
| retrato 360×640 | 31 | **14,0013** | **44,0043** | 0,00 | 0 |
| paisagem 640×360 | 31 | **14,0000** | **44,0000** | 0,00 | 0 |

**Navegador** (export final, mesa de prova com 3 figuras; o mesmo no PC e no CI):

| Estado | Retrato: letra / toque · folha · nomes à vista / colados | Paisagem: letra / toque · folha · nomes à vista / colados |
|---|---|---|
| ao entrar, abas visíveis (folha aberta) | 14,00 / 44,00 · `[0,230,360,410]` · 3/3 / 3/3 | **13,99 / 44,00** · `[276,0,364,360]` · 3/3 / 3/3 |
| abas escondidas (folha encolhida) | 14,00 / 44,00 · `[0,400,360,240]` · 3/3 / 3/3 | **14,00 / 44,00** · `[336,0,304,360]` · 3/3 / 3/3 |
| 6 abas, abas outra vez, câmara livre, de volta | ≥ 14,00 / 44,00 | ≥ 13,99 / 44,00 |

O 13,99 é a consola a arredondar para baixo (2 casas, para baixo) a letra de um nome 3D. *(Errata da PAISAGEM VOLTA 2:
aqui estava «de 13,9966–14,0000 px CSS»; o 13,9966 não tem fonte — o teste sem cabeça mede 14,0000 e o navegador só
imprime 2 casas. Retirado.)* Em todos os 20 estados das duas geometrias: fora 0, 0 nomes sobre caixas, 0 textos sob a caixa, 0 glifos em
falta, nenhum nome fora da vista sem indicador.

## Suites no PC (código final `e55e656`, corridas na retoma de 30/11, `suites/`)

ecra_mestre_retrato **657/657**, rodar_testes **333/333**, pecas_mestre **337/337**, abrir_mestre **67/67**,
medir_mestre **«0 falha(s), 0 sem medida»**, aparelhos_f2 **46/46**, hud_acoes 70/70, caixa_jogadora 70/70,
caixa_janela 123/123, camera_segue 22/22, canário 10/10, abrir_scripts 116 scripts 0 falhas, medir_painel_config
«0 falha(s)», abrir_clareira 22/22, servidor **459/459**. Todas com exit 0 (`suites/resumo-cliente.txt`).
Prova web no PC: **PROVA WEB OK** com `--gpu` e sem ele (SwiftShader, como o CI), e o passo do CI copiado à letra dá
**exit 0** (`f2-guarda/passo-ci-mestre-final.txt`, `passo-ci-mestre-swiftshader-assente.txt`).

## CI (`arthof09-ai/jogo-verdadeiro-rascunhos`, `fable/integracao-50`)

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `0a3e846` passo 1 | `46332018378` **failure**: `retoma-pc`, as listas da retoma por refazer (refeitas em `4b28fa1`) | `46332018349` **failure**, com **duas** falhas: a transitória do Mestre (ver abaixo) **e** «na arena, a porta HTML saiu da frente (o toque é do jogo)» *(errata da volta 2: esta 2.ª falha faltava aqui; ver abaixo)* | `46332018364` success |
| `4b28fa1` listas | `46332059216` success | `46332059031` success | `46332059049` success |
| `a3dac82` passo 2 + listas (o push levou também `3a6d319`, o passo 2) | `46335550191` success | `46335550301` **failure**: a transitória | `46335550159` success |
| `7d90671` passo 3 + listas | `46336215200` success | `46336215107` **failure**: a transitória, ainda com a espera por tempo | `46336215167` success |
| **`e55e656` (código final: `d74ac86`, `assente=sim`, + listas)** | **`46339332479` success** | **`46339332497` success**: «PROVA WEB OK», retrato «letra 14 / toque 44, folha [0,230,360,410], 10 estados medidos», paisagem «letra 13.99 / toque 44, folha [276,0,364,360], 10 estados medidos», «falhas do Mestre: []» | **`46339332487` success** |

**Commits sem runs** *(errata da volta 2)*: `3a6d319`, `2f2cc4f` e `d74ac86` não têm runs (`gh api …/actions/runs?head_sha=`
dá 0 para os três). Não falharam: cada um foi no mesmo push que o commit das listas que se lhe seguiu, e o CI corre na
ponta de cada push. A API de actividade do ramo dá os pushes `4b28fa1→a3dac82` (leva `3a6d319`), `a3dac82→7d90671`
(leva `2f2cc4f`) e `7d90671→e55e656` (leva `d74ac86`) (`../ordem-ecra-mestre-paisagem-volta2/ci/pushes-integracao-50.txt`).
Os runs da ponta correram com o código desses commits.

**A porta HTML no `0a3e846`** *(errata da volta 2)*: é **outra** falha, não a transitória do Mestre. A prova espera 4 s
fixos depois do `ROOM_SNAPSHOT` e lê se a porta saiu da frente. Nesse runner a porta só se escondeu a 29,3 s, depois da
verificação (o `ROOM_SNAPSHOT` foi a 19,5 s). Destino: **não voltou** em `a3dac82` nem em `7d90671` (os dois com «ok»),
e está verde desde `e55e656`. Em **27** corridas dos Aparelhos deste ramo em que a verificação existe no log *(errata da volta 3: dizia «27 corridas
com log»; a série tem 40 corridas com log, e em 13 delas a linha da verificação não existe)*, **26 «ok» e 1 «FALHA»** (a do
`0a3e846`), e em todas as 26 a linha «entrada: escondida» sai antes da verificação; só no `0a3e846` sai depois
(`../ordem-ecra-mestre-paisagem-volta2/ci/porta-html-serie.txt`; excerto do log em `…/ci/aparelhos-46332018349-0a3e846-porta.txt`).
É da mesma família da do Mestre (uma espera por tempo fixo num runner lento), mas noutra verificação e com outra cura
por fazer: a espera de 4 s da porta não foi mexida nesta ordem nem na volta 2.

**A transitória:** a transitória do Mestre aparece nos três chumbos dos Aparelhos (`0a3e846`, `a3dac82`, `7d90671`),
sempre no **retrato**, «abas escondidas», a ler a medida a meio do reenquadramento (no SwiftShader do CI um quadro pode
levar segundos). *(Errata da volta 3: dizia «os três chumbos dos Aparelhos foram no retrato, "abas escondidas"», como se
fosse a única falha dos três. No `0a3e846` o chumbo tem também a falha da porta HTML, que é outra verificação e não a
transitória: ver a tabela acima e a secção da porta.)* A cura não ganhou tolerância nenhuma: o ecrã
diz quando está assente (`assente=sim`: câmara, offsets, tabuleiro e nomes parados há 10 quadros) e a prova só lê a
medida depois disso (`ESTADO.md`, fim do passo 2). O excerto do CI verde está em `ci/aparelhos-46339332497-mestre.txt`.

| `221a3ae` 1.ª versão deste ESTADO-FINAL (só documentos) | `46354256862` success | `46354256793` **cancelled**: o job `web-chromium` bateu no tecto de **15 min** a meio da paisagem (aba Ambiente), com tudo «ok» até lá. Este runner foi cerca de 2× mais lento: o Mestre começou aos 240 s e ia nos 837 s; em `e55e656` foi de 189 a 616 s *(errata da volta 2: dizia «189 a 512 s»; o
log do run `46339332497` tem a 1.ª medida «mestre: ecra» a 188,9 s e a última a 616,2 s)*. Não foi uma medida a falhar | `46354256831` success |

**Tecto do job, não do critério:** com as duas geometrias e a espera pelo ecrã assente (até 45 s por estado), 15 min
não chegam num runner lento. O `web-chromium` passou para **30 min** (`f2-aparelhos.yml`, como o `exportar` e o
`android`). A medida, os mínimos e a espera não mudaram.

| **`4d68cb8` (o tecto a 30 min + este ESTADO-FINAL)** | **`46356115735` success** | **`46356115633` success**: o `web-chromium` levou **15 min 16 s** (com o tecto antigo teria sido cancelado outra vez). Retrato «letra 14 / toque 44, folha [0,230,360,410], 10 estados medidos», paisagem «letra 13.99 / toque 44, folha [276,0,364,360], 10 estados medidos», «falhas do Mestre: []» | **`46356115631` success** |

Nota sobre o `4d68cb8`: a consola da prova diz «PROVA WEB FALHOU (1)». A única falha é «repetir dá o mesmo ±10 %:
fps_p5 0.4 → 0.6», a repetibilidade de fps da V1.0 no SwiftShader. O CI exclui-a de propósito desde antes desta ordem
(`f2-aparelhos.yml`: «todas as falhas menos a repetibilidade ±10 % da V1.0»), e ela nada tem a ver com o ecrã do
Mestre. No `e55e656` a lista de falhas veio vazia.

O commit que acrescenta esta linha só traz este ficheiro e não se pode citar a si próprio. O CI dele vai no relatório
da corrida.

## Exports guardados (F9)

Ao lado dos anteriores (`build-ecra-mestre-f1`, `-fu1fu2`, `-fu1v2`, `-fu1v2-final`, `-fu1v2-mutado-m1`, todos lá),
**nenhum apagado**:

- `<casa>/fable-mapa/build-ecra-mestre-paisagem-final/web/`: o final, `index.pck` SHA-256
  `89c4175b5b3f0172bdd0d91c9e96d1eab6d1a81b8b9351c9f635d353e4064f75` (conferido na retoma). É o das provas.
- `-mutado-p1/web` (`b71860cf…`) e `-mutado-p2/web` (`ae6ab90b…`): as mutações que a guarda web apanha.
- `-intermedio-a5ebeebb`, `-intermedio-3b562f53`, `-intermedio-7e781f3f`, `-intermedio-907a696f`: intermédios que
  nenhuma prova final cita (o que são está em `ESTADO.md`).

## Para a conferência

1. **Só emulação** (Chromium com o celular emulado). O ensaio no celular real fica para depois.
2. **Custo da paisagem:** com as abas à vista, a área da aba fica com cerca de 2 linhas. A faixa da caixa da ordem
   (~127 px CSS) e a coluna 1 ficam com o resto dos 360 px. A aba Sala mostra o «Terminar batalha» e rola para o resto
   (`prova-final/mestre-paisagem/05-aba-sala.jpg`). Com um cartão aberto, a coluna 1 rola por dentro. Esconder as abas
   devolve largura ao tabuleiro (276 → 336 px CSS).
3. Em paisagem na web, com o zoom por omissão, a câmara afasta-se até 2× para os 4 nomes caberem colados no tabuleiro
   estreito. O zoom do Mestre (pinça) não muda.
4. A mesa de prova do navegador tem 3 figuras e a fixture do teste tem 4. Os números do navegador são «de 3».
5. O intermitente da FU-1 volta 2 (zoom 3, abas escondidas): 8 de 8 corridas limpas depois da cura (`intermitente/depois/`),
   contra 1 de 6 antes (`intermitente/antes/`). *(Errata da volta 2: dizia «foi resolvido»; 8 corridas contra uma base de
   1 de 6 não o provam. As corridas pós-cura no código final estão em `../ordem-ecra-mestre-paisagem-volta2/`.)*
