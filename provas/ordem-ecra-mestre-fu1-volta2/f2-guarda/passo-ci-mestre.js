// Cópia literal do script do passo «A entrada do Mestre pelo PIN por toque na prova web» de
// .github/workflows/f2-aparelhos.yml (extraída por python no commit desta ordem), para o correr no PC:
//   node passo-ci-mestre.js <prova-web.json>

            const r = JSON.parse(require("fs").readFileSync(process.argv[2], "utf8"));
            const m = r.resultados && r.resultados.mestre;
            const doMestre = (r.falhas || []).filter((f) => f.startsWith("Mestre"));
            console.log("falhas do Mestre:", JSON.stringify(doMestre));
            if (!m) doMestre.push("sem a entrada do Mestre no relatório");
            else {
              if (!/fase=combate/.test(m.vista || "")) doMestre.push("o ecrã do Mestre não recebeu a vista do combate");
              if (!(m.textoMinCss >= 13)) doMestre.push("letra " + m.textoMinCss + " px CSS < 13");
              if (!(m.toqueMinCss >= 44)) doMestre.push("toque " + m.toqueMinCss + " px CSS < 44");
              // a folha ≥ 95 % de 360 px CSS é o critério declarado (como no teste sem cabeça)
              if (!(m.folha && m.folha[2] >= 342)) doMestre.push("folha " + JSON.stringify(m.folha) + " sem a largura do ecrã");
              // FU-2: o fora mede os glifos (texto que passa da borda ou do contentor, nomes 3D incluídos).
              // R4 (FU-1 volta 2): 0,0 exactos (a 1.ª volta tolerava 0,5 sem o declarar)
              if (!(m.foraCss === 0)) doMestre.push("texto fora da borda: " + m.foraCss + " px CSS");
              // FU-1 volta 2: nenhum nome sobre uma caixa E o denominador é o TOTAL de nomes da cena — todos à vista
              // e colados às figuras ao entrar (nunca só «> 0»: um nome à vista bastava para a 1.ª volta passar)
              if (!(m.nomesSobreCaixas === 0)) doMestre.push("nomes 3D sobre caixas: " + m.nomesSobreCaixas);
              if (!(m.nTotal > 0 && m.nNomes === m.nTotal)) doMestre.push("nomes à vista " + m.nNomes + " de " + m.nTotal);
              if (!(m.colados && m.colados[0] === m.nTotal)) doMestre.push("nomes colados " + JSON.stringify(m.colados) + " de " + m.nTotal);
              if (!(m.escondidos === 0)) doMestre.push("nomes escondidos: " + m.escondidos);
              // R3: nenhuma letra sem glifo na letra do jogo
              if (!(m.glifos === 0)) doMestre.push("glifos em falta: " + m.glifos);
              // FU-2: a fila da aba Mesa (o «Procurar») medida com a aba à vista
              if (!m.mesa) doMestre.push("sem a medida da aba Mesa");
              else if (!(m.mesa.foraCss === 0)) doMestre.push("aba Mesa: texto fora " + m.mesa.foraCss + " px CSS");
              // R5 (FU-1 volta 2): todas as abas e estados que o navegador alcança (6 abas, abas escondidas, voltar,
              // câmara livre, voltar), cada um com fora 0, sem nomes sobre caixas, sem glifos em falta e sem nomes
              // escondidos em silêncio; nas abas escondidas, todos os nomes à vista
              const precisos = ["aba Agir", "aba Mesa", "aba Ambiente", "aba Registo", "aba Sala", "aba Figuras", "abas escondidas (câmara do jogo)", "câmara livre"];
              const est = m.estados || [];
              for (const o of precisos) {
                const e = est.find((x) => x.onde === o);
                if (!e) { doMestre.push("sem a medida de «" + o + "»"); continue; }
                if (!(e.foraCss === 0)) doMestre.push(o + ": fora " + e.foraCss);
                if (!(e.nomesSobreCaixas === 0)) doMestre.push(o + ": nomes sobre caixas " + e.nomesSobreCaixas);
                if (!(e.glifos === 0)) doMestre.push(o + ": glifos em falta " + e.glifos);
                // (retoma FU-1 volta 2): os nomes das figuras fora da câmara (nomes_fora) também levam o indicador
                if (!Number.isFinite(e.foraNomes)) doMestre.push(o + ": sem nomes_fora na consola");
                else if (!(e.escondidos + e.foraNomes === 0 || e.aviso === "sim")) doMestre.push(o + ": nomes fora da vista sem indicador");
                if (!(e.textoMinCss >= 13 && e.toqueMinCss >= 44)) doMestre.push(o + ": letra/toque " + e.textoMinCss + "/" + e.toqueMinCss);
              }
              const esc = est.find((x) => x.onde === "abas escondidas (câmara do jogo)");
              if (esc && !(esc.vistos && esc.vistos[0] === esc.vistos[1] && esc.vistos[1] > 0)) doMestre.push("abas escondidas: nomes à vista " + JSON.stringify(esc.vistos));
            }
            if (doMestre.length) { console.error("FALHA:", doMestre.join(" | ")); process.exit(1); }
            console.log("ok: o Mestre entrou pelo PIN por toque —", m.vista, "|", m.ecra);
