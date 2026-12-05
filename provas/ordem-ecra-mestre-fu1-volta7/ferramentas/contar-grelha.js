// uso: node contar-grelha.js <prova-web.json>... — conta por programa as medidas da grelha (retrato + paisagem) e quantas assentes
const fs = require('fs');
for (const f of process.argv.slice(2)) {
  const m = JSON.parse(fs.readFileSync(f, 'utf8')).resultados.mestre;
  const ms = [...((m.grelha || {}).medidas || []), ...(((m.paisagem || {}).grelha || {}).medidas || [])];
  console.log(`${f}: ${ms.length} medidas, ${ms.filter((x) => x.assente === 'sim').length} assentes`);
}
