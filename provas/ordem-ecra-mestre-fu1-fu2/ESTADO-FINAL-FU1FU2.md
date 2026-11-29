# ESTADO-FINAL — ORDEM ECRÃ DO MESTRE: FU-1 + FU-2 e fecho da sentença F1/F2

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Fecho: 28/11/2026 (retoma depois do limite
de 5 h da 1.ª corrida). Origem: sentença F1+F2 (APROVADO COM RESSALVAS 870). Pormenor por passo: `ESTADO.md`.
Sede: `provas/ordem-ecra-mestre-fu1-fu2/`; casa: `correccao-entrada\ecra-mestre-fu1-fu2\`. **Nenhuma mecânica
mudou** (`rede.gd`, `validar_entrada.gd`, servidor e regras intocados): só lugares, tamanhos e textos do ecrã do
Mestre em retrato na web, a medida, os testes e as provas.

## Parte A — antes do ensaio

| Item | O que se fez | Medida | Prova |
|---|---|---|---|
| **FU-1** nomes 3D × caixas | os nomes desviam-se das caixas **no ecrã** (offset do Label3D, linear no ecrã); o que não cabe esconde-se nesse quadro; só no retrato da web | **0 nomes sobre caixas** em 2 estados × 7 enquadramentos e em todas as situações do F1; letra mín. 14,0014 px CSS | teste 153/153; consola do export `nomes_sobre_caixas=0/2` (abas visíveis), `0/3` (escondidas); `prova-final/mestre-retrato/04a–04f, 08a–08c` |
| **FU-1** cabeça da caixa | intervalo de 0,6 letra entre «Ordem de turnos» e «Modo iniciativa»; tudo dentro da caixa | intervalo ≥ 48 u; o texto do botão dentro do botão | teste; fotos 04/08 |
| **FU-2** fila da aba Mesa | «Procurar» com meia letra de folga de cada lado; listas que rolam com 6 px CSS à direita; folha com 4 px CSS por dentro | folga **7,50 / 7,50 px CSS**; acaba 7,6 px CSS antes da borda à vista | teste; `prova-final/mestre-retrato/06-aba-mesa.jpg`; `f2-guarda/final-web-06-…` |
| **FU-2** `fora` nos glifos | fim do glifo a ≥ 2 px CSS da borda à vista (4 bordas, contentor que corta, barra de rolar); nomes 3D pelo rectângulo do texto | `fora_css=0.00` em todas as abas no export | consola; a prova web do CI toca na «Mesa» e lê a medida dela |

**Os guardas disparam.** Teste sem cabeça (`mutacoes/`): sem as caixas → 49 falhas; o desvio da árvore deixada → 30;
cabeça colada → 2; «Procurar» sem folga → 3; defeito original → 3 (`fora` 1,25 px CSS); defeito original com o `fora`
só por rectângulos → só 1 (a da folga: os rectângulos não o vêem, os glifos sim); aviso por cima → 1. **No navegador,
o defeito original** (export à parte): **PROVA WEB FALHOU** «aba Mesa … (1.25 px CSS fora)», os dois passos do CI
**exit 1**; com o export final: **PROVA WEB OK**, os dois passos **exit 0** (`f2-guarda/`).

**Achados corrigidos pelo caminho** (vistos nas provas desta ordem, mesmo critério «nada de texto sobre texto»): o
aviso da 1.ª entrada estava por cima do «Entrar na câmera livre» (foto 10; `ced5eb1`); na câmara livre, o 1×/2×/4×
tinha 18,75 px CSS e a dica tocava no manípulo e no ▲ (`5378568`); o «Escolher outra» começava em x = 0 e o «limpo» do
Ambiente acabava a 0,75 px CSS da borda.

**Vídeo do fluxo em retrato** (o aspecto mudou): `prova-final/ecra-mestre-retrato-fu1fu2.mp4` — porta → PIN →
ecrã do Mestre → esconder as abas → pinça e arrasto → mostrar → arrasto, pinça → câmara livre → abas Sala, Mesa,
Agir, Figuras. **ffprobe:** h264 720×1280, **1963 quadros, 65,43 s**, `ftyp moov free mdat`, descodifica inteiro com
0 erros (`prova-final/ffprobe.txt`, sha `48c1a2f7…`). `folha-video-retrato-fu1fu2.jpg` é uma **montagem de 10
miniaturas** do mp4. Gravado com a GPU do PC, Chromium sem janela (nada no ecrã do dono).

## Parte B — fecho da sentença

| Item | Feito |
|---|---|
| **FU-6** | errata à cabeça do ESTADO-FINAL e do ESTADO da F1/F2: mínimo **13,9964 px CSS** (folha encolhida); retirado o «resto ≥ 14,4»; o que desceu foi o «· dinâmica (pelas acções)»; o cruzamento também com as abas visíveis; `export.index_pck_sha256 = 9c891f15…` nos 3 JSONs da F2 (o mutado usa o mesmo pck: a mutação é na porta HTML) |
| **FU-7** | `video` do roteiro de retrato da F1 a partir do mp4 entregue: **1301 quadros / 44,93 s** (o screencast, 1632 / 42,48 s, fica em `video.screencast`); o roteiro da paisagem tem o campo («não gravou vídeo»); a folha legendada como montagem. Os roteiros desta ordem têm o mesmo campo (`ferramentas/video-no-roteiro.py`) |
| **FU-8** | consola com 2 casas arredondadas para baixo (13,9964 → «13.99»); toque **≥ 44,00** exactos no teste, na prova web e no CI (medido 44,0043); a folha ≥ 95 % (342 de 360 px CSS) declarada como critério |
| **FU-9** | menu «Gráficos» aberto e medido no teste (3 linhas de **44,07 px CSS**, letra 15,00, dentro do ecrã); aviso da 1.ª entrada fotografado (e corrigido, acima); a borda de baixo conta no `fora`; folha encolhida no export `folha=[0, 440, 360, 200]`, `fora_css=0.00` |
| **FU-11** | teste retrato → paisagem → retrato (o mesmo arranjo); `_ao_no_novo` exclui `_retratos`; título mudado em jogo fica; Chrome morto com a árvore no retry e no fecho (0 órfãos depois de todas as corridas); corpo do `tocar()` abaixo |

O `tocar()` da prova web do CI (`rascunhos/servidor/aparelhos/prova-web.mjs`), o toque verdadeiro do CDP no centro do
elemento da porta HTML:

```js
const tocar = async (sel) => {
  const c = await avaliar(`(() => { const e = document.querySelector(${JSON.stringify(sel)}); if (!e) return null; const b = e.getBoundingClientRect(); return b.width > 0 ? [b.x + b.width / 2, b.y + b.height / 2] : null; })()`);
  if (!c) throw new Error(`a porta não mostra ${sel}`);
  await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: c[0], y: c[1] }] });
  await new Promise((r) => setTimeout(r, 60));
  await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await new Promise((r) => setTimeout(r, 250));
};
```

## Suites e CI

**PC** (`suites/`, código final): servidor 459/459, rodar_testes 333/333, abrir_mestre 67/67, pecas_mestre 337/337,
medir_mestre 0 falhas (largura 864/864), hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123, camera_segue
22/22, canário 10/10, aparelhos_f2 46/46, abrir_scripts 115/0, **ecra_mestre_retrato 153/153**; prova web OK.

**CI** (`arthof09-ai/jogo-verdadeiro-rascunhos`):

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `7671cb2` (passo A, 1.º) | `46212317764` success | `46212317781` success | `46212317750` success |
| **`ff35be5` (código final)** | **`46215347182` success 10/10** — «153 de 153» | **`46215347237` success 6/6** — «aba Mesa … (0 px CSS fora)», «ok: o Mestre entrou pelo PIN por toque» | **`46215347190` success** |
| `7c51ace` (provas) | — | — | `46216175308` **failure**: caminhos do PC nos cabeçalhos dos `.diff` das mutações (meu); redigidos e o guião passou a usar rótulos relativos no commit seguinte |

O commit deste ESTADO-FINAL (só documentos, os `.diff` redigidos e o guião das mutações) não se pode citar dentro de
si; o resultado do CI dele vai no relatório da corrida.

**Export guardado (F9):** `<casa>/fable-mapa/build-ecra-mestre-fu1fu2/web/`, `index.pck` SHA-256
`f9e46a25ce64bf1e5e2c14276bc2ae1a4f9e1393f749569a155fbcc41ccc9231` (código `ced5eb1`), **ao lado** do anterior
`build-ecra-mestre-f1/web/` (`9c891f15…`, intocado). Nenhum dos dois se apaga antes de a conferência desta ordem fechar.

## Para a conferência

1. **Só emulação**: Chromium com ecrã de celular emulado (360×640, DPR 3, toque do CDP). Nenhum celular de verdade.
2. **A aba Sala não rolou no navegador** com o toque emulado nem com a roda (o «Gráficos» fica abaixo da dobra; o menu
   foi aberto e medido no teste sem cabeça). Não sei se é da emulação ou do jogo: pede-se confirmar num celular
   verdadeiro que as abas rolam com o dedo.
3. **Nomes escondidos:** com as abas visíveis, a caixa da ordem ocupa 271×109 de 360×230 px CSS; ficam à vista 2 dos 4
   nomes da fixture (os outros escondem-se nesse quadro, nunca por cima de texto). Os nomes que descem para baixo da
   caixa afastam-se da figura (as figuras ficam por baixo da caixa translúcida). Esconder as abas ou desligar a caixa
   (aba Sala) mostra-os todos.
4. Os glifos «⟲», «▲» e «▼» da câmara livre saem quadrados (a letra do jogo não os tem; como o «◂» já relatado na
   F1). Anterior a esta ordem; não mexi.
5. A paisagem 640×360 ficou como na F1 (`prova-final/mestre-paisagem/04-ecra-do-mestre.jpg`).
