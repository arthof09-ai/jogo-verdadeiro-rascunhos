// FU-3: a linha «FALHA:» do passo do CI tem as mesmas cadeias que r.falhas (uma por falha, iguais). uso: node contar-falha.js <prova-web.json> <saída do passo>
const fs = require("fs");
const r = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const l = fs.readFileSync(process.argv[3], "utf8").split(/\r?\n/).find((x) => x.startsWith("FALHA:"));
const cad = l ? l.slice(7).split(" | ") : [];
const iguais = cad.length === r.falhas.length && cad.every((c, i) => c === r.falhas[i]);
console.log(`falhas no relatório ${r.falhas.length}; cadeias na FALHA: ${cad.length}; iguais uma a uma: ${iguais}`);
process.exit(iguais ? 0 : 1);
