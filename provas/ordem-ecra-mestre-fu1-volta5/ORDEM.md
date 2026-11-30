# ORDEM — CORRECÇÃO ECRA-MESTRE FU-1 VOLTA 5
Data: 2026-11-30 · Coordenador: Muse (CM-000009)

## Origem — sentença da volta 4 (PASSA 973/1000, APROVADO COM RESSALVAS)
A volta 4 fechou os follow-ups 1–5 da sentença da volta 3 (939): a cedência
está declarada e medida (825/825, 21/30 estados, 43 nomes, máx. 179,71 px);
a pinça existe e o 6,11 não se reproduz; o `assente=sim` mordeu no CI;
as mutações mordem nas três guardas; o CI está verde no código final
(`bf25e57` + `a0741af`, 17/17 check-runs). Esta volta faz os follow-ups
1–3 da sentença da volta 4. O FU6 NÃO é desta volta (é da PAISAGEM-VOLTA2).

## Base
Ramo `fable/integracao-50`, sede `<casa>\fable-mapa\repo` (caminho do PC redigido na cópia, pela Sonda de privacidade).
Base = a ponta do ramo no arranque (confirmar com `git rev-parse HEAD` e
registar no ESTADO.md da volta). **Cadeira: CONTA 2** (decisão do
coordenador, 30/11 13:35, à pergunta do Mestre «por que só na quinta se a
gente tem a conta 2») — corre **logo a seguir à entrega do
MORTE-MOVIMENTO** (retoma às 15:00 de 30/11), na mesma sede do repo.
A conta 1 está no limite semanal até 03/12 às 14:00 e fica com a
PAISAGEM-VOLTA3 (papel) nessa hora.

## O que fazer
1. **Nomes à vista na câmara livre da guarda web (FU-1 da sentença).**
   Hoje os dois estados de câmara livre medem 0/3 nomes à vista — o
   «colados==total» aí é 0==0 e uma regressão no arranjo em câmara livre
   passaria na guarda. Rodar a câmara livre para um enquadramento com
   figuras à vista (ou medir dentro da guarda o estado da foto 08d),
   para a guarda apanhar uma regressão no arranjo em câmara livre.
   Enquanto isso não existir, a frase «cada nome à vista colado em todos
   os 29 estados» deve dizer quantos nomes à vista houve em cada estado.
2. **Identificar cada descolado pela figura, não só pelo texto (FU-2).**
   O `medir_ecra` (`_desvio_css`, `mestre.gd` l.2194) regista só `l.text`;
   com duas figuras «Arqueira de Bancada» na mesa, o relatório não
   distingue qual descolou. Juntar o id da figura ao `descolados` (e à
   lista dos escondidos). Se o Mestre quiser, dar nomes de bancada
   distintos às figuras de teste — num jogo a sério dois jogadores não
   se chamam igual (isso é decisão dele, não desta ordem: não mudar os
   nomes sem a palavra dele).
3. **Arrumação de registo (FU-3, menor).**
   (a) Completar a frase da cedência com a subida (passo 3 `_subir`:
   o nome pode subir por cima das caixas; `dy` até −32,77 medido).
   (b) **Guardar os JSONs/logs intermédios** quando um número deles entra
   no ESTADO-FINAL (o «35,55» e o «18 e 8 medidas» desta volta não têm
   ficheiro sobrevivente — as corridas intermédias foram escritas por
   cima com os mesmos nomes).
   (c) Na pinça do 6,11 dizer «4 janelas com medidas + 1 sem medidas»
   (a janela 45,1–48,7 s tem 0 medidas; a foto 04d a seguir dá fora 0,0).
   (d) Corrigir no ESTADO.md a frase do 989436e (a mensagem do `e6b8079`
   nunca cita o run `46365980101` nem o commit `989436e`).

## NÃO mexer nesta ordem
- As abas em paisagem (FU-7 da paisagem — é do Mestre, por responder).
- A decisão de desenho sobre a cedência (FU-4 da sentença — do Mestre,
  NÃO BLOQUEANTE: nome escondido com o indicador vs. nome deslocado).
- O ensaio no celular real (FU-5 — por fazer, fora desta ordem).

## Prova
Suítes + guarda web (SwiftShader, `--gpu`, CI) + CI verde no código final;
`ESTADO-FINAL-FU1-VOLTA5.md` com números medidos apenas, commit+push por
passo; o ficheiro só se intitula «FEITA» depois da prova existir e ser
conferida. Regra da casa: nenhum número no ESTADO-FINAL sem o ficheiro
que o prova guardado nas provas da volta.
