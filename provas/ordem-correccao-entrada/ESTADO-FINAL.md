# ESTADO-FINAL — ORDEM CORRECÇÃO DA ENTRADA (achado do ensaio de 27/11)

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Fecho: 28/11/2026.
Pormenor e provas: `ESTADO.md` (nesta pasta).

## O que se entrega

A porta do jogo verdadeiro na web (Mestre e jogadora) deixou de ser a caixa desenhada pelo Godot dentro do canvas e
passou a ser **HTML por cima do canvas, com `<input>` nativos e o aspecto do protótipo** `jogo-t1` (REF_133,
gh-pages `410dd02`): a arte a ecrã inteiro com o loop, as placas de ouro, os painéis escuros com moldura de ouro,
retrato e paisagem. Windows e Android não mudam (lá continua a caixa do Godot). Nenhuma mecânica do jogo mudou.

| Causa medida (passo 1) | Correcção |
|---|---|
| A — `experimental_virtual_keyboard=false` + `div.ime` invisível re-focada por temporizador: o texto do teclado do celular não chegava ao jogo | `<input>` nativos, focados dentro do toque (o teclado abre; `insertText` escreve) |
| B — escala contada em px de aparelho com DPR 3: caixa de 81 px CSS num ecrã de 360 | a porta é CSS em px de CSS: painéis a 84 % da largura em retrato, letra 13–17 px |
| C — painel cinzento-azulado, nada do protótipo | regras e medidas do `entrada.css` do protótipo |

## Critério de aceitação

| Ponto | Resultado | Prova |
|---|---|---|
| 360×640 e 640×360: a caixa lê-se sem zoom | **sim** — com a ressalva das placas em paisagem (9,27 px CSS, **iguais às do protótipo**) | `prova-final/*.jpg`, `jogo-paisagem.json` vs `proto-paisagem.json` |
| tocar no campo foca e os dígitos aparecem | **sim** — `INPUT#ent-pin`, `valor_len 8` | `entrada-mestre-retrato.mp4`, `mestre-retrato/roteiro.json` |
| «Entrar como Mestre» completa com o PIN fixo | **sim** — ecrã do Mestre | idem |
| o fluxo da jogadora (nome + senha) completa | **sim** — `ROOM_SNAPSHOT seq=5 fase=combate`, arena | `entrada-jogadora-paisagem.mp4` |
| vídeo abre e reproduz (moov) | **sim** — h264, `ftyp moov mdat`, descodifica inteiro | `prova-final/ffprobe.txt` |
| suítes verdes | **sim** — no PC e no CI | abaixo |

## CI (GitHub Actions, `arthof09-ai/jogo-verdadeiro-rascunhos`)

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `0741984` passo 1+1b | `46084161620` success | `46084161610` success | `46084161650` **failure** (caminhos do PC nas provas) |
| `2cc1805` passo 2 | `46160941657` **failure** (`retoma-pc`: listas por actualizar) | `46160941646` success — entrada por toque ok | `46160941652` **failure** (os mesmos caminhos) |
| `52f3427` redacção | `46161065164` **failure** (`retoma-pc`, idem) | `46161065167` success | `46161065160` success |
| **`b016ab4` prova** | **`46161590274` success, 10/10 jobs** (incl. `retoma-pc`) | **`46161590270` success, 6/6 jobs** — `web-chromium`: «tocar no nome foca um `<input>`», «o nome escrito aparece», «a porta saiu da frente», `falhas do relatório: []` | **`46161590248` success** |

As três falhas intermédias foram minhas (esqueci a redacção dos caminhos e o `actualizar-listas.py`); a ponta está
verde nos três workflows.

**O CI agora testa o toque:** a prova web do `f2-aparelhos.yml` entra por toque em 360×640 DPR 3 com
`Input.insertText` (o caminho do celular), e um passo novo chumba o job em qualquer falha da prova web, salvo a
repetibilidade ±10 % da V1.0 (ressalva B1.3 do fecho-4dez, que continua por decidir).

**Suites no PC** (`suites/resumo.txt`): servidor 459/459, rodar_testes 333/333, abrir_mestre 67/67, pecas_mestre
337/337, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123, canário 10/10, camera_segue 22/22,
abrir_scripts 114 scripts/0 falhas, aparelhos_f2 e medir_mestre exit 0, validador verde.

## Para o coordenador decidir / conferir

1. **ACHADO — o ecrã do Mestre a seguir à porta nasce minúsculo num celular em retrato** (`prova-final/mestre-retrato/05-ecra-do-mestre.jpg`).
   É a causa B nas cenas do jogo, fora do âmbito desta ordem («é só a porta»). Se o Mestre ensaiar em retrato,
   passa a porta e encontra isto. Recomendo uma ordem curta (escala das cenas na web) antes de 03/12, ou ensaiar em
   paisagem.
2. Confirmar que o protótipo de referência é o `jogo-t1` do gh-pages `410dd02` (a pasta `prototipo-referencia\` não
   existia quando a ordem começou; fui eu que a pus lá).
3. Fora da porta, de propósito: «Entrar com o Google» e «Configurações» (o jogo não os tem — seriam botões de
   enfeite). Placas em paisagem com 9,27 px CSS como no protótipo — um número a mudar se o Mestre achar pequeno.
4. A conferência pede tocar na caixa num **celular de verdade**: aqui só houve Chromium com ecrã de celular emulado.
   O teclado real (iOS/Android) não foi visto por mim.
