// Volta de Código 10, item 1: a ponte schema↔código do padrão da referência opaca do GLB.
//
// O padrão está escrito à mão em DOIS sítios: no protocolo (rascunhos/protocolo/v2/comum.schema.json,
// $defs.visualFigura.properties.glb.pattern) e no servidor (nucleo/glb-opaco.js, PADRAO_GLB_OPACO). O servidor não
// carrega schemas: se um dos dois mudar sem o outro, o servidor deixa passar o que o protocolo recusa (ou o contrário)
// e ninguém dava por isso. Este teste é a rede: falha se os dois textos divergirem, e confere que o padrão do schema
// se comporta como o do código numa bateria de valores bons e maus.
//
// ONDE CORRE: como o tecto-faces-schema.test.mjs, no job `protocolo` do CI (testes.yml, «Recolher o tráfego dos testes
// do servidor», sem --permission). No job `servidor` a leitura está limitada a rascunhos/servidor/* e o schema fica de
// fora: aí salta. Se saltar DENTRO do job `protocolo` (GITHUB_JOB=protocolo), falha.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { PADRAO_GLB_OPACO, glbOpaco } from '../nucleo/glb-opaco.js';

const URL_SCHEMA = new URL('../../protocolo/v2/comum.schema.json', import.meta.url);
const PODE_LER = !process.permission || process.permission.has('fs.read', fileURLToPath(URL_SCHEMA));
const NO_JOB_PROTOCOLO = process.env.GITHUB_JOB === 'protocolo';
const saltar = PODE_LER ? false : 'o schema está fora da leitura permitida (job `servidor`); a ponte corre no job `protocolo`';

function padraoDoSchema() {
  const comum = JSON.parse(readFileSync(URL_SCHEMA, 'utf8'));
  const glb = comum.$defs?.visualFigura?.properties?.glb;
  assert.ok(glb, 'comum.schema.json tem $defs.visualFigura.properties.glb');
  assert.equal(typeof glb.pattern, 'string', 'o glb do schema tem um pattern');
  return glb.pattern;
}

test('GLB opaco: no job `protocolo` a ponte NUNCA salta', () => {
  if (NO_JOB_PROTOCOLO) assert.ok(PODE_LER, 'no job `protocolo` o schema tem de ser legível');
});

test('GLB opaco: o padrão do schema (comum.schema.json) é o mesmo texto da constante do código (glb-opaco.js)', { skip: saltar }, () => {
  assert.equal(padraoDoSchema(), PADRAO_GLB_OPACO, 'visualFigura.glb.pattern = PADRAO_GLB_OPACO');
});

test('GLB opaco: o padrão do schema decide como o código numa bateria de valores', { skip: saltar }, () => {
  const re = new RegExp(padraoDoSchema(), 'u');
  const valores = [
    'res://modelos/figuras/0a1b2c3d4e5f.glb', 'res://modelos/figuras/ffffffffffff.glb', 'res://modelos/figuras/000000000000.glb',
    'res://modelos/figuras/orc-verdadeiro.glb', 'res://modelos/figuras/0A1B2C3D4E5F.glb', 'res://modelos/figuras/0a1b2c3d4e5.glb',
    'res://modelos/figuras/0a1b2c3d4e5f0.glb', 'res://modelos/figuras/0a1b2c3d4e5fxglb', 'res://modelos/figuras/orc/0a1b2c3d4e5f.glb',
    'res://modelos/figuras/0a1b2c3d4e5f.glb/../orc.glb', 'res://testes/manequim/andar-v3.glb', '/tmp/0a1b2c3d4e5f.glb', '',
  ];
  let bons = 0;
  for (const v of valores) {
    assert.equal(re.test(v), glbOpaco(v), `schema e código decidem igual para ${JSON.stringify(v)}`);
    if (glbOpaco(v)) bons += 1;
  }
  assert.equal(bons, 3, 'a bateria tem bons e maus (não é vácua)');
});
