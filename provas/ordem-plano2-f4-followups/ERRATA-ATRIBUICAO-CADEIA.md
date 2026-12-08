# ERRATA — atribuição da cadeia (conferência do papel final da F4, 930)

Coordenador, 2026-12-08. O ESTADO-FINAL do papel final anuncia «12/12 jobs» na ponta 229b960 sem nomear dois commits da cadeia que não são do executor:

- `97d344e` — commit do coordenador-mor: aplica os remendos de CI da Volta de Código 9 a `.github/workflows/testes.yml` (+76/−0) e CRIA o job `canario-mutacao`, um dos 12 jobs da manchete.
- `3323a4c` — commit do coordenador-mor: expurga o nome da máquina e o caminho real da linha 3 do `ESTADO-FINAL-VOLTA-CODIGO-9.md` cometido; é a correcção que devolveu a Sonda de privacidade a success (follow-up 1 da conferência da Volta 9, 765).

Sem estes dois commits, a cadeia entre 3cc135e (VC9) e 229b960 (papel) fica incompleta na atribuição. Nenhuma afirmação da entrega é falsa; esta errata só completa o mapa.
