# ORDEM — CORRECÇÃO ECRA DO MESTRE FU-1, VOLTA 6

**Cadeira:** conta 2 (PC do cunhado, PCDANASA).
**Missão:** fechar os follow-ups 1–4 e 7 da sentença da volta 5 (PASSA 976/1000, APROVADO COM RESSALVAS, 0 FALHAs duras), mais o averbamento pendente da volta 4 (FU-8 da sentença da volta 5).
**Sede no PC:** `<casa>\fable-mapa\repo` (repo `arthof09-ai/jogo-verdadeiro-rascunhos`, ramo `fable/integracao-50`). Provas em `provas/ordem-ecra-mestre-fu1-volta6/`. Casa (pasta partilhada): `<Drive>\13 — Trabalho das cadeiras\correccao-entrada\` — copia o ESTADO-FINAL e cada prova fechada para a casa a cada passo fechado; o pacote final nasce na casa.
**Base:** código final da volta 5 `a5da338`, listas em `e69df86`, base `145ed9b`, tip dos papéis `96fd1d6`. CI verde 17/17 no `e69df86`. Antes de mexer em nada, confirma o ramo e o tip por `git` e lê a sentença da volta 5 (`~/workspace/conferencias/correccao-ecra-mestre-fu1-volta5/SENTENCA.md` — está na sede? não; lê-a a partir do ficheiro que acompanha esta ordem no Drive, ou pede-a ao coordenador por `_muse_rc\ajuda` se não a tiveres) e o ESTADO-FINAL da volta 5. NÃO refaças o que a volta 5 já provou (33 estados, 855/855, mutação l1 a morder, CI 17/17).

## O que NÃO entra nesta volta
- FU-4 da sentença (cedência em retrato, Espadachim 51,10 px) — decisão de desenho do Mestre, NÃO BLOQUEANTE, por decidir por ele.
- FU-5 (ensaio no celular real) — não é desta volta.
- FU-7 das abas em paisagem — decisão do Mestre, por perguntar a ele.
- Nada do ecrã da jogadora, nada de outras frentes.

## 1. Fechar o vácuo que resta (FU-1 da volta 5)
A câmara livre com as abas visíveis continua 0/3 nas duas geometrias, nas 3 corridas — uma regressão no arranjo aí continua a passar na guarda (0==0). Ou se lhe põem nomes à vista (como se fez com as abas escondidas — 2/3 à vista nas duas geometrias), ou se declara por escrito que fica assim e porquê. Critério de aceitação: depois desta volta, a guarda da câmara livre com abas visíveis tem de MORDER (uma mutação no arranjo aí chumba a guarda) OU o ESTADO-FINAL declara, com a razão, que o estado fica sem nomes e a guarda não o exercita. Nada de 0==0 sem declaração.

## 2. Id também ao nome colado + resumos completos (FU-2 da volta 5)
- `_desvio_css` (e a consola) passam a devolver o id também do nome COLADO, no mesmo formato `«nome»[id](dx,dy)` dos descolados/escondidos. A afirmação «a Arqueira à vista é a Batedora» tem de sair por MEDIDA DIRECTA (o colado com o seu id), não por eliminação.
- As linhas dos `*-resumo.txt` das experiências passam a fechar com o descolado completo (nome + id + dx/dy) ou apontam para o `*-passos.json` correspondente. Um resumo tem de se ler sozinho.
- Critério: teste 855/855 com o colado com id; recontagem por programa de que nenhuma linha de resumo com descolado termina a meio.

## 3. Uma cadeia por falha no passo do CI + uma prova por corrida (FU-3 da volta 5)
- A linha `FALHA:` do passo do CI passa a listar EXACTAMENTE as falhas do `prova-mut.json` — uma cadeia por falha, sem reformular (eram 8 cadeias por 5 falhas: 4 do Mestre + porta).
- Cada corrida citada no ESTADO-FINAL tem de ter o seu `prova-web.json` guardado em `f2-guarda/` (a i1 da volta 5 não tinha — só o txt). A mensagem do commit conta-se com a MESMA lista de corridas do ESTADO-FINAL.
- Critério: o passo mutado-l1 lista 5 cadeias e exit=1; o `prova-web.json` existe para cada uma das 6 corridas citadas; a mensagem do commit final cita as mesmas 6.

## 4. Alargar a grelha antes de afirmar «nenhuma» (FU-4 da volta 5)
A grelha de enquadramento ganha: variação de zoom na câmara livre, diagonal fina, e arrasto+subida combinados (a volta 5 tinha arrastos de 10–60 px nos 4 sentidos, grelha fixa em exp2, subidas por tempo). Ou a frase do ESTADO-FINAL passa a dizer «nas N tentadas» com o N novo e fica por aí, sem afirmar «nenhuma» para todos os enquadramentos possíveis. Critério: a grelha nova corre nas 3 corridas (SwiftShader, `--gpu`, CI) e o ESTADO-FINAL cita o N e o máximo de nomes à vista com colados.

## 5. A porta da jogadora — 6 de 6 (FU-7 da volta 5)
A porta falhou em 3 de 6 corridas no PC e passou no CI: é uma espera fixa de 4 s depois do `ROOM_SNAPSHOT` que às vezes não chega. Troca a espera fixa por uma espera pela porta ASSENTE (ou alarga o tecto com a razão escrita). Re-corre a guarda até a porta passar em 6 de 6. NÃO TOCA no ecrã do Mestre: nas 3 corridas que falharam, «falhas do Mestre: []» — prova isso de novo nesta volta (o Mestre não pode ganhar uma falha por causa da porta). Critério: 6/6 corridas com a porta assente; «falhas do Mestre: []» em todas.

## 6. Averbamento pendente (FU-8 da volta 5)
O follow-up 6 da sentença da volta 4 continua pendente: averbar à sentença da paisagem-volta2 que o CI do `d456bec` passou 1 medida por assentar. Faz o averbamento (errata formal, sem reescrever a sentença) e cita-o no ESTADO-FINAL desta volta. É papel, não código.

## Entrega (o que declara o ESTADO-FINAL)
- `ESTADO-FINAL-FU1-VOLTA6.md` em `provas/ordem-ecra-mestre-fu1-volta6/` com, por item: o que mudou (ficheiro + linhas + commit), os números medidos (recontados por programa, não copiados), e os critérios de aceitação acima, um a um, com PASSA/NÃO PASSA.
- Provas guardadas: `f2-guarda/` completa (6 `prova-web.json` + txts), `nomes-por-estado.txt`, `*-resumo.txt` e `*-passos.json` novos, logs das 3 corridas, fotos 08b/12b novas se o arranjo mudar, diff da mutação l1 a morder na guarda nova e a passar na velha.
- CI verde no código final (17/17, verificado por API) e export web novo com o pck medido por SHA-256. O commit final só mexe no código + `MANIFESTO-SHA256.txt`; papéis e provas vão em commits separados sob `provas/`.
- Copia o pacote final para a casa (área 13) antes de declarar a entrega.

## Convivência
Trabalho pesado (Blender/Godot headless, renders) SÓ com o PC LIVRE; leitura, planeamento e código cabem no orçamento LEVE medido na hora (regra dos 90%: o lançamento não espera pelo LIVRE, mas os passos pesados dentro da corrida esperam). Sem janelas, sem rato/teclado, sem atrapalhar o dono do PC. Se o PC cair a meio, nada se perde: checkpoints em disco, retoma pela leitura do ESTADO.md.

## Aceitação
Vídeo + números, conferência do coordenador (2 críticos + juiz). Abaixo de 700 = refazer. A sentença da volta 5 é a régua: os descontos D1–D8 não se repetem — cada um deles tem de estar fechado ou declarado nesta volta.
