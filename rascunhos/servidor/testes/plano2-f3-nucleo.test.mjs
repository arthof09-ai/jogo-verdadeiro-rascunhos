// Plano 2, F3 (núcleo decidido; ordem de 2026-12-08): o dano por tipo, a fórmula do dado e o contador de
// Vantagem/Desvantagem (DESENHO-CONTADOR-VD-v2.md). Motor FALSO (testa o servidor, não a regra do VLAB); as formas
// do VLAB real entram nos testes unitários com a saída tal como o vlab-completo.js a devolve.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { montarMesa, exigirAplicada, recibo, varrer, NUMEROS_SO_MESTRE } from './ajudantes.mjs';
import { partesDoDano, formulaDoAtaque } from '../nucleo/sala.js';
import { contadorVD } from '../nucleo/contador-vd.js';
import { projetarEvento } from '../nucleo/projecao.js';

const PACOTE = JSON.parse(readFileSync(new URL('../dados/terreno-floresta.json', import.meta.url), 'utf8'));

// ------------------------------------------------------------------ item 1: o dano por tipo

test('F3 dano por tipo: VLAB real com UMA parcela e RD — uma parte com o EFECTIVO (nunca o bruto nem a RD)', () => {
  const saida = { danoAplicado: { parcelas: [{ tipo: 'cortante', expressao: '2d6+4', faces: [5, 6], subtotal: 15 }], total: 15 }, rdAplicada: 4, totalEfectivo: 11 };
  const partes = partesDoDano(saida, ['cortante'], 11);
  assert.deepEqual(partes, [{ tipo: 'cortante', valor: 11 }]);
  assert.equal(JSON.stringify(partes).includes('15'), false, 'o bruto não sai');
});

test('F3 dano por tipo: VLAB real com várias parcelas (sem RD) — um número por tipo, a soma é o dano', () => {
  const saida = {
    danoAplicado: { parcelas: [
      { tipo: 'cortante', expressao: '1d6+2', faces: [4], subtotal: 6 },
      { tipo: 'fogo', expressao: '1d4', faces: [3], subtotal: 3 },
      { tipo: 'cortante', expressao: '1d4', faces: [2], subtotal: 2 },
    ], total: 11 },
    rdAplicada: null, totalEfectivo: 11,
  };
  assert.deepEqual(partesDoDano(saida, ['cortante', 'fogo'], 11), [{ tipo: 'cortante', valor: 8 }, { tipo: 'fogo', valor: 3 }]);
});

test('F3 dano por tipo: sem partes, fica o valor total — soma diferente, RD com várias parcelas, tipo em falta, motor falso com 2 tipos', () => {
  const p = (subs) => ({ danoAplicado: { parcelas: subs.map(([tipo, subtotal]) => ({ tipo, subtotal, faces: [] })), total: 0 }, rdAplicada: null });
  assert.equal(partesDoDano(p([['cortante', 5], ['fogo', 4]]), [], 8), null, 'soma 9 ≠ dano 8');
  assert.equal(partesDoDano({ ...p([['cortante', 5], ['fogo', 4]]), rdAplicada: 2 }, [], 7), null, 'o motor não reparte RD: não se inventa');
  assert.equal(partesDoDano(p([[null, 5], ['fogo', 4]]), [], 9), null);
  assert.equal(partesDoDano({ danoAplicado: 9 }, ['cortante', 'fogo'], 9), null, 'falso com 2 tipos: só o total');
  assert.deepEqual(partesDoDano({ danoAplicado: 9 }, ['cortante'], 9), [{ tipo: 'cortante', valor: 9 }]);
  assert.equal(partesDoDano({ danoAplicado: 0 }, ['cortante'], 0), null, 'sem dano não há partes');
});

// ------------------------------------------------------------------ item 2: a fórmula do dado

test('F3 fórmula: VLAB real com Desvantagem 1 — expressão, faces dos 2 conjuntos, bónus, ajuste, níveis, resultados, total', () => {
  const saida = {
    rolagem: { expressao: '1d20+4', conjuntosDeFaces: [[12], [5]], bonus: 4, ajusteVantagemDesvantagem: -2, niveisLiquidos: -1, resultados: [14, 7], escolhido: 7, total: 7 },
    defesaUsada: { valor: 5551, nomeDaRegra: 'CA' }, rdAplicada: 41,
  };
  const f = formulaDoAtaque(saida, '1d20+4');
  assert.deepEqual(f, { expressao: '1d20+4', conjuntos: [[12], [5]], bonus: 4, ajusteVD: -2, niveisVD: -1, resultados: [14, 7], total: 7 });
  const texto = JSON.stringify(f);
  assert.equal(texto.includes('5551') || texto.includes('41') || /defesa|ca"|rd/i.test(texto), false, 'nunca a CA nem a RD do alvo');
});

test('F3 fórmula: motor falso (só faces e total) e formas inválidas', () => {
  assert.deepEqual(formulaDoAtaque({ rolagem: { faces: [9], expressao: '1d20+4', total: 14 } }, '1d20+4'),
    { expressao: '1d20+4', conjuntos: [[9]], bonus: null, ajusteVD: null, niveisVD: null, resultados: null, total: 14 });
  assert.equal(formulaDoAtaque({ rolagem: { conjuntosDeFaces: [[0]], total: 3 } }, '1d20'), null, 'face 0');
  assert.equal(formulaDoAtaque({ rolagem: { conjuntosDeFaces: [[3]], total: 3, resultados: [3, 4] } }, '1d20'), null, 'resultados a mais');
  assert.equal(formulaDoAtaque({ rolagem: { faces: [3] } }, '1d20'), null, 'sem total');
  assert.equal(formulaDoAtaque({}, '1d20'), null);
});

/** Ataque da heroína ao orc (o falso acerta e tira 1176, cortante). */
function ataqueDaHeroina() {
  const m = montarMesa({ comAliada: true, comEspectador: true });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
  const orc = m.clientes.heroina.idPorNome('Orc');
  exigirAplicada(m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }));
  return { m, orc };
}

test('F3 dano por tipo + fórmula no fio: a heroína vê as partes e a fórmula do ataque DELA; a aliada e o espectador não', () => {
  const { m, orc } = ataqueDaHeroina();
  const { heroina: h, aliada: a, espectador: e } = m.clientes;
  const [dano] = h.eventos('dano');
  assert.equal(dano.dados.alvoId, orc);
  assert.deepEqual(dano.dados.partes, [{ tipo: 'cortante', valor: 1176 }]);
  assert.equal(dano.dados.partes.reduce((s, p) => s + p.valor, 0), dano.dados.valor, 'a soma das partes é o valor');
  const [atq] = h.eventos('ataque');
  assert.equal(atq.dados.formula.expressao, '1d20+4');
  assert.deepEqual(atq.dados.formula.conjuntos, [atq.dados.faces]);
  assert.equal(atq.dados.formula.total, atq.dados.total);
  for (const c of [a, e]) {
    const [d] = c.eventos('dano');
    assert.deepEqual(Object.keys(d.dados).sort(), ['alvoId', 'autorId'], `${c.nome}: o número do dano não lhe chega`);
    const [at] = c.eventos('ataque');
    assert.equal(at.dados.formula, undefined, `${c.nome}: a fórmula é só dela`);
  }
});

test('F3: os números do Mestre nunca entram nas partes, na fórmula nem na caixa V/D (canários)', () => {
  const { m } = ataqueDaHeroina();
  for (const c of [m.clientes.heroina, m.clientes.aliada, m.clientes.espectador]) {
    for (const msg of c.msgs) {
      const alvo = [msg?.dados?.partes, msg?.dados?.formula, msg?.dados?.vd, msg?.propria?.vd, ...(msg.ataques ?? []).map((x) => x.vd)];
      varrer(alvo, ({ valor, ehChave }) => {
        if (!ehChave && typeof valor === 'number') assert.equal(NUMEROS_SO_MESTRE.includes(valor), false, `canário ${valor} em ${c.nome}`);
        if (ehChave) assert.equal(/^(ca|rd|defesa|vida|vidaActual|alma)$/i.test(valor), false, `chave ${valor} em ${c.nome}`);
      });
    }
  }
});

test('F3: a projecção deixa passar `partes` só a quem causou ou recebeu (lista de campos permitidos)', () => {
  const ev = { journalSeq: 9, tipo: 'dano', dados: { alvoId: 'b', autorId: 'a', valor: 7, tipos: ['fogo'], partes: [{ tipo: 'fogo', valor: 7 }] }, soMestre: null };
  assert.deepEqual(projetarEvento(ev, { papel: 'jogadora', figuraId: 'a' }).partes, [{ tipo: 'fogo', valor: 7 }]);
  assert.deepEqual(projetarEvento(ev, { papel: 'jogadora', figuraId: 'b' }).partes, [{ tipo: 'fogo', valor: 7 }]);
  assert.equal(projetarEvento(ev, { papel: 'jogadora', figuraId: 'c' }).partes, undefined);
  assert.equal(projetarEvento(ev, { papel: 'espectador' }).partes, undefined);
});

// ------------------------------------------------------------------ item 3: o contador de Vantagem/Desvantagem

test('F3 contador: a aritmética do painel (desenho §5.2 e §10) — anulação 1×1 e SEM tecto (P-VD-1 «usam-se todas»)', () => {
  const vd = (pares) => contadorVD(pares.map(([fonte, niveis]) => ({ fonte, niveis })));
  assert.deepEqual(vd([]), { estado: 'neutro', numero: 0, liquido: 0, vantagem: 0, desvantagem: 0, anula: 0, fontes: [] });
  const a = vd([['elevado', 1], ['oportunidade', 1], ['caida', 1]]);
  assert.deepEqual([a.estado, a.numero, a.anula], ['vantagem', 1, 1], '2 Vant. + 1 Desv. = 1 Vant.');
  const b = vd([['caida', 1], ['fraca', 1], ['corpoPartido', 1], ['elevado', 1], ['oportunidade', 1], ['flanco', 1]]);
  assert.deepEqual([b.estado, b.numero], ['neutro', 0], '3 + 3 = rolagem normal → NEUTRO 0');
  // P-VD-1: a soma inteira, sem parar no 4 (o exemplo dos 6 com Mirar 2 → Desvantagem 4; 9 → 9).
  const c = vd([['caida', 3], ['fraca', 3], ['elevado', 2]]);
  assert.deepEqual([c.estado, c.numero, c.desvantagem, c.vantagem, c.anula], ['desvantagem', 4, 6, 2, 2]);
  const d = vd([['caida', 5], ['fraca', 4]]);
  assert.deepEqual([d.estado, d.numero, d.liquido], ['desvantagem', 9, -9], 'a caixa mostra 9, não 4');
  assert.equal(vd([['inventada', 2]]).numero, 0, 'fonte sem nome não entra (falha fechada)');
});

/** A conta da D3 do VLAB (vlab-completo.js, «D3 — Vantagem/Desvantagem líquida»), sem o tecto: o que o motor recebe. */
function liquidoDoContexto(ctx) {
  const v = Math.max(0, ctx.niveisVantagem | 0) + (ctx.flanqueando ? 1 : 0);
  const d = Math.max(0, ctx.niveisDesvantagem | 0) + (ctx.atacanteFraco ? 1 : 0) + (ctx.atacanteCaido ? 1 : 0);
  return v - d;
}

test('F3 contador: em repouso está NEUTRO; o golpe que a deixa Fraca muda a caixa no mesmo evento `estado` (só para ela)', () => {
  const m = montarMesa({ comAliada: true, comEspectador: true });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
  const { heroina: h, aliada: a, espectador: e } = m.clientes;
  assert.equal(h.ultimo('ROOM_SNAPSHOT').propria.vd.estado, 'neutro');
  m.motor.cfg.dano = 4700; // 5150 → 450 (< 10%): Fraca
  exigirAplicada(m.intencao('heroina', { tipo: 'encerrar' }));
  exigirAplicada(m.intencao('aliada', { tipo: 'encerrar' }));
  const est = h.eventos('estado').filter((x) => x.dados.figuraId === h.figuraId && x.dados.vd);
  const ultimo = est[est.length - 1].dados.vd;
  assert.deepEqual([ultimo.estado, ultimo.numero, ultimo.fontes.map((f) => f.fonte)], ['desvantagem', 1, ['fraca']]);
  // §3: a caixa alheia não existe no ecrã dela — nenhum `vd` da heroína chega à aliada nem ao espectador.
  for (const c of [a, e]) {
    for (const x of c.msgs) {
      if (x.type === 'ROOM_EVENT' && x.dados?.figuraId === h.figuraId) assert.equal(x.dados.vd, undefined, `${c.nome}: vd alheio`);
      if (x.type === 'ROOM_SNAPSHOT' && x.propria) assert.notEqual(x.propria.figuraId, h.figuraId);
    }
  }
  assert.equal(JSON.stringify(e.msgs).includes('"vd"'), false, 'o espectador não tem caixa');
});

test('F3 contador: em declaração a caixa de cada alvo é a MESMA conta que vai ao motor (desenho §7.1)', () => {
  const m = montarMesa();
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
  const h = m.clientes.heroina;
  m.motor.cfg.dano = 4700;
  exigirAplicada(m.intencao('heroina', { tipo: 'encerrar' })); // o orc tira-lhe 4700: Fraca
  const op = h.ultimo('ROOM_OPTIONS');
  const atq = op.ataques.find((x) => x.arma === 'chicote-teste');
  assert.ok(atq?.vd, 'cada opção de ataque leva a caixa contra esse alvo');
  exigirAplicada(m.intencao('heroina', { tipo: 'atacar', alvoId: atq.alvoId, arma: 'chicote-teste' }));
  const ctx = m.motor.chamadas[m.motor.chamadas.length - 1].contexto;
  assert.equal(atq.vd.liquido, liquidoDoContexto(ctx), 'caixa = motor');
  assert.equal(atq.vd.liquido, -1);
});

/** Um par de casas pisáveis, vizinhas, com `cima` pelo menos uma casa (casaM) acima de `baixo`. */
function parElevado(m) {
  const j = m.sala.depuracao.juizoTerreno();
  const k = (x, y) => (x < 0 || y < 0 || x >= j.largura || y >= j.altura ? null : j.casas[y * j.largura + x]);
  for (const c of j.casas) {
    if (!c.passavel || c.agua) continue;
    for (const [dx, dy] of [[1, 0], [0, 1], [-1, 0], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]]) {
      const o = k(c.x + dx, c.y + dy);
      if (o && o.passavel && !o.agua && c.peM - o.peM >= j.casaM + 0.05) return { cima: { x: c.x, y: c.y }, baixo: { x: o.x, y: o.y }, dif: c.peM - o.peM, casaM: j.casaM };
    }
  }
  return null;
}

test('F3 contador, P-VD-2/3/4: quem está uma casa acima tem +1 Vantagem (caixa e motor); o de baixo ataca normal', () => {
  const sonda = montarMesa({ terreno: PACOTE, mapa: { largura: 50, altura: 50 } });
  sonda.entrarTodos();
  const par = parElevado(sonda);
  assert.ok(par, 'o mapa da floresta tem um degrau de uma casa');
  // Ela EM CIMA: Vantagem 1 contra o orc em baixo (corpo-a-corpo — P-VD-4 «vale para tudo»).
  const m = montarMesa({ terreno: PACOTE, mapa: { largura: 50, altura: 50 }, casas: { heroina: par.cima } });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', par.baixo]]);
  const h = m.clientes.heroina;
  const atq = h.ultimo('ROOM_OPTIONS').ataques[0];
  assert.deepEqual([atq.vd.estado, atq.vd.numero, atq.vd.fontes.map((f) => f.fonte)], ['vantagem', 1, ['elevado']]);
  assert.equal(h.ultimo('ROOM_SNAPSHOT').propria.vd.estado, 'neutro', 'em repouso o terreno não conta (é posicional, §4.2)');
  exigirAplicada(m.intencao('heroina', { tipo: 'atacar', alvoId: atq.alvoId, arma: atq.arma }));
  const ctxDela = m.motor.chamadas[m.motor.chamadas.length - 1].contexto;
  assert.equal(ctxDela.niveisVantagem, 1, 'o motor recebe a Vantagem do terreno');
  assert.equal(liquidoDoContexto(ctxDela), atq.vd.liquido);
  // O orc EM BAIXO ataca-a: P-VD-3 «o de baixo ataca normal» — sem Desvantagem por estar embaixo.
  m.motor.cfg.dano = 1;
  exigirAplicada(m.intencao('heroina', { tipo: 'encerrar' }));
  const ctxOrc = m.motor.chamadas[m.motor.chamadas.length - 1].contexto;
  assert.equal(ctxOrc.niveisVantagem, 0);
  assert.equal(liquidoDoContexto(ctxOrc), 0);
  // E ao contrário: ela em baixo ataca normal; o orc (a IA anda antes de bater) recebe +1 só se bater de cima.
  const m2 = montarMesa({ terreno: PACOTE, mapa: { largura: 50, altura: 50 }, casas: { heroina: par.baixo } });
  m2.entrarTodos();
  m2.iniciarCombate([['orc-teste', par.cima]]);
  m2.motor.cfg.dano = 1;
  const atq2 = m2.clientes.heroina.ultimo('ROOM_OPTIONS').ataques[0];
  assert.equal(atq2.vd.estado, 'neutro', 'ela em baixo: normal');
  exigirAplicada(m2.intencao('heroina', { tipo: 'encerrar' }));
  const chamadaOrc = m2.motor.chamadas[m2.motor.chamadas.length - 1];
  const j = m2.sala.depuracao.juizoTerreno();
  const orcAgora = m2.sala.depuracao.estado().figuras[atq2.alvoId];
  const pe = (c) => j.casas[c.y * j.largura + c.x].peM;
  const emCima = pe(orcAgora) - pe(par.baixo) >= j.casaM - 1e-9;
  assert.equal(chamadaOrc.contexto.niveisVantagem, emCima ? 1 : 0, `o orc em (${orcAgora.x},${orcAgora.y}): +1 só se estiver uma casa acima`);
});

test('F3 contador, ser alvo (§3, EM-VD-16): o orc com Vantagem contra ela não lhe mexe na caixa', () => {
  const sonda = montarMesa({ terreno: PACOTE, mapa: { largura: 50, altura: 50 } });
  sonda.entrarTodos();
  const par = parElevado(sonda);
  const m = montarMesa({ terreno: PACOTE, mapa: { largura: 50, altura: 50 }, casas: { heroina: par.baixo } });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', par.cima]]);
  m.motor.cfg.dano = 1;
  const h = m.clientes.heroina;
  exigirAplicada(m.intencao('heroina', { tipo: 'encerrar' }));
  for (const ev of h.eventos('estado').filter((x) => x.dados.vd)) assert.equal(ev.dados.vd.estado, 'neutro');
});

/**
 * B5 (P2 JV2.3; plano F3): numa bateria de 50 turnos, o chip é sempre igual à ficha. A «ficha» é o estado da figura
 * dela no servidor (caída, Fraca, corpo partido); o «chip» é a última caixa que ela RECEBEU (snapshot ou `estado`).
 * E em cada ataque dela, a caixa da opção escolhida = o líquido que o motor recebeu (o recibo).
 */
test('F3 contador, B5: 50 turnos com quedas, Fraca e corpo partido — o chip é sempre igual à ficha, e ao motor', () => {
  const m = montarMesa();
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
  const h = m.clientes.heroina;
  const vidaTotal = m.fichas['heroina-teste'].vidaTotal;
  let ataquesConferidos = 0;
  let conferencias = 0;
  const vistos = new Set();
  const chipDela = () => {
    for (let i = h.msgs.length - 1; i >= 0; i--) {
      const x = h.msgs[i];
      if (x.type === 'ROOM_SNAPSHOT' && x.propria?.vd) return x.propria.vd;
      if (x.type === 'ROOM_EVENT' && x.tipo === 'estado' && x.dados.figuraId === h.figuraId && x.dados.vd) return x.dados.vd;
    }
    return null;
  };
  const daFicha = () => {
    const f = m.sala.depuracao.estado().figuras[h.figuraId];
    const fontes = [];
    if (f.caido) fontes.push('caida');
    if (f.vidaActual * 10 < vidaTotal) fontes.push('fraca');
    if (f.corpoPartido) fontes.push('corpoPartido');
    conferencias += 1;
    return fontes;
  };
  for (let turno = 1; turno <= 50; turno++) {
    const st = m.sala.depuracao.estado();
    assert.equal(st.fase, 'combate', `turno ${turno}: a batalha continua`);
    const chip = chipDela();
    assert.deepEqual(chip.fontes.map((f) => f.fonte), daFicha(), `turno ${turno}: chip = ficha`);
    vistos.add(chip.estado + ':' + chip.numero);
    // Às vezes a heroína falha crítico (cai, ou parte o corpo); às vezes erra.
    const ops = h.ultimo('ROOM_OPTIONS');
    const atq = ops?.ataques?.find((x) => x.arma === 'chicote-teste');
    if (atq) {
      m.motor.cfg.resultado = turno % 9 === 4 ? 'falha_critica' : turno % 2 ? 'acerto' : 'erro';
      const r = m.intencao('heroina', { tipo: 'atacar', alvoId: atq.alvoId, arma: atq.arma });
      const ctx = m.motor.chamadas[m.motor.chamadas.length - 1].contexto;
      assert.equal(atq.vd.liquido, liquidoDoContexto(ctx), `turno ${turno}: caixa em declaração = motor`);
      ataquesConferidos += 1;
      if (recibo(r).estado === 'AGUARDANDO_MESTRE') {
        const c = m.clientes.mestre.ultimo('MASTER_CARD');
        const desgraca = turno % 18 === 4 ? 'quebra-corpo' : 'cai';
        exigirAplicada(m.mestre('MASTER_APPROVE', { cartaoId: c.cartaoId, decisao: 'editar', edicao: { desgraca } }));
        assert.deepEqual(chipDela().fontes.map((f) => f.fonte), daFicha(), `turno ${turno}: chip = ficha logo depois da desgraça`);
      }
      m.motor.cfg.resultado = 'acerto';
    }
    // A Vida dela sobe e desce à volta dos 10 % (o falso com dano negativo devolve Vida: só para a bateria). O orc
    // não morre: os golpes dela de 1176 só acertam metade das vezes e o orc tem 7777 — a bateria para a meio se
    // morrer (a fase deixa de ser combate e o primeiro assert diz).
    m.motor.cfg.dano = turno % 7 === 3 ? 4700 : turno % 7 === 5 ? -4700 : 0;
    exigirAplicada(m.intencao('heroina', { tipo: 'encerrar' }), `encerrar ${turno}`);
    assert.deepEqual(chipDela().fontes.map((f) => f.fonte), daFicha(), `turno ${turno}: chip = ficha depois da vez do orc`);
  }
  console.log('F3-B5 ' + JSON.stringify({ turnos: 50, ataquesConferidos, conferenciasChipFicha: conferencias, estadosDaCaixa: [...vistos].sort() }));
  assert.ok(ataquesConferidos >= 40, `${ataquesConferidos} ataques conferidos`);
  assert.ok(vistos.size >= 2, `a bateria passou por mais de um estado da caixa: ${[...vistos]}`);
});
