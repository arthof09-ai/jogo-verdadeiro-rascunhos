
            const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
            const m = (r.resultados && r.resultados.mestre) || {};
            const erros = [];
            let n = 0;
            for (const [geo, x] of [["retrato", m], ["paisagem", m.paisagem || {}]]) {
              const g = x.grelha;
              if (!g || !Array.isArray(g.medidas)) { erros.push(geo + ": sem a grelha no relatório"); continue; }
              for (const ent of ["abas visíveis", "abas escondidas"]) {
                const ms = g.medidas.filter((y) => y.entrada === ent);
                const boas = ms.filter((y) => !y.erro && Array.isArray(y.vistos) && Array.isArray(y.descolados) && Array.isArray(y.coladosIds));
                n += boas.length;
                if (boas.length !== g.variacoes) erros.push(geo + ", " + ent + ": " + boas.length + " de " + g.variacoes + " variações medidas" + (ms.find((y) => y.erro) ? " (" + ms.find((y) => y.erro).erro + ")" : ""));
                const mv = Math.max(-1, ...boas.map((y) => y.vistos[0]));
                const tc = boas.filter((y) => y.descolados.length === 0);
                const mtc = Math.max(-1, ...tc.map((y) => y.vistos[0]));
                console.log("grelha " + geo + ", " + ent + ": " + boas.length + " variações; máximo à vista " + mv + "; máximo à vista com todos colados " + mtc + (mtc > 0 ? " (" + tc.filter((y) => y.vistos[0] === mtc).map((y) => y.variacao).join(", ") + ")" : ""));
              }
            }
            console.log("grelha: " + n + " medidas");
            if (erros.length) { console.error("FALHA:", erros.join(" | ")); process.exit(1); }
          