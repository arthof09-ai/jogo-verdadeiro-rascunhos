// uso: node porta-resumo.js <corrida>... — a porta de cada corrida (relatório prova-web.json + o txt da consola)
const fs = require('fs');
for (const n of process.argv.slice(2)) {
  const d = `prova-web-${n}`;
  if (!fs.existsSync(`${d}/prova-web.json`)) { console.log(`${n}\tSEM prova-web.json`); continue; }
  const j = JSON.parse(fs.readFileSync(`${d}/prova-web.json`, 'utf8'));
  const r = j.resultados, p = r.porta || {}, pp = r.portaPronta || {};
  const txt = fs.readFileSync(`${d}.txt`, 'utf8');
  const cab = txt.split('\n')[0];
  const ok = /^PROVA WEB OK/m.test(txt), exit = (/^exit=(\d+)/m.exec(txt) || [])[1];
  const linhaPorta = txt.split('\n').find((l) => /a porta HTML saiu da frente \(o toque/.test(l)) || '';
  const falhas = j.falhas ?? r.falhas;
  const pctxt = fs.existsSync(`passo-ci-${n}.txt`) ? fs.readFileSync(`passo-ci-${n}.txt`, 'utf8') : '';
  const fm = (/falhas do Mestre: (\[.*\])/.exec(pctxt) || [])[1];
  const pc = fs.existsSync(`passo-ci-${n}.txt`) ? fs.readFileSync(`passo-ci-${n}.txt`, 'utf8').trim().split('\n').pop() : '-';
  console.log([n, cab.slice(2, 21), ok ? 'OK' : 'FALHA', `exit=${exit}`, `porta ${linhaPorta.trim().slice(0, 5).trim() === 'ok' ? 'PASSOU' : 'FALHOU'}`,
    `assente=${p.assente} escondida=${p.escondidaS}s esperou=${p.esperouS}s`,
    `pronta: ${Object.entries(pp).map(([k, v]) => `${k}=${v.pronta ? v.esperouS + 's' : 'NAO'}`).join(', ')}`,
    `Mestre=${fm ?? '?'}`, `passo-ci ${pc}`].join('\t'));
}
