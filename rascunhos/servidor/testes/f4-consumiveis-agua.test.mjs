// F4 (Plano 2) — as duas decisões do Mestre de 2026-12-14 (guia de pendências, itens 4 e 5):
//  (4) CONSUMÍVEIS: não há lista fixa do jogo. Consumível é o item de uso único que a personagem tem na FICHA (mochila
//      ou anel de dimensão). A mesa oferece os itens da ficha DAQUELA personagem; usar consome 1 unidade. Privacidade
//      com a régua da Vida: cada jogadora vê só o dela; o Mestre vê o de todas.
//  (5) ÁGUA: andar na água custa o DOBRO do seco (substitui o provisório «o mesmo custo»).
// Cada teste aqui FALHA no código de antes (f64b1cd): lá os consumíveis eram sempre `[]` e a intenção recusada, e a
// água custava 1 casa como o seco.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, writeFileSync } from 'node:fs';
import { carregarFichas } from '../nucleo/carregar-fichas.js';
import { prepararTerreno } from '../nucleo/terreno.js';
import * as Sala from '../nucleo/sala.js'; // (namespace: contra o código antigo cada teste falha pela regra, não pelo import)
import { montarMesa, exigirAplicada, recibo, listaDeFichas, procurarCanarios, PIN } from './ajudantes.mjs';

const estado = (m) => m.sala.depuracao.estado();
const recusado = (r) => recibo(r)?.type === 'ROOM_REJECT' || recibo(r)?.estado === 'RECUSADA';

// ------------------------------------------------------------------------------------------------ consumíveis
const ITENS_HEROINA = [
  { itemId: 'pocao-teste-h', nome: 'Poção Canário-H', quantidade: 2, local: 'mochila' },
  { itemId: 'pao-teste-h', nome: 'Pão Canário-H', quantidade: 1, local: 'anel-dimensao' },
];
const ITENS_ALIADA = [{ itemId: 'erva-teste-a', nome: 'Erva Canário-A', quantidade: 3, local: 'mochila' }];

function fichasComItens({ heroina = ITENS_HEROINA, aliada = ITENS_ALIADA } = {}) {
  const lista = listaDeFichas({ comAliada: true });
  if (heroina) lista.find((f) => f.id === 'heroina-teste').consumiveis = JSON.parse(JSON.stringify(heroina));
  if (aliada) lista.find((f) => f.id === 'aliada-teste').consumiveis = JSON.parse(JSON.stringify(aliada));
  const r = carregarFichas(lista);
  if (!r.ok) throw new Error('fichas inválidas: ' + JSON.stringify(r.erros));
  return r.fichas;
}

function mesaItens(opcoes = {}) {
  const m = montarMesa({ comAliada: true, comEspectador: true, fichas: fichasComItens(opcoes) });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 12, y: 12 }]]);
  assert.equal(estado(m).vez.figuraId, m.clientes.heroina.figuraId, 'a vez é da heroína');
  return m;
}

/** Volta a entrar (snapshot novo, como quem recarrega a página). */
function reentrar(m, chave) {
  m.sair(chave);
  if (chave === 'mestre') m.entrar('mestre', { papel: 'mestre', pin: PIN });
  else m.entrar(chave, { papel: 'jogadora', nome: chave === 'heroina' ? 'Heroína Teste' : 'Aliada Teste', senha: chave === 'heroina' ? 'CANARIO-SENHA-H' : 'CANARIO-SENHA-A' });
  return m.clientes[chave].ultimo('ROOM_SNAPSHOT');
}

test('F4 consumíveis: a jogadora da vez recebe os itens DA FICHA DELA (mochila e anel), com nome e quantidade', () => {
  const m = mesaItens();
  const ops = m.clientes.heroina.opcoes;
  assert.deepEqual(ops.consumiveis, [
    { itemId: 'pocao-teste-h', nome: 'Poção Canário-H', quantidade: 2, local: 'mochila', alvos: [] },
    { itemId: 'pao-teste-h', nome: 'Pão Canário-H', quantidade: 1, local: 'anel-dimensao', alvos: [] },
  ]);
  // O snapshot dela traz o inventário dela (e só o dela).
  const snap = m.clientes.heroina.ultimo('ROOM_SNAPSHOT');
  assert.deepEqual(snap.propria.consumiveis.map((c) => [c.itemId, c.quantidade]), [['pocao-teste-h', 2], ['pao-teste-h', 1]]);
});

test('F4 consumíveis: usar consome 1 unidade no servidor, gasta a acção do turno e fica registado', () => {
  const m = mesaItens();
  const h = m.clientes.heroina;
  exigirAplicada(m.intencao('heroina', { tipo: 'consumivel', itemId: 'pocao-teste-h' }), 'usar a poção');
  const f = estado(m).figuras[h.figuraId];
  assert.deepEqual(f.consumidos, { 'pocao-teste-h': 1 }, 'a contagem baixou no estado do servidor');
  assert.equal(estado(m).vez.atacou, true, 'conta como a acção do turno');
  assert.deepEqual(h.opcoes.consumiveis, [], 'com a acção gasta, não há segundo consumível na mesma vez');
  assert.ok(recusado(m.intencao('heroina', { tipo: 'consumivel', itemId: 'pao-teste-h' })), 'o segundo uso na vez é recusado');
  // Registo: o evento (a própria vê o item, o nome e o que resta) e o journal do Mestre.
  const ev = h.eventos('consumivel').at(-1);
  assert.deepEqual(ev.dados, { figuraId: h.figuraId, itemId: 'pocao-teste-h', nome: 'Poção Canário-H', restante: 1 });
  const evM = m.clientes.mestre.eventos('consumivel').at(-1);
  assert.equal(evM.dados.restante, 1);
  assert.equal(evM.dados.soMestre.efeito, null, 'a ficha não define efeito: nada inventado');
  // A contagem baixada chega ao snapshot dela (ao recarregar) e ao do Mestre.
  assert.deepEqual(reentrar(m, 'heroina').propria.consumiveis.map((c) => [c.itemId, c.quantidade]), [['pocao-teste-h', 1], ['pao-teste-h', 1]]);
  const doMestre = reentrar(m, 'mestre').mestre.figuras.find((x) => x.id === h.figuraId);
  assert.deepEqual(doMestre.consumiveis.map((c) => [c.itemId, c.quantidade]), [['pocao-teste-h', 1], ['pao-teste-h', 1]]);
});

test('F4 consumíveis: o item acabado deixa de ser oferecido e a intenção é recusada', () => {
  const m = mesaItens({ heroina: [{ itemId: 'pao-teste-h', nome: 'Pão Canário-H', quantidade: 1 }] });
  exigirAplicada(m.intencao('heroina', { tipo: 'consumivel', itemId: 'pao-teste-h' }), 'come o pão');
  // A vez seguinte dela (a aliada encerra; o orc, em auto, joga a dele; os cartões aprovados como o Mestre faria).
  exigirAplicada(m.intencao('heroina', { tipo: 'encerrar' }), 'encerrar');
  exigirAplicada(m.intencao('aliada', { tipo: 'encerrar' }), 'aliada encerra');
  for (let i = 0; i < 8 && estado(m).vez.figuraId !== m.clientes.heroina.figuraId; i += 1) {
    const aberto = estado(m).cartoes.find((c) => c.estado === 'aberto');
    if (aberto) m.mestre('MASTER_APPROVE', { cartaoId: aberto.cartaoId, decisao: 'aprovar' });
    else break;
  }
  assert.equal(estado(m).vez.figuraId, m.clientes.heroina.figuraId, 'a vez voltou à heroína');
  assert.equal(estado(m).vez.atacou, false, 'com a acção livre');
  assert.deepEqual(m.sala.depuracao.opcoes(m.clientes.heroina.figuraId).consumiveis, [], 'o pão acabou: não é oferecido');
  assert.ok(recusado(m.intencao('heroina', { tipo: 'consumivel', itemId: 'pao-teste-h' })), 'sem unidades, recusado');
  assert.deepEqual(estado(m).figuras[m.clientes.heroina.figuraId].consumidos, { 'pao-teste-h': 1 }, 'não passa de 1');
});

test('F4 consumíveis: só na vez dela; item que não está na ficha dela é recusado', () => {
  const m = mesaItens();
  assert.ok(recusado(m.intencao('aliada', { tipo: 'consumivel', itemId: 'erva-teste-a' })), 'fora da vez: recusado');
  assert.ok(recusado(m.intencao('heroina', { tipo: 'consumivel', itemId: 'erva-teste-a' })), 'item da aliada: recusado');
  assert.ok(recusado(m.intencao('heroina', { tipo: 'consumivel', itemId: 'pocao-teste-h', alvoId: m.clientes.heroina.figuraId })), 'sem efeito definido não há alvo');
  assert.equal(estado(m).figuras[m.clientes.aliada.figuraId].consumidos, undefined);
});

test('F4 consumíveis: sem itens na ficha, a lista vem vazia (e nada se inventa)', () => {
  const m = mesaItens({ heroina: null });
  assert.deepEqual(m.clientes.heroina.opcoes.consumiveis, []);
  assert.deepEqual(m.clientes.heroina.ultimo('ROOM_SNAPSHOT').propria.consumiveis, []);
});

test('F4 consumíveis: privacidade — a aliada e o espectador nunca recebem o inventário da heroína; o Mestre vê o de todas', () => {
  const m = mesaItens();
  exigirAplicada(m.intencao('heroina', { tipo: 'consumivel', itemId: 'pocao-teste-h' }), 'usar');
  reentrar(m, 'aliada');
  const textosH = ['pocao-teste-h', 'pao-teste-h', 'Canário-H'];
  for (const chave of ['aliada', 'espectador']) {
    const achados = procurarCanarios(m.clientes[chave].msgs, { textos: textosH, chaves: ['consumidos'] });
    assert.deepEqual(achados, [], `${chave}: nada do inventário da heroína`);
    const ev = m.clientes[chave].eventos('consumivel').at(-1);
    assert.deepEqual(ev.dados, { figuraId: m.clientes.heroina.figuraId }, `${chave}: só QUEM usou`);
  }
  // A aliada vê o dela.
  assert.deepEqual(m.clientes.aliada.ultimo('ROOM_SNAPSHOT').propria.consumiveis.map((c) => c.itemId), ['erva-teste-a']);
  // A heroína nunca recebe o da aliada.
  assert.deepEqual(procurarCanarios(m.clientes.heroina.msgs, { textos: ['erva-teste-a', 'Canário-A'] }), []);
  // O Mestre vê o de todas.
  const figs = reentrar(m, 'mestre').mestre.figuras;
  assert.deepEqual(figs.find((x) => x.id === m.clientes.aliada.figuraId).consumiveis.map((c) => [c.itemId, c.quantidade]), [['erva-teste-a', 3]]);
  assert.deepEqual(figs.find((x) => x.id === m.clientes.heroina.figuraId).consumiveis.map((c) => [c.itemId, c.quantidade]), [['pocao-teste-h', 1], ['pao-teste-h', 1]]);
});

test('F4 consumíveis: o «Recomeçar» repõe o inventário da ficha', () => {
  const m = mesaItens();
  exigirAplicada(m.intencao('heroina', { tipo: 'consumivel', itemId: 'pocao-teste-h' }), 'usar');
  exigirAplicada(m.mestre('MASTER_SUPERVISOR', { op: 'recomecar' }), 'recomeçar');
  assert.equal(estado(m).figuras[m.clientes.heroina.figuraId].consumidos, undefined);
});

test('F4 consumíveis: a ficha recusa itemId repetido e campos inventados (efeito) no item', () => {
  const rep = listaDeFichas();
  rep.find((f) => f.id === 'heroina-teste').consumiveis = [{ itemId: 'x', quantidade: 1 }, { itemId: 'x', quantidade: 2 }];
  const r1 = carregarFichas(rep);
  assert.equal(r1.ok, false);
  assert.ok(r1.erros.some((e) => /itemId repetido/.test(e.motivo)), JSON.stringify(r1.erros));
  const ef = listaDeFichas();
  ef.find((f) => f.id === 'heroina-teste').consumiveis = [{ itemId: 'x', quantidade: 1, efeito: 'cura 2d4' }];
  const r2 = carregarFichas(ef);
  assert.equal(r2.ok, false, 'efeito não é campo da ficha: recusado, não inventado');
  const lc = listaDeFichas();
  lc.find((f) => f.id === 'heroina-teste').consumiveis = [{ itemId: 'x', quantidade: 1, local: 'bolso' }];
  assert.equal(carregarFichas(lc).ok, false, 'local só mochila ou anel-dimensao');
});

// ------------------------------------------------------------------------------------------------ água ao dobro
const PACOTE = JSON.parse(readFileSync(new URL('../dados/terreno-floresta.json', import.meta.url), 'utf8'));
const LADO = 50; // a grelha-mapa a 1,5 m (a escala com que a sala nasce)
const G = prepararTerreno(PACOTE).para(LADO, LADO, 1.5);
const seco = (x, y) => x >= 0 && y >= 0 && x < LADO && y < LADO && !G.bloqueada(x, y) && !G.agua(x, y);
const agua = (x, y) => x >= 0 && y >= 0 && x < LADO && y < LADO && G.agua(x, y);

/** N1 (seco) · D (seco) · W (água) · W2 (água), de norte para sul: a margem norte do lago. */
function margem() {
  for (let y = 1; y < LADO - 2; y++) {
    for (let x = 0; x < LADO; x++) {
      if (seco(x, y - 1) && seco(x, y) && agua(x, y + 1) && agua(x, y + 2)) return { x, y };
    }
  }
  throw new Error('sem margem norte no lago');
}
/** Três casas secas seguidas para sul (o mesmo caminho, em seco). */
function trechoSeco() {
  for (let y = 0; y < LADO - 2; y++) {
    for (let x = 0; x < LADO; x++) {
      if (seco(x, y) && seco(x, y + 1) && seco(x, y + 2) && seco(x - 1, y) && seco(x + 1, y)) return { x, y };
    }
  }
  throw new Error('sem trecho seco');
}

function mesaTerreno(casaHeroina, deslocamentoM) {
  const lista = listaDeFichas();
  lista.find((f) => f.id === 'heroina-teste').deslocamentoBase = deslocamentoM;
  const r = carregarFichas(lista);
  const m = montarMesa({ terreno: PACOTE, mapa: null, casas: { heroina: casaHeroina }, fichas: r.fichas });
  m.entrarTodos();
  exigirAplicada(m.mestre('MASTER_LOBBY_SET', { mapaId: 'arena-teste', criaturasDisponiveis: ['orc-teste'], npcsDisponiveis: [] }), 'LOBBY');
  exigirAplicada(m.mestre('MASTER_START'), 'START');
  // o orc longe (não se mete no caminho)
  let orc = null;
  for (let d = LADO - 1; d >= 0 && !orc; d--) for (let x = 0; x < LADO && !orc; x++) if (seco(x, d) && Math.abs(x - casaHeroina.x) + Math.abs(d - casaHeroina.y) > 12) orc = { x, y: d };
  exigirAplicada(m.mestre('MASTER_PLACE', { fichaId: 'orc-teste', casa: orc }), 'PLACE orc');
  assert.equal(estado(m).vez.figuraId, m.clientes.heroina.figuraId);
  return m;
}
const custoDe = (m, x, y) => m.clientes.heroina.opcoes.mover.find((o) => o.x === x && o.y === y)?.custoM;

test('F4 água: entrar numa casa de água custa o DOBRO do seco (opções = débito)', () => {
  assert.equal(Sala.CUSTO_AGUA_CASAS, 2);
  const d = margem();
  const m = mesaTerreno(d, 30);
  assert.equal(custoDe(m, d.x, d.y + 1), 2 * 1.5, '1 casa de água = 2 × 1,5 m');
  assert.equal(custoDe(m, d.x, d.y + 2), 4 * 1.5, '2 casas de água = 4 × 1,5 m');
  // o mesmo caminho em seco
  const s = trechoSeco();
  const ms = mesaTerreno(s, 30);
  assert.equal(custoDe(ms, s.x, s.y + 1), 1.5);
  assert.equal(custoDe(ms, s.x, s.y + 2), 3);
  // o débito do servidor é o mesmo número que a opção mostrou
  exigirAplicada(m.intencao('heroina', { tipo: 'mover', destino: { x: d.x, y: d.y + 2 } }), 'duas casas de água');
  assert.equal(estado(m).vez.andouM, 6, 'andou 6 m de custo (2 casas de água)');
  assert.equal(estado(m).vez.reservaM, 24);
});

test('F4 água: casas mistas somam cada uma o seu custo; passo a passo dá o mesmo total', () => {
  const d = margem();
  const n1 = { x: d.x, y: d.y - 1 };
  const m = mesaTerreno(n1, 30);
  assert.equal(custoDe(m, d.x, d.y), 1.5, 'seco: 1 casa');
  assert.equal(custoDe(m, d.x, d.y + 1), 4.5, 'seco + água = 1 + 2 casas');
  // casa a casa (como o cliente anda): seco e depois água
  exigirAplicada(m.intencao('heroina', { tipo: 'mover', destino: { x: d.x, y: d.y } }), 'passo seco');
  assert.equal(custoDe(m, d.x, d.y + 1), 3, 'da margem, a casa de água custa 2 casas');
  exigirAplicada(m.intencao('heroina', { tipo: 'mover', destino: { x: d.x, y: d.y + 1 } }), 'passo na água');
  assert.equal(estado(m).vez.andouM, 4.5, 'o total casa a casa = o custo da opção inteira');
});

test('F4 água: a reserva corta a água no dobro — 3 m pagam 2 casas secas mas só 1 de água', () => {
  const d = margem();
  const m = mesaTerreno(d, 3);
  assert.equal(custoDe(m, d.x, d.y + 1), 3, '1 casa de água cabe (3 m)');
  assert.equal(custoDe(m, d.x, d.y + 2), undefined, '2 casas de água (6 m) não cabem');
  assert.ok(recusado(m.intencao('heroina', { tipo: 'mover', destino: { x: d.x, y: d.y + 2 } })), 'o servidor recusa');
  const s = trechoSeco();
  const ms = mesaTerreno(s, 3);
  assert.equal(custoDe(ms, s.x, s.y + 2), 3, 'em seco, 3 m pagam 2 casas');
});

// ------------------------------------------------------------------------------------------------ prévia = servidor
// A fixture do cliente (testes/hud_prototipo.gd, secção F4): as opções de mover que o servidor de verdade manda à
// heroína na margem do lago (12 m), e quais dessas casas são de água. O cliente prova com elas que o caminho que anda
// casa a casa paga, passo a passo, exactamente o custoM que o rótulo mostrou. Gerar: ESCREVER_FIXTURE=1.
const CAMINHO_FIXTURE_AGUA = new URL('../dados-exemplo/f4-agua-opcoes.json', import.meta.url);

/**
 * O caminho que o cliente ANTIGO andava (arena.gd até f64b1cd): o de menos passos pelas casas acesas (BFS, 4 vizinhos
 * por esta ordem), e o que ele pagaria passo a passo com a água ao dobro. Só para escolher uma fixture que morde.
 */
function custoDoCaminhoAntigo(ops, ini) {
  const lit = new Map(ops.mover.map((o) => [`${o.x},${o.y}`, o]));
  const k0 = `${ini.x},${ini.y}`;
  const pai = new Map([[k0, null]]);
  const fila = [ini];
  for (let i = 0; i < fila.length; i++) {
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const n = { x: fila[i].x + dx, y: fila[i].y + dy };
      const k = `${n.x},${n.y}`;
      if (pai.has(k) || !lit.has(k)) continue;
      pai.set(k, `${fila[i].x},${fila[i].y}`);
      fila.push(n);
    }
  }
  const pago = new Map();
  for (const o of ops.mover) {
    let k = `${o.x},${o.y}`;
    let soma = 0;
    while (k !== k0) {
      const [x, y] = k.split(',').map(Number);
      soma += (G.agua(x, y) ? Sala.CUSTO_AGUA_CASAS : 1) * 1.5;
      k = pai.get(k);
    }
    pago.set(`${o.x},${o.y}`, soma);
  }
  return pago;
}

/** A primeira casa seca à beira de água (por ordem de leitura) onde o caminho antigo paga mais do que o custoM. */
function margemQueMorde() {
  for (let y = 0; y < LADO; y++) {
    for (let x = 0; x < LADO; x++) {
      if (!seco(x, y) || ![[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => agua(x + dx, y + dy))) continue;
      const m = mesaTerreno({ x, y }, 12);
      const ops = m.clientes.heroina.opcoes;
      const pago = custoDoCaminhoAntigo(ops, { x, y });
      if (ops.mover.some((o) => pago.get(`${o.x},${o.y}`) > o.custoM + 1e-9)) return { d: { x, y }, ops };
    }
  }
  throw new Error('nenhuma margem onde o caminho de menos passos saia mais caro');
}

function fixtureAgua() {
  const { d, ops } = margemQueMorde();
  return {
    nota: 'F4: gerado por servidor/testes/f4-consumiveis-agua.test.mjs (ESCREVER_FIXTURE=1); não editar à mão.',
    casaM: 1.5,
    custoAguaCasas: Sala.CUSTO_AGUA_CASAS,
    heroina: d,
    orcamentoM: ops.orcamentoM,
    mover: ops.mover,
    agua: ops.mover.filter((o) => G.agua(o.x, o.y)).map((o) => [o.x, o.y]),
  };
}

test('F4 água: a fixture do cliente (opções reais na margem do lago) é a que o servidor gera hoje', () => {
  const atual = JSON.stringify(fixtureAgua(), null, 1) + '\n';
  if (process.env.ESCREVER_FIXTURE) writeFileSync(CAMINHO_FIXTURE_AGUA, atual);
  assert.equal(readFileSync(CAMINHO_FIXTURE_AGUA, 'utf8'), atual, 'f4-agua-opcoes.json desactualizado: ESCREVER_FIXTURE=1 node --test testes/f4-consumiveis-agua.test.mjs');
  const f = JSON.parse(atual);
  assert.ok(f.agua.length >= 4, 'há casas de água nas opções');
  // A fixture tem destinos em que o caminho de MENOS PASSOS (o do cliente antigo) passa pela água e paga mais do que o
  // custoM do servidor — senão não provava nada.
  const pago = custoDoCaminhoAntigo(f, f.heroina);
  const mordem = f.mover.filter((o) => pago.get(`${o.x},${o.y}`) > o.custoM + 1e-9);
  assert.ok(mordem.length >= 1, 'há destinos onde o caminho antigo diverge do servidor');
});
