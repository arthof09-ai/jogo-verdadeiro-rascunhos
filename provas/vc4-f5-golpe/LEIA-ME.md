# VC4 item 3 — Plano 2 F5 §4 (V1.2): o feedback do golpe

Guião: `rascunhos/cliente/testes/feedback_golpe.gd`, que corre na arena a sério (arena.tscn com HUD, Estado e Rede), sem servidor. Módulo: `rascunhos/cliente/cenas/comum/feedback_golpe.gd`. Os números são de `hud.gd` (`tamanho_numero_dano`).

| captura | o que mostra |
|---|---|
| `golpe-0-antes.jpg` | as duas figuras (Arqueira de Bancada, Orc 1) antes de tudo |
| `golpe-1-enviado-sem-confirmacao.jpg` | a intenção de ataque **já saiu** e está em voo: nenhum indício (sem investida, flash, VFX, número nem «Acertou!») |
| `golpe-2-investida.jpg` | chegou o evento `ataque` do servidor: só agora a atacante investe para o alvo (o indício de intenção) |
| `golpe-3-flash-vfx.jpg` | evento `dano`: o alvo acende a branco (flash), o flipbook começa e aparece o número «7» |
| `golpe-4-recuo-numero.jpg` | o alvo recua para longe de quem bateu; o flipbook vai no quadro 3 (anel e raios); o número sobe |
| `golpe-5-depois.jpg` | acabado o golpe: sem flash nem VFX, figuras no sítio |

- Capturas com janela 1280×720 no GPU do PC (Godot 4.7.2), com `CAPTURAS=<pasta>`. Só nesse modo o tempo do jogo corre a 1/6, para cada fase (0,06–0,32 s) caber num quadro gravado. Logs: `feedback_golpe.janela-1280x720.log` e `feedback_golpe.headless.log` (16 de 16 nos dois), filtrados às linhas do teste.
- Números: 28 a 36 px **reais**. A 1280×720 o «7» mede 28,0 px. O teste confere 9 janelas, de 640×360 a 3840×2160 e em retrato: todas dão 28–36. Antes desta volta saíam 41 px a 1920×1080 (int(22 × 1,9)) e 82 px reais a 3840×2160.
- Antes da confirmação: durante 12 quadros depois de a intenção sair, o contador do módulo, os VFX, as camadas de flash, a posição dos modelos e os números do HUD ficam iguais a zero. A verificação estática confirma que o módulo só se liga a `Estado.evento_aplicado` e não toca na Rede, na fila, no recibo, na intenção nem no toque.
- Privacidade: só usa o que o evento público já traz (`ataque`: atacanteId, alvoId; `dano`: alvoId, autorId). Não há campo novo.
- Limite: o feedback está no ecrã da jogadora. No ecrã do Mestre não foi posto nesta volta.
