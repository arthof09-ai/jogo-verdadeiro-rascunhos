// ORDEM-F4-PARCIAL (Plano 2, F4 ponto 3; JV1.3, M-28): os dados físicos validados por intervalo, no servidor.
// A jogadora declara as faces que lhe saíram; o servidor confere cada face contra o dado da técnica em que cai (nalguma
// leitura pela ordem do motor: os conjuntos do ataque e depois o dano; a leitura verdadeira é a do motor) ANTES de o cartão ir ao Mestre. Dentro do intervalo nalguma leitura:
// AGUARDANDO_MESTRE (o Mestre confirma com um toque). Fora em todas as leituras: RECUSADA, sem cartão, sem vez gasta, e o porquê só ao
// Mestre. O cliente Godot não confere nada: tudo isto é do servidor.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { montarMesa, recibo } from './ajudantes.mjs';
import { conferirFacesFisicas, dadosDaExpressao } from '../nucleo/dados-fisicos.js';

// A técnica da heroína fictícia (dados-exemplo/fichas-ficticias.json): ataque 1d20+4, dano 1d6+2.
const CHICOTE = { expressaoAtaque: '1d20+4', expressaoDano: '1d6+2', tipo: 'cortante' };

test('dados da expressão: a gramática do motor (NdM(+NdM)* com bónus; objecto decomposto)', () => {
  assert.deepEqual(dadosDaExpressao('1d20+4'), [20]);
  assert.deepEqual(dadosDaExpressao('2d6+1d4-1'), [6, 6, 4]);
  assert.deepEqual(dadosDaExpressao(' 1D8 + 3 '), [8]);
  assert.deepEqual(dadosDaExpressao({ qtd: 3, faces: 10, bonus: 2 }), [10, 10, 10]);
  assert.equal(dadosDaExpressao('65d6'), null, 'acima de 64 dados: fora da gramática');
  for (const fora of ['d20', '1d1', '5', '1d20+1d', 'abc', '', null, 7, ['1d20']]) {
    assert.equal(dadosDaExpressao(fora), null, 'fora da gramática: ' + JSON.stringify(fora));
  }
});

test('intervalo face a face: d20 do ataque e d6 do dano', () => {
  for (const ok of [[1], [20], [17], [17, 1], [17, 6], [3, 19], [3, 19, 6]]) {
    assert.equal(conferirFacesFisicas(ok, CHICOTE), null, 'cabe: ' + JSON.stringify(ok));
  }
  // 21 não sai num d20, em nenhuma leitura (nem com 2 a 5 conjuntos de ataque).
  assert.match(conferirFacesFisicas([21], CHICOTE), /face 21 fora do intervalo 1\.\.20 \(posição 1\)/);
  assert.match(conferirFacesFisicas([100], CHICOTE), /fora do intervalo 1\.\.20/);
  assert.match(conferirFacesFisicas([0], CHICOTE), /fora do intervalo/);
  // 1 conjunto + 1d6 de dano + mais faces do que o dano tem → não cabe em leitura nenhuma.
  assert.match(conferirFacesFisicas([17, 17, 17, 17, 17, 17, 17], CHICOTE), /fora do intervalo|a mais/);
  assert.match(conferirFacesFisicas([], CHICOTE), /sem faces/);
});

test('o d100 da desgraça e o dano derivado (falha crítica) cabem; o resto dos dados segue o dano', () => {
  // 1 conjunto (d20) + o d100 da desgraça + o d6 do dano derivado.
  assert.equal(conferirFacesFisicas([1, 64, 5], CHICOTE), null);
  assert.match(conferirFacesFisicas([1, 64, 7], CHICOTE), /fora do intervalo 1\.\.6 \(posição 3\)/);
});

test('componentes, repartição e testes.ataque da ficha', () => {
  const mordida = { expressaoAtaque: '1d20+5', componentes: [{ tipo: 'perfurante', expressao: '1d8+3' }] };
  assert.equal(conferirFacesFisicas([12, 8], mordida), null);
  // [12, 9] cabe (o 9 lê-se como o d100 da desgraça); [12, 50, 9] não: o 9 cai no d8 do dano derivado.
  assert.equal(conferirFacesFisicas([12, 9], mordida), null);
  assert.match(conferirFacesFisicas([12, 50, 9], mordida), /1\.\.8 \(posição 3\)/);
  const mista = { expressaoAtaque: '1d20', expressaoDano: '3d6', tipos: ['fogo', 'cortante'], reparticao: ['1d4', '1d10'] };
  assert.equal(conferirFacesFisicas([5, 4, 10], mista), null);
  assert.match(conferirFacesFisicas([5, 50, 30], mista), /1\.\.4 \(posição 3\)/);
  const semAtaque = { expressaoDano: '1d6' };
  assert.equal(conferirFacesFisicas([12], semAtaque, { testes: { ataque: '1d12+1' } }), null);
  assert.match(conferirFacesFisicas([13], semAtaque, { testes: { ataque: '1d12+1' } }), /1\.\.12/);
  assert.match(conferirFacesFisicas([5], semAtaque), /sem expressão de ataque|não tem expressão de ataque/);
});

function mesaEmCombate() {
  const m = montarMesa();
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
  return { m, orc: m.clientes.heroina.idPorNome('Orc') };
}

test('na sala: um valor físico DENTRO do intervalo passa — o cartão de dados vai ao Mestre', () => {
  for (const faces of [[1], [20], [17, 6]]) {
    const { m, orc } = mesaEmCombate();
    const r = m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }, { intentId: 'df-ok', dadosFisicos: { faces } });
    assert.equal(recibo(r).estado, 'AGUARDANDO_MESTRE', 'faces ' + JSON.stringify(faces));
    const cartao = m.clientes.mestre.ultimo('MASTER_CARD');
    assert.ok(cartao, 'o Mestre recebe o cartão');
    assert.deepEqual(JSON.stringify(cartao).includes(JSON.stringify(faces)), true, 'o cartão traz as faces declaradas');
  }
});

test('na sala: um valor físico FORA do intervalo é recusado — sem cartão, sem vez gasta, o porquê só ao Mestre', () => {
  for (const faces of [[21], [100], [17, 17, 17, 17, 17, 17, 17]]) {
    const { m, orc } = mesaEmCombate();
    const antesCartoes = m.clientes.mestre.msgs.filter((x) => x.type === 'MASTER_CARD').length;
    const mestreAntes = m.clientes.mestre.msgs.length;
    const heroinaAntes = m.clientes.heroina.msgs.length;
    const r = m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }, { intentId: 'df-fora', dadosFisicos: { faces } });
    const rec = recibo(r);
    assert.equal(rec.type, 'ROOM_REJECT', 'faces ' + JSON.stringify(faces));
    assert.equal(rec.motivo, 'acao_invalida');
    assert.equal(m.clientes.mestre.msgs.filter((x) => x.type === 'MASTER_CARD').length, antesCartoes, 'nenhum cartão abre');
    // O porquê vai só ao Mestre, no evento interno `recusa`.
    const recusa = m.clientes.mestre.msgs.slice(mestreAntes).find((x) => x.type === 'ROOM_EVENT' && x.tipo === 'recusa');
    assert.match(recusa?.dados?.soMestre?.detalhe ?? '', /^DADOS_FISICOS_FORA_DO_INTERVALO: /);
    const daJogadora = JSON.stringify(m.clientes.heroina.msgs.slice(heroinaAntes));
    assert.ok(!daJogadora.includes('DADOS_FISICOS'), 'a jogadora não vê o detalhe');
    // A vez continua dela e o ataque continua nas opções: a recusa não gastou nada.
    assert.ok(m.clientes.heroina.opcoes.ataques.some((o) => o.alvoId === orc), 'o ataque continua disponível');
    const r2 = m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }, { intentId: 'df-depois', dadosFisicos: { faces: [12] } });
    assert.equal(recibo(r2).estado, 'AGUARDANDO_MESTRE', 'depois da recusa, um valor dentro passa');
  }
});

test('na sala: a recusa fica gravada (o mesmo intentId devolve a mesma recusa, e a consulta dá RECUSADA)', () => {
  const { m, orc } = mesaEmCombate();
  const acao = { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' };
  const rev = m.clientes.heroina.revision;
  const r1 = recibo(m.intencao('heroina', acao, { intentId: 'df-dup', dadosFisicos: { faces: [25] }, revision: rev }));
  const r2 = recibo(m.intencao('heroina', acao, { intentId: 'df-dup', dadosFisicos: { faces: [25] }, revision: rev }));
  assert.equal(r1.type, 'ROOM_REJECT');
  assert.deepEqual(r2, r1, 'a repetição devolve a mesma recusa');
  const q = m.enviar('heroina', { type: 'RECEIPT_QUERY', intentIds: ['df-dup'] });
  assert.ok(JSON.stringify(q).includes('RECUSADA'), 'a consulta diz RECUSADA: ' + JSON.stringify(q));
});

// ============================================================================================================
// ORDEM PLANO 2 F4 §3 (dados físicos validados, JV1.3, M-28): a bateria por tipo de dado.
// Os tipos de dado usados nas fichas do repositório (todas as `expressao*`/`ataque` dos .json): d4, d6, d8, d10, d12 e
// d20; mais o d100 da desgraça (FACES_DESGRACA). Para cada um: a face 0, a face máxima+1 e faces válidas (1, o meio,
// a máxima). O dado em prova é o dado do ATAQUE (a 1.ª face), porque essa posição é a mesma em todas as leituras do
// motor — fora do intervalo ali é fora em todas, sem ambiguidade. Os fora são recusados e registados (recibo RECUSADA
// gravado + o porquê ao Mestre); os dentro passam ao cartão do Mestre. A face 0 e a face acima de 100 já NÃO
// caem no `formato` (que não grava nada): chegam bem formadas e são recusadas com registo como as outras.
// ============================================================================================================
import { listaDeFichas } from './ajudantes.mjs';
import { carregarFichas } from '../nucleo/carregar-fichas.js';

const TIPOS_DAS_FICHAS = [4, 6, 8, 10, 12, 20];

test('bateria F4 §3 (função pura): face 0, máxima+1 e válidas em cada tipo de dado das fichas', () => {
  for (const n of TIPOS_DAS_FICHAS) {
    const t = { expressaoAtaque: `1d${n}+1`, expressaoDano: '1d4', tipo: 'cortante' };
    for (const ok of [1, Math.ceil(n / 2), n]) assert.equal(conferirFacesFisicas([ok], t), null, `d${n}: ${ok} cabe`);
    assert.equal(conferirFacesFisicas([n, 4], t), null, `d${n}: ataque máximo + dano máximo cabem`);
    assert.match(conferirFacesFisicas([0], t), new RegExp(`face 0 fora do intervalo 1\\.\\.${n} \\(posição 1\\)`), `d${n}: face 0`);
    assert.match(conferirFacesFisicas([n + 1], t), new RegExp(`face ${n + 1} fora do intervalo 1\\.\\.${n} \\(posição 1\\)`), `d${n}: máxima+1`);
    assert.match(conferirFacesFisicas([-1], t), /fora do intervalo/, `d${n}: negativa`);
    // O dado em prova também no DANO: a face 0 cai fora em todas as leituras.
    const d = { expressaoAtaque: '1d20', expressaoDano: `1d${n}+2`, tipo: 'cortante' };
    assert.equal(conferirFacesFisicas([10, n], d), null, `dano d${n}: máxima cabe`);
    assert.equal(conferirFacesFisicas([10, 1], d), null, `dano d${n}: 1 cabe`);
    assert.match(conferirFacesFisicas([10, 0], d), /face 0 fora do intervalo/, `dano d${n}: face 0`);
  }
  // O d100 da desgraça (falha crítica: o 1 natural, depois o d100, depois o dano).
  const t = { expressaoAtaque: '1d20', expressaoDano: '1d6', tipo: 'cortante' };
  for (const ok of [1, 50, 100]) assert.equal(conferirFacesFisicas([1, ok, 6], t), null, `d100: ${ok} cabe`);
  assert.match(conferirFacesFisicas([1, 0], t), /face 0 fora do intervalo/, 'd100: face 0');
  assert.match(conferirFacesFisicas([1, 101], t), /face 101 fora do intervalo/, 'd100: máxima+1');
  assert.match(conferirFacesFisicas([1, 101, 3], t), /fora do intervalo/, 'd100: máxima+1 com o dano a seguir');
});

/** Mesa em combate com a técnica da heroína trocada para atacar com 1dN (o resto da ficha fictícia igual). */
function mesaComDado(n) {
  const lista = listaDeFichas();
  const h = lista.find((f) => f.id === 'heroina-teste');
  const t = h.tecnicas.find((x) => x.id === 'chicote-teste');
  t.expressaoAtaque = `1d${n}+1`;
  const r = carregarFichas(lista);
  assert.ok(r.ok, `ficha com 1d${n}: ` + JSON.stringify(r.erros));
  const m = montarMesa({ fichas: r.fichas });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
  return { m, orc: m.clientes.heroina.idPorNome('Orc') };
}

function provarRecusaRegistada(m, orc, faces, intentId, rotulo) {
  const acao = { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' };
  const cartoesAntes = m.clientes.mestre.msgs.filter((x) => x.type === 'MASTER_CARD').length;
  const mestreAntes = m.clientes.mestre.msgs.length;
  const heroinaAntes = m.clientes.heroina.msgs.length;
  const rec = recibo(m.intencao('heroina', acao, { intentId, dadosFisicos: { faces } }));
  assert.equal(rec.type, 'ROOM_REJECT', rotulo + ': recusado');
  assert.equal(rec.motivo, 'acao_invalida', rotulo + ': acao_invalida (não `formato`, que não grava)');
  assert.equal(m.clientes.mestre.msgs.filter((x) => x.type === 'MASTER_CARD').length, cartoesAntes, rotulo + ': sem cartão');
  const recusa = m.clientes.mestre.msgs.slice(mestreAntes).find((x) => x.type === 'ROOM_EVENT' && x.tipo === 'recusa');
  assert.match(recusa?.dados?.soMestre?.detalhe ?? '', /^DADOS_FISICOS_FORA_DO_INTERVALO: face -?\d+ fora do intervalo/, rotulo + ': o porquê ao Mestre');
  assert.ok(!JSON.stringify(m.clientes.heroina.msgs.slice(heroinaAntes)).includes('DADOS_FISICOS'), rotulo + ': a jogadora não vê o detalhe');
  const q = m.enviar('heroina', { type: 'RECEIPT_QUERY', intentIds: [intentId] });
  assert.ok(JSON.stringify(q).includes('RECUSADA'), rotulo + ': o registo fica gravado (RECUSADA na consulta)');
}

test('bateria F4 §3 (na sala): em cada tipo de dado das fichas, 0 e máxima+1 recusados COM registo; válidas passam', () => {
  for (const n of TIPOS_DAS_FICHAS) {
    for (const [i, face] of [0, n + 1].entries()) {
      const { m, orc } = mesaComDado(n);
      provarRecusaRegistada(m, orc, [face], `df-d${n}-fora-${i}`, `d${n} face ${face}`);
      // A recusa não gastou a vez: a seguir, uma face válida passa.
      const r = m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }, { intentId: `df-d${n}-depois-${i}`, dadosFisicos: { faces: [n] } });
      assert.equal(recibo(r).estado, 'AGUARDANDO_MESTRE', `d${n}: depois da recusa, a máxima passa`);
    }
    for (const face of [1, Math.ceil(n / 2), n]) {
      const { m, orc } = mesaComDado(n);
      const r = m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }, { intentId: `df-d${n}-ok-${face}`, dadosFisicos: { faces: [face] } });
      assert.equal(recibo(r).estado, 'AGUARDANDO_MESTRE', `d${n} face ${face}: passa ao cartão do Mestre`);
    }
  }
});

test('bateria F4 §3 (na sala): face 0, negativa e acima de 100 no d20 da heroína — recusadas com registo, não `formato`', () => {
  for (const [i, faces] of [[0], [-5], [101], [17, 0], [1, 101]].entries()) {
    const { m, orc } = mesaEmCombate();
    provarRecusaRegistada(m, orc, faces, `df-borda-${i}`, 'faces ' + JSON.stringify(faces));
  }
  // A forma continua a ser `formato`: lista vazia, mais de 10, não inteiro, absurdo (> 1 000 000).
  for (const [i, faces] of [[], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1.5], ['3'], [1e9]].entries()) {
    const { m, orc } = mesaEmCombate();
    const rec = recibo(m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }, { intentId: `df-forma-${i}`, dadosFisicos: { faces } }));
    assert.equal(rec.motivo, 'formato', 'forma má: ' + JSON.stringify(faces));
  }
});
