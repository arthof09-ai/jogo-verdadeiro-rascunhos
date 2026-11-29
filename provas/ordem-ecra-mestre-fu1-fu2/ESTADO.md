# ESTADO — ORDEM ECRÃ DO MESTRE: FU-1 + FU-2 (antes do ensaio) e fecho da sentença F1/F2

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Início: 28/11/2026 19:35 (1.ª corrida,
parou no limite de 5 h da conta aos ~12 min, árvore por guardar); retoma 22:34 a partir da árvore deixada.
Origem: sentença da conferência F1+F2 (APROVADO COM RESSALVAS 870). Sede: `provas/ordem-ecra-mestre-fu1-fu2/`;
casa: `correccao-entrada\ecra-mestre-fu1-fu2\` (espelho).

## Minuto zero da retoma

- Uma só sessão desta ordem no clone (a da retoma, lançada 22:34); nada mais a mexer na árvore.
- A 1.ª corrida deixou 7 ficheiros modificados (FU-1, FU-2, FU-8, FU-9 e FU-11 começados). O teste do retrato, nessa
  árvore, dava **114/150** — o desvio dos nomes não funcionava (abaixo). `nomes_sem_sobrepor.gd` ficou com CRLF;
  reposto em LF (o diff real é só o do FU-1).

| Passo | Estado |
|---|---|
| A1 FU-1 nomes 3D × caixas + cabeça da caixa | **FEITO no código** — teste 150/150; provas no navegador: por fazer |
| A2 FU-2 fila da aba Mesa + `fora` nos glifos | **FEITO no código** — idem |
| B3 FU-6 números e frases do ESTADO-FINAL F1/F2 | por fazer |
| B4 FU-7 roteiros (campo `video`, legenda da folha) | por fazer |
| B5 FU-8 guarda com 2 casas e limiares exactos | **FEITO no código** (teste + prova web + CI) |
| B6 FU-9 menu «Gráficos», aviso, borda de baixo, folha encolhida no export | menu e borda de baixo no teste; export por fazer |
| B7 FU-11 arestas | rotação ida-e-volta, `_ao_no_novo`, título em meta: no teste; `tocar()` e Chrome órfão por fazer |

## Passo A (código) — o que estava partido na árvore deixada e como ficou

**Causa do 114/150:** o desvio contra as caixas mexia o nome na **altura do mundo** (`position.y`), com a conta
linear «px por metro para cima». Com a câmara inclinada sobre o tabuleiro isso não é linear: para «descer» 100 px no
ecrã o nome ia a −13,7 m (debaixo do chão) e no ecrã ficava quase onde estava, **por cima da caixa da ordem**; e, mais
longe da câmara, a letra mínima já não batia (5,5–8 px CSS no panorama e no zoom 2). Sonda: o «Lobo Teste 1» com
`position.y = −13,75` e a caixa no ecrã em `[553, 752, 773×117]` u, dentro da caixa da ordem `[80, 349, 1445×580]` u.

**Correcção (`cenas/comum/nomes_sem_sobrepor.gd`, só quando o ecrã dá caixas — o retrato do Mestre na web):** com
caixas, todo o arranjo (afastar dos outros nomes, encostar para dentro dos lados, descer para baixo das caixas) faz-se
**no ecrã**, pelo `offset` do Label3D (px da letra, no plano virado para a câmara — linear no ecrã); a altura no
mundo fica a de base. O que não cabe fora das caixas e dentro do tabuleiro esconde-se nesse quadro (volta a medir-se a
cada quadro). Sem caixas (arena da jogadora, paisagem, Windows, Android) o código de sempre, intocado.

Outras correcções sobre a árvore deixada:
- `controlos_camara_livre.gd`: o 1×/2×/4× da câmara livre tinha só a altura do texto (**18,75 px CSS**, apanhado pelo
  teste novo que entra na câmara livre); agora 44 px reais como os outros controlos do ficheiro, por cima do ▲ ou, se
  aí tocasse no «Voltar»/na dica, à esquerda do ▲.
- teste: o menu «Gráficos» medido nas unidades certas (as do ecrã que o embute, 1920 de largo; antes tomava-as por px
  de aparelho); o título de aba mudado conferido sem o enchimento NBSP (o teste tirava espaços normais).

**`ecra_mestre_retrato.gd`: 150/150** (`suites/ecra_mestre_retrato.log`). Em 2 estados (abas visíveis / escondidas) ×
7 enquadramentos (câmara do jogo, fixa zoom 1/2/3, 360° rodada, panorama, câmara livre) e em todas as situações do F1:
**0 nomes 3D sobre caixas**, `fora` (glifos, 4 bordas, contentores que cortam, nomes 3D) **0,00 px CSS**, letra mín.
**14,0014** px CSS, toque mín. **44,0043** px CSS. Nomes à vista: 2 de 4 com as abas visíveis (o resto não cabe fora
da caixa da ordem nesse tabuleiro de 360×230 px CSS e esconde-se), 3–4 de 4 com as abas escondidas.
«Procurar»: folga 7,50 / 7,50 px CSS, dentro da aba. Menu «Gráficos»: 3 linhas de 44,07 px CSS, letra 15,00 px CSS.

Suites no PC (`suites/`): rodar_testes 333/333, abrir_mestre 67/67, pecas_mestre 337/337, medir_mestre 0 falhas
(largura 864/864), hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário 10/10,
aparelhos_f2 46/46, abrir_scripts 115/0, servidor 459/459, ecra_mestre_retrato 150/150. 0 erros de script.
