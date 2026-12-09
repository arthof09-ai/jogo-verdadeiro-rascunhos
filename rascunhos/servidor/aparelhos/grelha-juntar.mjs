// WEBGRELHA-6H (09/12/2026) — junta as partes da grelha de enquadramentos (`prova-web.mjs --grelha-parte=…`) num só
// relatório, com a forma do da grelha inteira (`resultados.mestre.grelha` e `resultados.mestre.paisagem.grelha`), para o
// passo «A grelha ficou medida toda» do CI a conferir com o critério de sempre (cada variação nas duas geometrias e nas
// duas entradas, sem erro).
//
//   node aparelhos/grelha-juntar.mjs --partes=<pasta com uma subpasta por parte> --saida=<pasta>
//
// Fail-closed: as partes têm de cobrir, em cada geometria e entrada, os índices 0..variacoes−1 uma vez cada (sem
// buracos nem sobreposições), e cada parte tem de trazer as medidas só da sua geometria e entrada. Se faltar uma parte
// (o job dela chumbou sem relatório) ou houver sobreposição, sai com 1 — e escreve na mesma o relatório junto com o
// que houver, para o passo seguinte dizer quantas medidas faltam.
import { mkdirSync, readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import path from 'node:path';

const a = Object.fromEntries(process.argv.slice(2).map((x) => /^--([a-z-]+)(?:=(.*))?$/.exec(x)).filter(Boolean).map((m) => [m[1], m[2] ?? true]));
if (typeof a.partes !== 'string' || typeof a.saida !== 'string') {
  console.error('uso: node aparelhos/grelha-juntar.mjs --partes=<pasta> --saida=<pasta>');
  process.exit(2);
}
const GEOS = ['retrato', 'paisagem'];
const ENTRADAS = ['abas visíveis', 'abas escondidas'];
const erros = [];
const relatorios = [];
const procurar = (dir) => {
  for (const n of readdirSync(dir).sort()) {
    const p = path.join(dir, n);
    if (statSync(p).isDirectory()) procurar(p);
    else if (n === 'prova-web.json') relatorios.push(p);
  }
};
procurar(path.resolve(a.partes));

let variacoes = null;
const cobertura = {}; // `${geo}|${entrada}` → Map(índice → nome do relatório)
const medidas = {}; // `${geo}|${entrada}` → [{ de, medidas }]
const partes = [];
for (const f of relatorios) {
  const nome = path.relative(path.resolve(a.partes), f);
  let r;
  try {
    r = JSON.parse(readFileSync(f, 'utf8'));
  } catch (e) {
    erros.push(`${nome}: relatório ilegível (${e.message})`);
    continue;
  }
  const m = (r.resultados && r.resultados.mestre) || {};
  const parte = m.grelhaParte;
  if (!parte || !GEOS.includes(parte.geo) || !ENTRADAS.includes(parte.entrada) || !Number.isInteger(parte.de) || !Number.isInteger(parte.ate)) {
    erros.push(`${nome}: sem «grelhaParte» válida no relatório (${JSON.stringify(parte)})`);
    continue;
  }
  const x = parte.geo === 'retrato' ? m : m.paisagem || {};
  const g = x.grelha;
  const resumo = { relatorio: nome, ...parte, falhas: Array.isArray(r.falhas) ? r.falhas.length : null, medidas: g && Array.isArray(g.medidas) ? g.medidas.length : 0 };
  partes.push(resumo);
  const k = `${parte.geo}|${parte.entrada}`;
  // a cobertura declarada conta mesmo sem grelha no relatório: a falta de medidas vê-se no passo do critério
  cobertura[k] ??= new Map();
  const dobradas = [];
  for (let i = parte.de; i <= parte.ate; i++) {
    if (cobertura[k].has(i)) dobradas.push(`${i} (já em ${cobertura[k].get(i)})`);
    else cobertura[k].set(i, nome);
  }
  if (dobradas.length) erros.push(`${k}: ${nome} cobre variações que outra parte já cobre: ${dobradas.join(', ')}`);
  if (!g || !Array.isArray(g.medidas)) {
    erros.push(`${nome}: sem a grelha no relatório (${k}, ${parte.de}-${parte.ate})`);
    continue;
  }
  if (variacoes === null) variacoes = g.variacoes;
  else if (g.variacoes !== variacoes) erros.push(`${nome}: ${g.variacoes} variações, as outras partes ${variacoes}`);
  const alheias = g.medidas.filter((y) => y.entrada !== parte.entrada);
  if (alheias.length) erros.push(`${nome}: ${alheias.length} medidas de outra entrada que não «${parte.entrada}»`);
  if (g.medidas.length > parte.ate - parte.de + 1) erros.push(`${nome}: ${g.medidas.length} medidas para ${parte.ate - parte.de + 1} variações`);
  (medidas[k] ??= []).push({ de: parte.de, medidas: g.medidas.filter((y) => y.entrada === parte.entrada) });
}
if (variacoes === null) erros.push('nenhuma parte trouxe a grelha');
for (const geo of GEOS) {
  for (const ent of ENTRADAS) {
    const k = `${geo}|${ent}`;
    const c = cobertura[k] || new Map();
    const faltam = [];
    for (let i = 0; i < (variacoes ?? 0); i++) if (!c.has(i)) faltam.push(i);
    if (faltam.length) erros.push(`${k}: nenhuma parte cobre as variações ${faltam.join(', ')}`);
    for (const i of c.keys()) if (variacoes !== null && i >= variacoes) erros.push(`${k}: a parte ${c.get(i)} cobre a variação ${i} (só há ${variacoes})`);
  }
}
const juntar = (geo) => ({
  variacoes,
  medidas: ENTRADAS.flatMap((ent) => (medidas[`${geo}|${ent}`] || []).sort((x, y) => x.de - y.de).flatMap((x) => x.medidas)),
});
const junto = {
  formato: 'prova-web-grelha-junta/1',
  partes: partes.sort((x, y) => GEOS.indexOf(x.geo) - GEOS.indexOf(y.geo) || ENTRADAS.indexOf(x.entrada) - ENTRADAS.indexOf(y.entrada) || x.de - y.de),
  erros,
  resultados: { mestre: { grelha: juntar('retrato'), paisagem: { grelha: juntar('paisagem') } } },
};
mkdirSync(path.resolve(a.saida), { recursive: true });
writeFileSync(path.join(path.resolve(a.saida), 'prova-web.json'), JSON.stringify(junto, null, 1) + '\n');
for (const p of junto.partes) console.log(`parte ${p.geo}, ${p.entrada}, ${p.de}-${p.ate}: ${p.medidas} medidas (${p.relatorio})`);
console.log(`${relatorios.length} relatórios, ${partes.length} partes`);
if (erros.length) {
  console.error('FALHA: ' + erros.join(' | '));
  process.exit(1);
}
console.log('partes juntas: cobrem as variações 0..' + (variacoes - 1) + ' em cada geometria e entrada, uma vez cada');
