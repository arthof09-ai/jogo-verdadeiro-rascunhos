# ESTADO-FINAL — ORDEM CORRECÇÃO DO ECRÃ DO MESTRE NA WEB (F1) + CI DO PIN (F2)

> **Errata (FU-6/FU-7, 28/11/2026, ordem FU-1+FU-2, sentença 870):** (1) o menor texto medido foi **13,9964 px CSS**
> (nome 3D «Orc Verdadeiro Teste 1 (Orc 1)», folha encolhida — `medidas-retrato.json`), não 14,0: a consola dava 1 casa
> arredondada; continua acima dos 13 do critério. (2) Retirado o «o resto ≥ 14,4»: a tabela por texto não foi
> publicada. (3) O que desceu para a linha de baixo da cabeça da caixa foi o «· dinâmica (pelas acções)», não o botão
> «Modo iniciativa» (esse ficou colado a «Ordem de turnos»: «turnosModo»). (4) Os nomes cruzavam a caixa também com as
> abas **visíveis** (o estado por omissão), não só com elas escondidas. (5) `folha-video-retrato.jpg` é uma **montagem de
> 10 miniaturas** tiradas do mp4, não um fotograma. (6) Os JSONs de `f2/` citam agora o `index.pck` (`9c891f15…`); o
> campo `video` dos roteiros vem do mp4 entregue (1301 quadros / 44,93 s), e o da paisagem diz que não houve vídeo.
> Correcções desses defeitos e provas: `../ordem-ecra-mestre-fu1-fu2/`.

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Fecho: 28/11/2026.
Origem: sentença da conferência CORRECÇÃO DA ENTRADA (APROVADO COM RESSALVAS 870). Pormenor e provas: `ESTADO.md`.
Sede: `provas/ordem-ecra-mestre-f1-f2/`; casa: `correccao-entrada\ecra-mestre-f1-f2\` (byte-idênticas).

## F1 — o ecrã do Mestre em retrato na web

**Causa (lida na construção, `cenas/mestre/mestre.gd`):** a mesma causa B da porta — o mínimo de 13 px contado em px de
aparelho (DPR 3 → 4,3 px CSS) — e a folha sempre ao lado do tabuleiro (a faixa de ~197 de 360 px).

**Correcção, só na web e só em retrato** (paisagem, Windows, Android e testes iguais; nenhuma mecânica; arena da
jogadora e porta intactas): letra e toque contados em px CSS; folha por baixo do tabuleiro, a toda a largura; abas,
botões e campos com ≥ 44 px CSS; «Esconder/Mostrar as abas»; caixa da ordem com o «· dinâmica (pelas acções)» noutra linha (errata 3) e presa ao
tabuleiro; nomes das figuras com ≥ 14 px CSS no ecrã.

| Critério | Medido | Prova |
|---|---|---|
| usa a largura do ecrã em 360×640 | folha **360 de 360 px CSS** (antes ~197) | `ecra_mestre_retrato.gd`; consola do export `folha=[0, 230, 360, 410]` |
| nenhum texto < 13 px CSS | **menor 13,9964 px CSS** (nome 3D, folha encolhida; errata 1–2) em 6 abas, 3 cartões, escolha, aviso, caixa, folha encolhida | teste 54/54 (PC e CI); consola do export; `medidas-retrato.json` |
| área de toque ≥ 44 px CSS | **menor 44,0 px CSS** (botões, abas, campos) | idem |
| vídeo do fluxo em retrato (PIN → ecrã do Mestre → arena) | `prova-final/ecra-mestre-retrato.mp4`, 720×1280, 44,9 s | ffprobe: h264, `ftyp moov free mdat`, descodifica inteiro, 0 erros; `folha-video-retrato.jpg` = montagem de 10 miniaturas tiradas do mp4 (errata 5) |
| capturas em retrato e paisagem | `prova-final/mestre-retrato/01–09`, `mestre-paisagem/01–04` | paisagem com o arranjo de antes |

## F2 — o PIN com guarda no CI

A prova web do CI (`aparelhos/prova-web.mjs`) entra **também como Mestre**, pelo mesmo caminho de toque da jogadora
(tocar → `INPUT#ent-pin` focado → `Input.insertText` → «Entrar»), e um passo novo do `f2-aparelhos.yml` chumba o job
sem a entrada do Mestre ou com qualquer falha dela (fail-closed). **O guarda dispara:** com a regressão do PIN
(`f2/mutacao-pin.diff`), a prova falha e os dois passos do CI dão exit 1; com o export bom, exit 0.

## CI (GitHub Actions, `arthof09-ai/jogo-verdadeiro-rascunhos`)

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `9429af0` F1 (+ listas) | `46189828353` **success 10/10** (passo do F1 54/54) | `46189828388` **failure** — só `qr`: o Chrome não abriu o DevTools em 10 s; `web-chromium` success | `46189828359` **success** |
| **`61ad397` F2 (+ listas)** | **`46190635073` success 10/10** | **`46190635097` success 6/6** — passo novo «A entrada do Mestre pelo PIN por toque» **success** | **`46190635101` success** |

A falha do `qr` não foi de teste: o mesmo erro tinha chumbado `qr` e `web-chromium` em `46162166752` (`f00be55`, o
ESTADO-FINAL da ordem anterior, depois do CI verde que esse ESTADO declarava em `b016ab4`). O arnês do navegador
espera agora até 45 s, com 2.ª tentativa e o stderr do Chrome no erro (`c016a6c`).

**Suites no PC:** servidor 459/459, rodar_testes 333/333, abrir_mestre 67/67, pecas_mestre 337/337, medir_mestre 0
falhas (largura 864/864), hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário
10/10, aparelhos_f2 46/46, abrir_scripts 115/0, **ecra_mestre_retrato 54/54**, validador 9+30/0, mutação da largura
apanhada (4 falhas D-AUD-14), prova web no PC OK (jogadora + V1.0 + Mestre).

**Export desta ordem guardado (F9):** `<casa>/fable-mapa/build-ecra-mestre-f1/web/`, `index.pck` SHA-256
`9c891f15a5a40739bf3d81d68a1bef2d55e2c8e5a934b7c2845990245d586971`. Não se apaga antes de a conferência fechar.

## Para a conferência (limitada a F1 + F2)

1. **Só emulação:** Chromium com ecrã de celular emulado (360×640, DPR 3, toque do CDP). Nenhum celular de verdade.
2. **Paisagem 640×360:** o ecrã do Mestre ficou como estava — letra 22 u = **7,3 px CSS** (fora do critério; a
   conferência viu-o legível). Decidir se também se quer ≥ 13 px em paisagem.
3. **Achado — aba Mesa, «Nome da criatura ou do NPC»:** é um `LineEdit` do Godot; na web é a causa A da porta (o
   teclado do celular não escreve lá). Não é escala; pede ordem própria antes de o Mestre procurar fichas no celular.
4. Com as abas visíveis (por omissão) e com as abas escondidas (errata 4), os nomes das figuras cruzam-se com a caixa da ordem (translúcida; desliga-se na aba Sala).
5. O glifo «◂/▸» do botão de encolher não existe na letra do jogo (quadrado) — em retrato passou a texto; em
   paisagem continua o quadrado (não mexi).
