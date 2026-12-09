// VC13 — D-AUD-15 (Plano 2, F1 ponto 6): a distribuição das faces do d20 do ataque, TODAS as sementes pelo caminho real.
//
//   node provas/vc13-dados/dados-vc13.mjs --motor=<motores.mjs> [--n=200000] [--saida=provas/vc13-dados]
//
// Diferença para provas/ordem-plano-2-f1/ferramentas/dados-justos.mjs: lá só as 6 sementes da auditoria passavam pela
// sala; a distribuição chamava o Vlab.resolverAtaque directamente. Aqui CADA uma das N sementes de cada série faz:
//   montarMesa (criarSala do servidor, motor real, fichas de teste) → entrar → iniciarCombate → ROOM_INTENT atacar
//   (heroína, chicote, contra o orc) → sala → Vlab.resolverAtaque → evento `ataque` no journal da sala.
// A face contada é a do evento `ataque` LIDO DO JOURNAL (sala.depuracao.eventos(): soMestre.faces[0]) — o registo.
// «A sequência registada é igual à simulada»: para cada ataque confere-se, sem o motor, que
//   soMestre.semente = a semente dada à sala, dados.faces = soMestre.faces, o recibo traz a face, e
//   face registada = 1 + ⌊mulberry32(semente)()·20⌋ (a simulação: algoritmo público, vlab-completo.js:691-699).
// Séries: (P) sementes do gerador do servidor de produção (rngNode, crypto.getRandomValues — o que a sala usa quando
// arranca pelo servidor-ws.js); (R) sementes 1..N (repetível). Mais as 6 sementes do journal da auditoria.
// Critério (PLANO-2-FECHO-DO-JOGO.md, F1): cada face em 5 % ± 0,06 pp; registo = simulação.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { gzipSync } from 'node:zlib';
import { pathToFileURL, fileURLToPath } from 'node:url';
import path from 'node:path';

const AQUI = path.dirname(fileURLToPath(import.meta.url));
const RAIZ = path.resolve(AQUI, '../..');
const SERVIDOR = path.join(RAIZ, 'rascunhos/servidor');
const { montarMesa, exigirAplicada } = await import(pathToFileURL(path.join(SERVIDOR, 'testes/ajudantes.mjs')).href);
const { rngNode } = await import(pathToFileURL(path.join(SERVIDOR, 'adaptadores/node/servidor-ws.js')).href);

const args = Object.fromEntries(process.argv.slice(2).map((a) => { const m = /^--([^=]+)=(.*)$/.exec(a); return m ? [m[1], m[2]] : [a, true]; }));
if (!args.motor) { console.error('uso: dados-vc13.mjs --motor=<motores.mjs> [--n=200000] [--saida=…]'); process.exit(2); }
const N = Number(args.n ?? 200000);
const FACES = 20;
const BARRA_PP = 0.06;
const linhas = [];
const dizer = (s = '') => { linhas.push(s); console.log(s); };

const mod = await import(pathToFileURL(path.resolve(args.motor)).href);
const motor = { Dmg: mod.Dmg, Vlab: mod.Vlab, MOTOR_SHA256: mod.MOTOR_SHA256, DMG_VERSAO: 'real', LEVELUP_SHA: null };
const shaMjs = createHash('sha256').update(readFileSync(path.resolve(args.motor))).digest('hex');
const shaSala = createHash('sha256').update(readFileSync(path.join(SERVIDOR, 'nucleo/sala.js'))).digest('hex');

// A simulação (independente do motor e da sala).
function mulberry32(seed) {
  let a = seed >>> 0;
  return function () {
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const faceSimulada = (s) => 1 + Math.floor(mulberry32(s)() * FACES);

/** Um ataque pela sala inteira com a semente `semente`; devolve o evento `ataque` do journal. */
function atacar(semente) {
  const m = montarMesa({ motor, rngSemente: () => semente });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 3 }]]);
  const orc = m.clientes.heroina.idPorNome('Orc');
  exigirAplicada(m.intencao('heroina', { tipo: 'atacar', alvoId: orc, arma: 'chicote-teste' }), 'ataque');
  const evs = m.sala.depuracao.eventos().filter((e) => e.tipo === 'ataque');
  if (evs.length !== 1) throw new Error(`semente ${semente}: ${evs.length} eventos ataque no journal`);
  return evs[0];
}

/** Confere o evento registado contra a simulação; devolve a face ou lança. */
function conferir(ev, semente) {
  const sm = ev.soMestre;
  const f = sm?.faces?.[0];
  const problemas = [];
  if (sm?.semente !== semente) problemas.push(`semente registada ${sm?.semente}`);
  if (!Number.isInteger(f) || f < 1 || f > FACES) problemas.push(`face ${f}`);
  if (JSON.stringify(ev.dados?.faces) !== JSON.stringify(sm?.faces)) problemas.push('faces públicas ≠ soMestre');
  if (typeof sm?.recibo !== 'string' || !sm.recibo.includes(`[${f}]`)) problemas.push('recibo sem a face');
  if (f !== faceSimulada(semente)) problemas.push(`registada ${f} ≠ simulada ${faceSimulada(semente)}`);
  return { f, problemas };
}

function pQuiQuadrado(x, k) {
  const a = k / 2, z = x / 2;
  const lnGama = (v) => {
    const g = 7, c = [0.99999999999980993, 676.5203681218851, -1259.1392167224028, 771.32342877765313, -176.61502916214059,
      12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7];
    if (v < 0.5) return Math.log(Math.PI / Math.sin(Math.PI * v)) - lnGama(1 - v);
    v -= 1; let s = c[0]; for (let i = 1; i < g + 2; i++) s += c[i] / (v + i);
    const t = v + g + 0.5; return 0.5 * Math.log(2 * Math.PI) + (v + 0.5) * Math.log(t) - t + Math.log(s);
  };
  if (z < a + 1) {
    let soma = 1 / a, termo = soma;
    for (let n = 1; n < 1000; n++) { termo *= z / (a + n); soma += termo; if (termo < soma * 1e-15) break; }
    return 1 - soma * Math.exp(-z + a * Math.log(z) - lnGama(a));
  }
  let b = z + 1 - a, c = 1e300, d = 1 / b, h = d;
  for (let i = 1; i < 1000; i++) {
    const an = -i * (i - a); b += 2; d = an * d + b; if (Math.abs(d) < 1e-300) d = 1e-300;
    c = b + an / c; if (Math.abs(c) < 1e-300) c = 1e-300; d = 1 / d; const del = d * c; h *= del; if (Math.abs(del - 1) < 1e-15) break;
  }
  return h * Math.exp(-z + a * Math.log(z) - lnGama(a));
}

function serie(chave, nome, proxSemente) {
  const cont = new Array(FACES + 1).fill(0);
  const pares = new Array((FACES + 1) * (FACES + 1)).fill(0);
  const seq = ['indice,semente,face_registada,face_simulada'];
  const divergencias = [];
  let anterior = 0;
  const t0 = Date.now();
  for (let i = 0; i < N; i++) {
    const s = proxSemente(i) >>> 0;
    const ev = atacar(s);
    const { f, problemas } = conferir(ev, s);
    if (problemas.length) { divergencias.push({ i, semente: s, problemas }); if (divergencias.length > 50) throw new Error('demasiadas divergências'); }
    seq.push(`${i + 1},${s},${f},${faceSimulada(s)}`);
    if (Number.isInteger(f) && f >= 1 && f <= FACES) {
      cont[f]++;
      if (anterior) pares[anterior * (FACES + 1) + f]++;
      anterior = f;
    }
    if ((i + 1) % 20000 === 0) console.error(`  ${chave}: ${i + 1}/${N} (${Math.round((Date.now() - t0) / 1000)} s)`);
  }
  const ms = Date.now() - t0;
  const validas = cont.reduce((a, b) => a + b, 0);
  const esperado = validas / FACES;
  let qui = 0, pior = 0;
  const faces = [];
  for (let k = 1; k <= FACES; k++) {
    const pct = (100 * cont[k]) / validas;
    const desvio = pct - 100 / FACES;
    pior = Math.max(pior, Math.abs(desvio));
    qui += (cont[k] - esperado) ** 2 / esperado;
    faces.push({ face: k, n: cont[k], pct, desvio, dentro: Math.abs(desvio) <= BARRA_PP });
  }
  let quiPares = 0;
  const espPar = (validas - 1) / (FACES * FACES);
  for (let a = 1; a <= FACES; a++) for (let b = 1; b <= FACES; b++) quiPares += (pares[a * (FACES + 1) + b] - espPar) ** 2 / espPar;
  const textoSeq = seq.join('\n') + '\n';
  return {
    chave, nome, n: validas, ms, faces, pior, qui, pQui: pQuiQuadrado(qui, FACES - 1), quiPares, pPares: pQuiQuadrado(quiPares, FACES * FACES - 1),
    divergencias, textoSeq, shaSeq: createHash('sha256').update(textoSeq).digest('hex'),
  };
}

dizer('# VC13 — D-AUD-15: as faces do d20 do ataque, cada semente pela sala inteira');
dizer('');
dizer(`- motor: VLAB oficial SHA-256 \`${mod.MOTOR_SHA256}\` (o motores.mjs embrulhado: \`${shaMjs}\`)`);
dizer(`- sala.js SHA-256 \`${shaSala}\``);
dizer(`- node ${process.version} · ${process.platform} · início ${new Date().toISOString()}`);
dizer(`- N = ${N} sementes por série; barra ±${BARRA_PP} pp em torno de 5 %`);

// ---------------------------------------------------------------- as 6 sementes da auditoria
const reg = JSON.parse(readFileSync(path.join(RAIZ, 'provas/ordem-plano-2-f1/dados/registados-auditoria.json'), 'utf8')).registados;
dizer('');
dizer('## (A) As 6 sementes do journal da auditoria, pela sala inteira');
dizer('');
dizer('| seq | semente | faces no journal da auditoria | faces no journal desta corrida | recibo igual | simulada (mulberry32) |');
dizer('|---|---|---|---|---|---|');
let iguaisAud = 0;
for (const r of reg) {
  const ev = atacar(r.semente);
  const f = ev.soMestre.faces;
  const ok = JSON.stringify(f) === JSON.stringify(r.faces) && ev.soMestre.recibo === r.recibo && f[0] === faceSimulada(r.semente);
  if (ok) iguaisAud++;
  dizer(`| ${r.seq} | ${r.semente} | ${JSON.stringify(r.faces)} | ${JSON.stringify(f)} | ${ev.soMestre.recibo === r.recibo ? 'sim' : 'NÃO'} | ${faceSimulada(r.semente)} |`);
}
dizer('');
dizer(`**Auditoria: ${iguaisAud}/${reg.length} iguais** (faces e recibo do journal da auditoria = desta corrida = simulação).`);

// ---------------------------------------------------------------- as duas séries
const csprng = rngNode();
const series = [
  serie('P', 'sementes do CSPRNG do servidor (rngNode)', () => csprng()),
  serie('R', 'sementes 1..N (repetível)', (i) => i + 1),
];
dizer('');
dizer(`## (B) Distribuição das faces, N = ${N} ataques por série, cada um pela sala inteira`);
dizer('');
dizer('| face | ' + series.map((s) => `${s.chave}: n · % · desvio (pp) · barra`).join(' | ') + ' |');
dizer('|---|' + series.map(() => '---').join('|') + '|');
for (let k = 0; k < FACES; k++) {
  dizer(`| ${k + 1} | ` + series.map((s) => { const f = s.faces[k]; return `${f.n} · ${f.pct.toFixed(3)} % · ${f.desvio >= 0 ? '+' : ''}${f.desvio.toFixed(3)} · ${f.dentro ? 'dentro' : '**FORA**'}`; }).join(' | ') + ' |');
}
dizer('');
const sigma = Math.sqrt(0.05 * 0.95 / N) * 100;
for (const s of series) {
  dizer(`- **${s.chave} — ${s.nome}:** ${s.n} ataques em ${(s.ms / 1000).toFixed(0)} s. Faces entre ${Math.min(...s.faces.map((f) => f.pct)).toFixed(3)} % e ` +
    `${Math.max(...s.faces.map((f) => f.pct)).toFixed(3)} %; maior desvio **${s.pior.toFixed(3)} pp** ` +
    `(${s.faces.filter((f) => !f.dentro).length} faces fora da barra). χ² = ${s.qui.toFixed(2)} (19 g.l.), p = ${s.pQui.toFixed(3)}. ` +
    `Pares seguidos: χ² = ${s.quiPares.toFixed(1)} (399 g.l.), p = ${s.pPares.toFixed(3)}. ` +
    `Registo ≠ simulação: **${s.divergencias.length}** de ${N}. Sequência: \`seq-${s.chave}.csv.gz\` (SHA-256 do CSV: \`${s.shaSeq}\`).`);
}
dizer(`- σ esperado por face com N = ${N}: ${sigma.toFixed(4)} pp; a barra ±${BARRA_PP} pp = ${(BARRA_PP / sigma).toFixed(2)} σ.`);
dizer(`- fim ${new Date().toISOString()}`);

const dentro = series.every((s) => s.pior <= BARRA_PP);
const registoIgual = series.every((s) => s.divergencias.length === 0) && iguaisAud === reg.length;
dizer('');
dizer(`**Barra por face: ${dentro ? 'TODAS as faces dentro, nas duas séries' : 'há faces FORA (ver tabela)'} · Registo = simulação: ${registoIgual ? 'SIM, em todos os ataques' : 'NÃO (ver divergências)'}.**`);

if (args.saida) {
  const dir = path.resolve(args.saida);
  mkdirSync(dir, { recursive: true });
  writeFileSync(path.join(dir, 'relatorio.md'), linhas.join('\n') + '\n');
  for (const s of series) writeFileSync(path.join(dir, `seq-${s.chave}.csv.gz`), gzipSync(s.textoSeq, { level: 9 }));
  writeFileSync(path.join(dir, 'resultado.json'), JSON.stringify({
    motorSha: mod.MOTOR_SHA256, motorMjsSha: shaMjs, salaSha: shaSala, node: process.version, n: N, barraPP: BARRA_PP,
    auditoria: { iguais: iguaisAud, total: reg.length },
    series: series.map(({ textoSeq, ...s }) => s), dentro, registoIgual,
  }, null, 2) + '\n');
}
process.exit(dentro && registoIgual ? 0 : 1);
