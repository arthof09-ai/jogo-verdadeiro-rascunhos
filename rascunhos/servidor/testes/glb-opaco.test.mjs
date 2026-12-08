// Volta de Código 7, item 1 (follow-up BLOQUEANTE PRÉ-GLB da conferência da Volta 4): o canal do `visual.glb`.
// O texto de `visual.glb` vai verbatim à jogadora (projecao.js visualDaFigura). Antes de qualquer ficha ter GLB, ele
// passa a ser uma REFERÊNCIA OPACA (glb-opaco.js), e há um canário sobre o VALOR, não só sobre as chaves
// (ajudantes.mjs canarioGlb). Aqui provam-se quatro coisas:
//   1. a regra aceita a referência opaca e recusa nomes, caminhos de fora e truques;
//   2. o carregador recusa a ficha com um GLB identificativo, e as fichas actuais carregam como antes;
//   3. falha fechada: mesmo uma ficha que fuja ao carregador não põe o nome no fio (sai null);
//   4. o canário APANHA um valor identificativo de teste e não é vácuo (vê o valor opaco quando ele existe).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  montarMesa, listaDeFichas, fichasDeTeste, canarioGlb, pedacosIdentificativos, MIN_PEDACO, MIN_PEDACO_ID_SO_HEX,
} from './ajudantes.mjs';
import { glbOpaco, PADRAO_GLB_OPACO } from '../nucleo/glb-opaco.js';
import { carregarFichas } from '../nucleo/carregar-fichas.js';
import { visualDaFigura } from '../nucleo/projecao.js';
import { congelarProfundo } from '../nucleo/util.js';

// O valor identificativo de TESTE: o nome verdadeiro do orc («Orc Verdadeiro Teste») no nome do ficheiro. A Party só
// conhece «Orc 1»; «verdadeiro» é segredo do Mestre.
const GLB_IDENTIFICATIVO = 'res://modelos/figuras/orc-verdadeiro.glb';
const GLB_OPACO = 'res://modelos/figuras/0a1b2c3d4e5f.glb';
const PARTY = ['heroina', 'aliada', 'espectador'];

function fichasComGlbDoOrc(glb) {
  const lista = listaDeFichas({ comAliada: true });
  lista.find((f) => f.id === 'orc-teste').visual.glb = glb;
  return lista;
}

// A mesa: todos entram, o Mestre põe o orc e o lobo, e cada papel da Party pede um snapshot novo.
function mesa(fichas) {
  const m = montarMesa({ comAliada: true, comEspectador: true, fichas });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 6 }], ['lobo-teste', { x: 12, y: 12 }]]);
  for (const k of PARTY) m.enviar(k, { type: 'ROOM_RESYNC' });
  return m;
}

test('VC7 item 1: a regra da referência opaca', () => {
  assert.equal(PADRAO_GLB_OPACO, '^res://modelos/figuras/[0-9a-f]{12}\\.glb$');
  assert.ok(glbOpaco(GLB_OPACO));
  for (const mau of [
    GLB_IDENTIFICATIVO, 'res://modelos/figuras/nie-li.glb', 'res://testes/manequim/andar-v3.glb',
    'res://modelos/figuras/0A1B2C3D4E5F.glb', 'res://modelos/figuras/0a1b2c3d4e5.glb', 'res://modelos/figuras/0a1b2c3d4e5f0.glb',
    'res://modelos/figuras/0a1b2c3d4e5fxglb', 'res://modelos/figuras/0a1b2c3d4e5f.glb/../orc.glb', 'res://modelos/figuras/orc/0a1b2c3d4e5f.glb',
    '/tmp/0a1b2c3d4e5f.glb', '', null, undefined, 7,
  ]) assert.equal(glbOpaco(mau), false, `recusa ${JSON.stringify(mau)}`);
});

test('VC7 item 1: o carregador recusa a ficha com GLB identificativo; as fichas actuais carregam como antes', () => {
  const mau = carregarFichas(fichasComGlbDoOrc(GLB_IDENTIFICATIVO));
  assert.equal(mau.ok, false, 'a sala não abre com um GLB identificativo');
  assert.ok(mau.erros.some((e) => e.campo.endsWith('visual.glb') && /não casa/.test(e.motivo)), JSON.stringify(mau.erros));
  assert.equal(carregarFichas(fichasComGlbDoOrc(GLB_OPACO)).ok, true, 'a referência opaca carrega');
  // As fichas que o repo tem hoje (a fixture e a bancada) carregam e não têm GLB nenhum: nada mudou nelas.
  for (const rel of ['../dados-exemplo/fichas-ficticias.json', '../autojogo/fichas-bancada.json']) {
    const bruto = JSON.parse(readFileSync(new URL(rel, import.meta.url), 'utf8'));
    const r = carregarFichas(bruto);
    assert.equal(r.ok, true, rel + ': carrega');
    for (const f of r.lista) assert.equal(f.visual?.glb, undefined, `${rel} ${f.id}: sem GLB`);
  }
});

test('VC7 item 1: falha fechada — uma ficha que fuja ao carregador não põe o GLB identificativo no fio', () => {
  // Fichas montadas à mão, SEM o carregador (como um caminho futuro que se esquecesse dele).
  const base = fichasDeTeste({ comAliada: true });
  const fichas = {};
  for (const [id, f] of Object.entries(base)) fichas[id] = JSON.parse(JSON.stringify(f));
  fichas['orc-teste'].visual.glb = GLB_IDENTIFICATIVO;
  congelarProfundo(fichas);
  assert.deepEqual(visualDaFigura(fichas['orc-teste']), { glb: null, alturaM: 3.6, marcador: 'marcador' });
  const m = mesa(fichas);
  for (const k of [...PARTY, 'mestre']) {
    const r = canarioGlb(m.clientes[k].msgs, fichas, { glbOpaco });
    assert.ok(r.vistos >= 2, `${k}: o canário viu chaves glb (${r.vistos})`);
    assert.equal(r.comTexto, 0, `${k}: nenhum GLB com texto chegou`);
    assert.deepEqual(r.achados, [], k + ': canário do valor limpo');
    assert.ok(!JSON.stringify(m.clientes[k].msgs).includes('orc-verdadeiro'), k + ': o texto não aparece em lado nenhum');
  }
});

test('VC7 item 1: o canário do valor APANHA um GLB identificativo de teste', () => {
  const fichas = fichasDeTeste({ comAliada: true });
  assert.ok(pedacosIdentificativos(fichas).includes('verdadeiro'), 'o nome verdadeiro do orc está nos pedaços');
  // O que a projecção ANTIGA (verbatim, antes desta volta) mandava: a figura da Party com o caminho tal e qual.
  const projeccaoAntiga = (f) => ({ glb: typeof f.visual?.glb === 'string' && f.visual.glb !== '' ? f.visual.glb : null, alturaM: f.visual.alturaM, marcador: f.visual.marcador });
  const fichaMa = { ...fichas['orc-teste'], visual: { ...fichas['orc-teste'].visual, glb: GLB_IDENTIFICATIVO } };
  const fuga = [
    { type: 'ROOM_SNAPSHOT', figuras: [{ id: 'f1', nomePublico: 'Orc 1', visual: projeccaoAntiga(fichaMa) }] },
    { type: 'ROOM_EVENT', tipo: 'colocacao', dados: { figuraId: 'f1', nomePublico: 'Orc 1', visual: projeccaoAntiga(fichaMa) } },
  ];
  const r = canarioGlb(fuga, fichas, { glbOpaco });
  assert.equal(r.comTexto, 2);
  assert.ok(r.achados.some((a) => a.porque === 'fora da referência opaca'), JSON.stringify(r.achados));
  assert.ok(r.achados.some((a) => a.porque === 'identifica: «verdadeiro»'), JSON.stringify(r.achados));
  assert.ok(r.achados.some((a) => a.porque === 'identifica: «orc»'), JSON.stringify(r.achados));
  // Um nome que ESCAPE à lista de pedaços (não é de nenhuma ficha) é apanhado pela regra opaca, mesmo assim.
  const r2 = canarioGlb([{ type: 'X', glb: 'res://modelos/figuras/nie-li.glb' }], fichas, { glbOpaco });
  assert.deepEqual(r2.achados.map((a) => a.porque), ['fora da referência opaca']);
  // E a referência opaca não dispara nada.
  assert.deepEqual(canarioGlb([{ type: 'X', glb: GLB_OPACO }], fichas, { glbOpaco }).achados, []);
});

test('VC7 item 1: com GLB opaco, o canal funciona e o canário não é vácuo', () => {
  const r0 = carregarFichas(fichasComGlbDoOrc(GLB_OPACO));
  assert.equal(r0.ok, true);
  const m = mesa(r0.fichas);
  for (const k of [...PARTY, 'mestre']) {
    const r = canarioGlb(m.clientes[k].msgs, r0.fichas, { glbOpaco });
    // A Party recebe-o na colocação e no snapshot; o Mestre, no bloco `mestre` do snapshot.
    const minimo = k === 'mestre' ? 1 : 2;
    assert.ok(r.comTexto >= minimo, `${k}: o GLB opaco chegou (${r.comTexto} vez(es))`);
    assert.deepEqual(r.achados, [], k + ': canário do valor limpo');
  }
  const col = m.clientes.heroina.eventos('colocacao').find((e) => e.dados.nomePublico?.startsWith('Orc'));
  assert.equal(col?.dados.visual.glb, GLB_OPACO, 'a colocação do orc leva a referência opaca, igual');
});

// Volta de Código 10, item 1: o mínimo de comprimento no pedaço `id` do canário. Um id curto só de hex cabe dentro
// dos 12 hex de uma referência opaca legítima; sem o mínimo, o canário acusava-a em falso.
test('VC10 item 1: um id curto só de hex não dá falso positivo dentro de uma referência opaca legítima', () => {
  assert.equal(MIN_PEDACO, 3);
  assert.equal(MIN_PEDACO_ID_SO_HEX, 13, 'mais comprido do que os 12 hex da referência: nunca cabe dentro dela');
  const fichas = {
    ...fichasDeTeste({ comAliada: true }),
    a1: { id: 'a1', nome: 'Zé' }, // 2 letras: abaixo do mínimo geral
    c3d4: { id: 'c3d4', nome: 'Xu' }, // só hex, 4 letras: cabia no código
    'b2c3d4e5f0a1b': { id: 'b2c3d4e5f0a1b', nome: 'Yu' }, // só hex, 13 letras: não cabe no código, entra
    'xyz-c3d4': { id: 'xyz-c3d4', nome: 'Wu' }, // inteiro tem hífen (não é só hex): entra; a parte «c3d4» não
  };
  const pedacos = pedacosIdentificativos(fichas);
  for (const fora of ['a1', 'c3d4']) assert.ok(!pedacos.includes(fora), `«${fora}» não é pedaço`);
  for (const dentro of ['b2c3d4e5f0a1b', 'xyz-c3d4', 'xyz', 'orc', 'verdadeiro']) assert.ok(pedacos.includes(dentro), `«${dentro}» é pedaço`);
  // A referência opaca legítima tem «a1» e «c3d4» lá dentro: o canário fica limpo.
  assert.ok(GLB_OPACO.includes('a1') && GLB_OPACO.includes('c3d4'), 'o código da referência contém os ids curtos');
  assert.deepEqual(canarioGlb([{ type: 'X', glb: GLB_OPACO }], fichas, { glbOpaco }).achados, []);
  // E o canário não ficou cego: o id comprido só de hex dentro de um valor é acusado (e também pela regra opaca).
  const r = canarioGlb([{ type: 'X', glb: 'res://modelos/figuras/b2c3d4e5f0a1b.glb' }], fichas, { glbOpaco });
  assert.deepEqual(r.achados.map((a) => a.porque).sort(), ['fora da referência opaca', 'identifica: «b2c3d4e5f0a1b»'].sort());
  // Um GLB com o id curto fora da referência opaca continua acusado pela regra opaca.
  const r2 = canarioGlb([{ type: 'X', glb: 'res://modelos/figuras/c3d4.glb' }], fichas, { glbOpaco });
  assert.deepEqual(r2.achados.map((a) => a.porque), ['fora da referência opaca']);
});
