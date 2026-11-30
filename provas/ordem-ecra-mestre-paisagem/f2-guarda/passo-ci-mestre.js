
            const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
            const m = r.resultados && r.resultados.mestre;
            const doMestre = (r.falhas || []).filter((f) => f.startsWith("Mestre"));
            console.log("falhas do Mestre:", JSON.stringify(doMestre));
            if (!m) doMestre.push("sem a entrada do Mestre no relatório");
            else {
              if (!/fase=combate/.test(m.vista || "")) doMestre.push("o ecrã do Mestre não recebeu a vista do combate");
              // ORDEM PAISAGEM (29/11/2026): a mesma conferência nas DUAS geometrias — retrato (360×640) e paisagem
              // (640×360, o celular deitado). Sem a paisagem no relatório, chumba (fail-closed como o resto).
              const confere = (g, x, retrato) => {
                if (!x) { doMestre.push(g + ": sem a medida no relatório"); return; }
                if (!(x.textoMinCss >= 13)) doMestre.push(g + ": letra " + x.textoMinCss + " px CSS < 13");
                if (!(x.toqueMinCss >= 44)) doMestre.push(g + ": toque " + x.toqueMinCss + " px CSS < 44");
                // retrato: a folha ≥ 95 % de 360 px CSS é o critério declarado (como no teste sem cabeça); paisagem: a
                // folha à direita, a toda a altura, e o tabuleiro com ≥ 30 % de 640
                const f = x.folha || [];
                if (retrato && !(f[2] >= 342)) doMestre.push(g + ": folha " + JSON.stringify(f) + " sem a largura do ecrã");
                if (!retrato && !(f[1] === 0 && f[3] >= 359 && f[0] + f[2] >= 639 && f[0] >= 192)) doMestre.push(g + ": folha " + JSON.stringify(f) + " não está à direita a toda a altura");
                // FU-2: o fora mede os glifos (texto que passa da borda ou do contentor, nomes 3D incluídos).
                // R4 (FU-1 volta 2): 0,0 exactos (a 1.ª volta tolerava 0,5 sem o declarar)
                if (!(x.foraCss === 0)) doMestre.push(g + ": texto fora da borda: " + x.foraCss + " px CSS");
                // FU-1 volta 2: nenhum nome sobre uma caixa E o denominador é o TOTAL de nomes da cena — todos à vista
                // e colados às figuras ao entrar (nunca só «> 0»: um nome à vista bastava para a 1.ª volta passar)
                if (!(x.nomesSobreCaixas === 0)) doMestre.push(g + ": nomes 3D sobre caixas: " + x.nomesSobreCaixas);
                if (!(x.nTotal > 0 && x.nNomes === x.nTotal)) doMestre.push(g + ": nomes à vista " + x.nNomes + " de " + x.nTotal);
                if (!(x.colados && x.colados[0] === x.nTotal)) doMestre.push(g + ": nomes colados " + JSON.stringify(x.colados) + " de " + x.nTotal);
                if (!(x.escondidos === 0)) doMestre.push(g + ": nomes escondidos: " + x.escondidos);
                // R3: nenhuma letra sem glifo na letra do jogo
                if (!(x.glifos === 0)) doMestre.push(g + ": glifos em falta: " + x.glifos);
                // ORDEM PAISAGEM: a caixa da ordem não tapa nenhum texto da folha
                if (!(x.textosSobCaixa === 0)) doMestre.push(g + ": textos debaixo da caixa da ordem: " + x.textosSobCaixa);
                // FU-2: a fila da aba Mesa (o «Procurar») medida com a aba à vista
                if (!x.mesa) doMestre.push(g + ": sem a medida da aba Mesa");
                else if (!(x.mesa.foraCss === 0)) doMestre.push(g + ": aba Mesa: texto fora " + x.mesa.foraCss + " px CSS");
                // R5 (FU-1 volta 2): todas as abas e estados que o navegador alcança (6 abas, abas escondidas, voltar,
                // câmara livre, voltar), cada um com fora 0, sem nomes sobre caixas, sem glifos em falta e sem nomes
                // escondidos em silêncio; nas abas escondidas, todos os nomes à vista
                const precisos = ["aba Agir", "aba Mesa", "aba Ambiente", "aba Registo", "aba Sala", "aba Figuras", "abas escondidas (câmara do jogo)", "câmara livre"];
                const est = x.estados || [];
                for (const o of precisos) {
                  const e = est.find((y) => y.onde === o);
                  if (!e) { doMestre.push(g + ": sem a medida de «" + o + "»"); continue; }
                  if (!(e.foraCss === 0)) doMestre.push(g + ", " + o + ": fora " + e.foraCss);
                  if (!(e.nomesSobreCaixas === 0)) doMestre.push(g + ", " + o + ": nomes sobre caixas " + e.nomesSobreCaixas);
                  if (!(e.glifos === 0)) doMestre.push(g + ", " + o + ": glifos em falta " + e.glifos);
                  if (!(e.textosSobCaixa === 0)) doMestre.push(g + ", " + o + ": textos debaixo da caixa " + e.textosSobCaixa);
                  // (retoma FU-1 volta 2): os nomes das figuras fora da câmara (nomes_fora) também levam o indicador
                  if (!Number.isFinite(e.foraNomes)) doMestre.push(g + ", " + o + ": sem nomes_fora na consola");
                  else if (!(e.escondidos + e.foraNomes === 0 || e.aviso === "sim")) doMestre.push(g + ", " + o + ": nomes fora da vista sem indicador");
                  if (!(e.textoMinCss >= 13 && e.toqueMinCss >= 44)) doMestre.push(g + ", " + o + ": letra/toque " + e.textoMinCss + "/" + e.toqueMinCss);
                }
                const esc = est.find((y) => y.onde === "abas escondidas (câmara do jogo)");
                if (esc && !(esc.vistos && esc.vistos[0] === esc.vistos[1] && esc.vistos[1] > 0)) doMestre.push(g + ", abas escondidas: nomes à vista " + JSON.stringify(esc.vistos));
                console.log(g + ": letra " + x.textoMinCss + " / toque " + x.toqueMinCss + " px CSS, folha " + JSON.stringify(f) + ", " + est.length + " estados medidos");
              };
              confere("retrato", m, true);
              confere("paisagem", m.paisagem, false);
            }
            if (doMestre.length) { console.error("FALHA:", doMestre.join(" | ")); process.exit(1); }
            console.log("ok: o Mestre entrou pelo PIN por toque —", m.vista, "|", m.ecra);
          