// ORDEM PLANO 2 F4 §3 — follow-ups da conferência, item 5: a ponte schema↔código do tecto de sanidade das faces.
//
// O schema do protocolo (rascunhos/protocolo/v2/comum.schema.json, dadosFisicos.faces.items: minimum/maximum) NÃO é
// aplicado em runtime: o servidor não carrega schemas, valida a forma à mão (sala.js, dadosFisicosBemFormados, com
// TECTO_SANIDADE_FACE de nucleo/dados-fisicos.js). Este teste é a ponte: falha se o tecto do schema divergir do tecto
// do código — pela constante E pelo comportamento da sala (a face no tecto passa a forma; tecto+1 cai em `formato`).
//
// ONDE CORRE: no job `protocolo` do CI (testes.yml, passo «Recolher o tráfego dos testes do servidor», que corre
// servidor/testes/*.test.mjs SEM --permission, em cada push). No job `servidor` a leitura está limitada a
// rascunhos/servidor/* e o schema fica fora: aí salta (como os testes de disco/rede saltam). Se alguma vez saltar
// DENTRO do job `protocolo` (GITHUB_JOB=protocolo), falha — a ponte não pode desaparecer em silêncio.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { TECTO_SANIDADE_FACE } from '../nucleo/dados-fisicos.js';
import { montarMesa, recibo } from './ajudantes.mjs';

const URL_SCHEMA = new URL('../../protocolo/v2/comum.schema.json', import.meta.url);
const PODE_LER = !process.permission || process.permission.has('fs.read', fileURLToPath(URL_SCHEMA));
const NO_JOB_PROTOCOLO = process.env.GITHUB_JOB === 'protocolo';
const saltar = PODE_LER ? false : 'o schema está fora da leitura permitida (job `servidor`); a ponte corre no job `protocolo`';

function itensDasFaces() {
  const comum = JSON.parse(readFileSync(URL_SCHEMA, 'utf8'));
  const def = comum.$defs?.dadosFisicos ?? comum.definitions?.dadosFisicos;
  assert.ok(def, 'comum.schema.json tem a definição dadosFisicos');
  const itens = def.properties?.faces?.items;
  assert.ok(itens && Number.isInteger(itens.minimum) && Number.isInteger(itens.maximum), 'faces.items com minimum/maximum inteiros');
  return itens;
}

test('tecto das faces: no job `protocolo` a ponte NUNCA salta', () => {
  if (NO_JOB_PROTOCOLO) assert.ok(PODE_LER, 'no job `protocolo` o schema tem de ser legível');
});

test('tecto das faces: o schema (comum.schema.json) e o código (TECTO_SANIDADE_FACE) dizem o mesmo número', { skip: saltar }, () => {
  const { minimum, maximum } = itensDasFaces();
  assert.equal(maximum, TECTO_SANIDADE_FACE, 'maximum do schema = tecto do código');
  assert.equal(minimum, -TECTO_SANIDADE_FACE, 'minimum do schema = −tecto do código');
});

test('tecto das faces: a sala aceita a forma no tecto do SCHEMA e recusa-a (`formato`) um passo acima', { skip: saltar }, () => {
  const { minimum, maximum } = itensDasFaces();
  const tentar = (face, i) => {
    const m = montarMesa();
    m.entrarTodos();
    m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
    const orc = m.clientes.heroina.idPorNome('Orc');
    return recibo(m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }, { intentId: `tecto-${i}`, dadosFisicos: { faces: [face] } }));
  };
  // No tecto: forma boa → é o intervalo que recusa (acao_invalida), não a forma.
  assert.equal(tentar(maximum, 0).motivo, 'acao_invalida', `face ${maximum} (maximum do schema): a forma passa`);
  assert.equal(tentar(minimum, 1).motivo, 'acao_invalida', `face ${minimum} (minimum do schema): a forma passa`);
  // Um passo fora do schema: a forma recusa.
  assert.equal(tentar(maximum + 1, 2).motivo, 'formato', `face ${maximum + 1}: a forma recusa`);
  assert.equal(tentar(minimum - 1, 3).motivo, 'formato', `face ${minimum - 1}: a forma recusa`);
});
