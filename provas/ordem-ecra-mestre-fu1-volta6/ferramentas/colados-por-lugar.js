// FU-1 VOLTA 6 (FU-2): por medida directa, o lugar de cada nome COLADO nos estados da câmara livre (abas escondidas),
// a partir de coladosIds e de `figuras` do relatório. uso: node colados-por-lugar.js <pasta f2-guarda> <corrida>...
const path = require("path");
for (const n of process.argv.slice(3)) {
  const r = require(path.resolve(process.argv[2], n, "prova-web.json")); const m = r.resultados.mestre; const f = m.figuras; const out = [];
  for (const [g, o] of [["retrato", m], ["paisagem", m.paisagem]]) for (const e of o.estados || [])
    if (/^câmara livre \(abas escondidas\)/.test(e.onde)) out.push(`${g}: ${e.onde} → ` + (e.coladosIds || []).map((c) => { const id = c.id || c; return `${(f[id] || {}).lugar || "?"}[${id}]`; }).join(" + "));
  console.log(n + "\n  " + out.join("\n  "));
}
