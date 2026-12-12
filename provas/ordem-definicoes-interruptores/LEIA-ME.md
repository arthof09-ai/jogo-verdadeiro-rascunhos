# Ordem DEFINIÇÕES-INTERRUPTORES — fotos dos dois interruptores novos da ⚙

Auditoria mesa × protótipo (12/12): faltavam na ⚙ os interruptores «Números de dano» e «Ajuda do grid».
Os dois nascem Ligados e guardam-se com os outros (`user://preferencias.cfg`, secção `[pref]`, chaves
`numeros_dano` e `ajuda_grid`). São preferência de ecrã deste aparelho: nada vai ao servidor.

- **Números de dano** Desligado: `hud.gd` `_ao_dano` não cria nenhum número flutuante (e desligar limpa os que ainda
  sobem). O aviso «Acertou!…» e o resto do feedback do golpe ficam.
- **Ajuda do grid** Desligada: `arena.gd` não desenha as casas iluminadas do Mover, nem o cursor/custo, nem os
  marcadores de alvo ao mirar. As linhas da grelha e as casas a arder ficam (são o mapa, não ajuda). O modo aberto
  continua aberto e o clique continua a valer.
- Os cinco interruptores de apresentação passam a estar em duas colunas: numa coluna só, o «Fechar» saía do ecrã a
  780×360 (`testes/medir_painel_config.gd`, REF_20). Medido depois: 877 / 920 / 672 de 1080, igual a antes.

## Fotos (1920×1080, Godot 4.7.2, gl_compatibility, RTX 4060), em `fotos/`

| Foto | O que mostra |
|---|---|
| `00-definicoes-painel-ligados.png` | o painel ⚙ aberto, com «Ajuda do grid» e «Números de dano» Ligados (padrão) |
| `01-numeros-dano-ligado.png` | Números de dano **Ligado**: o golpe que acerta mostra 6 (cortante) e 3 (fogo) |
| `02-numeros-dano-desligado.png` | Números de dano **Desligado**: o mesmo golpe, nenhum número |
| `03-definicoes-painel-ajuda-desligada.png` | o painel com «Ajuda do grid» Desligada |
| `04-ajuda-grid-ligada-mover.png` | Ajuda do grid **Ligada**, a mover: casas iluminadas, cursor e custo «4,5 m» |
| `05-ajuda-grid-desligada-mover.png` | Ajuda do grid **Desligada**, a mover (Mover aberto): nada iluminado |
| `06-ajuda-grid-ligada-mirar.png` | Ajuda do grid **Ligada**, a mirar: o marcador de alvo no Orc |
| `07-ajuda-grid-desligada-mirar.png` | Ajuda do grid **Desligada**, a mirar (Ataque aberto): sem marcador |

Refazer (com janela; guarda e repõe as preferências deste aparelho):

    cd rascunhos/cliente
    CAPTURAS=<pasta> godot --path . --rendering-driver opengl3 -s res://testes/fotos_definicoes.gd

A ferramenta confere o que fotografa: 7 de 7 verificações passaram.
