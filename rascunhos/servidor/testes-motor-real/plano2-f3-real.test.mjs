// Plano 2, F3 (núcleo decidido) com o MOTOR REAL (VLAB, job motor-real): o dano partido por tipo de uma técnica de dois
// tipos, a fórmula tal como o VLAB a devolve e a caixa V/D igual ao recibo do motor (desenho §10, EM-VD-02, ramo
// «usa todas»: igualdade plena). Corre só com MOTOR_MJS.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import path from 'node:path';
import { carregarFichas } from '../nucleo/carregar-fichas.js';
import { montarMesa, listaDeFichas, exigirAplicada, varrer } from '../testes/ajudantes.mjs';

const MOTOR_MJS = process.env.MOTOR_MJS;
const SALTAR = { skip: !MOTOR_MJS && 'MOTOR_MJS não definido (só corre no job motor-real)' };
const PACOTE = JSON.parse(readFileSync(new URL('../dados/terreno-floresta.json', import.meta.url), 'utf8'));

async function motorReal() {
  const mod = await import(pathToFileURL(path.resolve(MOTOR_MJS)).href);
  return { Dmg: mod.Dmg, Vlab: mod.Vlab, MOTOR_SHA256: mod.MOTOR_SHA256, DMG_VERSAO: 'real', LEVELUP_SHA: null };
}

/** A heroína com uma técnica de DOIS tipos (cortante + fogo); o orc acertável e sem RD (o VLAB só aceita RD com 1 tipo). */
function fichas() {
  const lista = listaDeFichas();
  const h = lista.find((f) => f.id === 'heroina-teste');
  const t = h.tecnicas.find((x) => x.id === 'chicote-teste');
  delete t.expressaoDano;
  delete t.tipo;
  t.componentes = [{ tipo: 'cortante', expressao: '1d6+2' }, { tipo: 'fogo', expressao: '1d4+1' }];
  t.tipos = ['cortante', 'fogo'];
  const orc = lista.find((f) => f.id === 'orc-teste');
  orc.ca = 8;
  orc.rd = { geral: 0, porTipo: {} };
  orc.vidaTotal = 3000;
  const r = carregarFichas(lista);
  if (!r.ok) throw new Error('fichas inválidas: ' + JSON.stringify(r.erros));
  return r.fichas;
}

/** O degrau de uma casa do mapa da floresta (como em testes/plano2-f3-nucleo.test.mjs). */
function parElevado(m) {
  const j = m.sala.depuracao.juizoTerreno();
  const k = (x, y) => (x < 0 || y < 0 || x >= j.largura || y >= j.altura ? null : j.casas[y * j.largura + x]);
  for (const c of j.casas) {
    if (!c.passavel || c.agua) continue;
    for (const [dx, dy] of [[1, 0], [0, 1], [-1, 0], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]]) {
      const o = k(c.x + dx, c.y + dy);
      if (o && o.passavel && !o.agua && c.peM - o.peM >= j.casaM + 0.05) return { cima: { x: c.x, y: c.y }, baixo: { x: o.x, y: o.y } };
    }
  }
  return null;
}

/** O Mestre aprova os cartões abertos (desgraças propostas pelo motor), como na mesa. */
function aprovarCartoes(m) {
  for (let i = 0; i < 10; i++) {
    const aberto = m.sala.depuracao.estado().cartoes.find((c) => c.estado === 'aberto');
    if (!aberto) return;
    exigirAplicada(m.mestre('MASTER_APPROVE', { cartaoId: aberto.cartaoId, decisao: 'aprovar' }), 'aprovar');
  }
}

async function bateria({ terreno }) {
  const motor = await motorReal();
  const base = { motor, fichas: fichas(), ...(terreno ? { terreno: PACOTE, mapa: { largura: 50, altura: 50 } } : {}) };
  let casas = {};
  let orcEm = { x: 2, y: 3 };
  if (terreno) {
    const sonda = montarMesa(base);
    sonda.entrarTodos();
    const par = parElevado(sonda);
    casas = { heroina: par.cima };
    orcEm = par.baixo;
  }
  const m = montarMesa({ ...base, casas, comAliada: false, comEspectador: true });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', orcEm]]);
  const h = m.clientes.heroina;
  const conferidos = [];
  for (let volta = 0; volta < 20; volta++) {
    aprovarCartoes(m);
    if (h.ultimo('ROOM_OPTIONS')?.acoes?.includes('apanhar_arma')) exigirAplicada(m.intencao('heroina', { tipo: 'apanhar_arma' }), 'apanhar');
    const op = h.ultimo('ROOM_OPTIONS');
    const atq = op?.ataques?.find((x) => x.arma === 'chicote-teste');
    if (atq) {
      m.intencao('heroina', { tipo: 'atacar', alvoId: atq.alvoId, arma: atq.arma });
      aprovarCartoes(m);
      const ev = h.eventos('ataque').at(-1);
      if (ev?.dados?.atacanteId === h.figuraId && ev.dados.formula) {
        conferidos.push({ caixa: atq.vd.liquido, recibo: ev.dados.formula.niveisVD, conjuntos: ev.dados.formula.conjuntos.length, resultado: ev.dados.resultado });
      }
    }
    if (m.sala.depuracao.estado().vez?.figuraId === h.figuraId) exigirAplicada(m.intencao('heroina', { tipo: 'encerrar' }), 'encerrar');
    aprovarCartoes(m);
    if (m.sala.depuracao.estado().fase !== 'combate') break;
  }
  return { m, h, conferidos };
}

test('motor real, F3: dano de dois tipos partido por tipo (soma = valor), fórmula do VLAB, caixa = recibo', SALTAR, async () => {
  const { m, h, conferidos } = await bateria({ terreno: false });
  assert.ok(conferidos.length >= 10, `${conferidos.length} ataques com fórmula`);
  for (const c of conferidos) {
    assert.equal(c.caixa, c.recibo, 'a caixa em declaração = os níveis líquidos do recibo do motor');
    assert.equal(c.conjuntos, 1 + Math.abs(c.recibo), '1 + |níveis| conjuntos de faces (vlab D3)');
  }
  const danos = h.eventos('dano').filter((e) => e.dados.autorId === h.figuraId && e.dados.valor > 0);
  assert.ok(danos.length >= 3, `${danos.length} golpes com dano`);
  for (const d of danos) {
    assert.deepEqual(d.dados.partes.map((p) => p.tipo), ['cortante', 'fogo']);
    assert.equal(d.dados.partes.reduce((s, p) => s + p.valor, 0), d.dados.valor);
  }
  // A fórmula traz o bónus e o ajuste do motor; nunca a CA do orc (8) nem chaves de defesa/RD.
  const f = h.eventos('ataque').find((e) => e.dados.formula)?.dados.formula;
  assert.equal(f.expressao, '1d20+4');
  assert.equal(f.bonus, 4);
  for (const e of h.eventos('ataque')) {
    varrer(e.dados.formula ?? {}, ({ valor, ehChave }) => {
      if (ehChave) assert.equal(/ca|rd|defesa/i.test(valor), false, valor);
    });
  }
  for (const c of [m.clientes.espectador]) {
    const txt = JSON.stringify(c.msgs);
    assert.equal(txt.includes('"partes"') || txt.includes('"formula"') || txt.includes('"vd"'), false, 'o espectador não vê nada disto');
  }
  console.log('F3-REAL ' + JSON.stringify({ conferidos: conferidos.length, danos: danos.length, exemploPartes: danos[0].dados.partes }));
});

test('motor real, F3 (P-VD-2/3/4): ela uma casa acima do orc — a caixa diz Vantagem 1 e o recibo do VLAB também', SALTAR, async () => {
  const { conferidos } = await bateria({ terreno: true });
  assert.ok(conferidos.length >= 5, `${conferidos.length} ataques com fórmula`);
  for (const c of conferidos) assert.equal(c.caixa, c.recibo, 'caixa = recibo');
  assert.ok(conferidos.some((c) => c.recibo === 1), 'o VLAB rolou com Vantagem 1 (2 conjuntos, fica o maior)');
  console.log('F3-REAL-ELEVADO ' + JSON.stringify({ conferidos: conferidos.length, niveis: [...new Set(conferidos.map((c) => c.recibo))] }));
});
