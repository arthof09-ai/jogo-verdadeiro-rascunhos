# VC4 item 4 — Plano 2 F5 §5 (D-AUD-02, parte decidida): a figura vê-se na água

Guião: `rascunhos/cliente/testes/figuras_no_lago.gd`. É uma rodada (rodada 4, como a `r-37z` da auditoria) com 3 figuras em casas FUNDAS do lago: a heroína (2,25 m), o orc (3,6 m) e o lobo (1,35 m, «marcador-lobo»). Corre na arena da jogadora a sério.

**Captura:** `lago-3-figuras-rodada-4.jpg` (janela 1280×720, GPU do PC). As três figuras vêem-se, cada uma com o anel à tona e o nome.

## O que fazia a figura desaparecer
- As duas arenas pousavam a figura no **leito** do lago: `Assentamento.pegada` só lê o relevo. A funda tem até 2,45 m (`LAGO_FUNDA_M`; «uma figura de 1,7 m fica submersa»). A regra de boiar existia (`LagoFloresta.pe_na_agua` / `a_nadar`, com `FLUTUA_M`), mas **nenhuma arena a chamava**.
- O passo 0 do guião reproduz o defeito. Com o pé no leito, a heroína (leito a 2,44 m da tona) e o lobo (2,37 m) ficavam **todos debaixo de água**; do orc só furava o cimo.
- Havia mais três coisas a tapar a figura. O anel de identificação ficava no leito, debaixo de água. A sombra de contacto, no leito, aparecia por cima da tona como uma meia-lua escura deslocada. O nome da jogadora não tinha a prioridade de desenho do Mestre, e a superfície do lago (transparente) podia tapá-lo («Lobo 1» não se via).

## O que mudou (sem mudar valores)
- `assentamento.gd` `pegada_na_agua`, usada pelas duas arenas: onde não se faz pé a figura bóia, com a base em `pe_na_agua` e o plano horizontal. Onde se faz pé fica no leito, como antes. Também devolve `tona` (os metros de água acima da base).
- `modelo_figura.gd` `assentar(…, tona)`: o anel sobe à tona. A sombra de contacto não se desenha na água.
- `arena.gd`: o nome tem `render_priority` 10, a mesma do Mestre (FU-1 volta 3). `arena_mestre.gd`: o anel da vez também fica à tona.
- `FLUTUA_M = 1.25` **não mudou** (o guião confirma-o). O resíduo (quanto a figura afunda, o custo da água) continua **[DECISÃO DO MESTRE]**.
- O pacote do servidor (`servidor/dados/terreno-floresta.json`) foi regenerado com `exportar_terreno.gd`, porque o `peM` sai de `arena.pe_figura`. Mudam só as casas fundas (do leito para a tona − 1,25). No servidor o `peM` só aparece na depuração (`juizoTerreno`) e não entra em regra nenhuma.

## Resultados
- Com janela: 26 de 26. A prova por píxeis esconde cada figura e mede quanto a imagem muda: heroína 916, orc 3249, lobo 3425 píxeis (os do log cometido, a mesma corrida da captura; amostra 1 em 4; o limiar é 150). Nenhuma desapareceu. Sem janela: 23 de 23 (os píxeis só se medem com janela). Logs: `figuras_no_lago.*.log`.
- Limite (para o Mestre): com `FLUTUA_M = 1,25`, o lobo de 1,35 m fica só 0,10 m acima da água. Vê-se pelo cimo, pelo anel à tona e pelo nome, mas o corpo quase todo vai debaixo de água. Uma figura caída ou morta na funda deita-se na base, a 1,25 m de fundo. Fica à vista pelo anel à tona e pelo nome, não pelo corpo. Os dois casos são o resíduo «quanto afunda».
