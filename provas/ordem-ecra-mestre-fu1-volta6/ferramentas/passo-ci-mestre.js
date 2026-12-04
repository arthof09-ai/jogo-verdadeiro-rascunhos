
            const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
            const m = r.resultados && r.resultados.mestre;
            // FU-1 VOLTA 6 (03/12/2026, FU-3): a linha «FALHA:» lista EXACTAMENTE as falhas do relatório (prova-web.json),
            // uma cadeia por falha, sem reformular. O que este passo confere por si (fail-closed: o relatório sem campos, um
            // estado que a prova não chumbou) vai para `conf`; dele só se mostra, numa linha à parte, o que o relatório não
            // diz já sobre o MESMO estado (na volta 5, a l1 dava 8 cadeias para 5 falhas: as 4 do Mestre repetidas por
            // outras palavras). Sai com 1 se há falhas do Mestre no relatório ou se a conferência acha o que ele não diz.
            const doRelatorio = r.falhas || [];
            const doMestre = doRelatorio.filter((f) => f.startsWith("Mestre"));
            console.log("falhas do Mestre:", JSON.stringify(doMestre));
            const conf = [];
            if (!m) conf.push("sem a entrada do Mestre no relatório");
            else {
              if (!/fase=combate/.test(m.vista || "")) conf.push("o ecrã do Mestre não recebeu a vista do combate");
              // ORDEM PAISAGEM (29/11/2026): a mesma conferência nas DUAS geometrias — retrato (360×640) e paisagem
              // (640×360, o celular deitado). Sem a paisagem no relatório, chumba (fail-closed como o resto).
              // O critério de cada estado medido: fora 0, nenhum nome sobre caixas, glifos, caixa da ordem, nenhum nome
              // fora da vista sem indicador, letra/toque; FU-1 VOLTA 3 (F5/R5): as contas dos nomes fecham sobre o total
              // em TODOS os estados (à vista + escondidos + fora da câmara = total), e (F2) o indicador não cobre controlos.
              // FU-1 VOLTA 4 (30/11/2026): (follow-up 3) a medida de cada estado tem de ser a do ecrã ASSENTE; (D-col,
              // follow-up 1) cada nome à vista colado à sua figura — menos na cedência declarada (os 2 estados de cartão em
              // retrato, tabuleiro de 159 px CSS, e a pinça feita lá), onde cada descolado vem com o desvio medido; as contas
              // fecham sempre.
              const CEDENCIA_COLADOS = ["retrato: «Escolher outra» aberto", "retrato: cartão de desgraça", "retrato: pinça com o cartão de desgraça"];
              // FU-1 VOLTA 5 (30/11/2026): (FU-1) a câmara livre COM nomes à vista (entrar com as abas escondidas, o estado
              // da foto 08d) — paisagem: ≥ 2 à vista, todos colados; retrato: ≥ 2 à vista, ≥ 1 colado, cada descolado só a
              // descer (dx = 0, dy > 0: para baixo da fila «1× 2× 4×», a cedência). (FU-2) cada descolado e cada escondido
              // com o id da sua figura, sem repetir, e cada id é de uma figura da mesa (`figuras` do relatório).
              const LIVRE_COM_NOMES = { paisagem: { vistosMin: 2, coladosMin: 2, soParaBaixo: false }, retrato: { vistosMin: 2, coladosMin: 1, soParaBaixo: true } };
              const ONDE_LIVRE = "câmara livre (abas escondidas)";
              // FU-1 VOLTA 6 (03/12/2026): em retrato, a seguir à 08d, o olhar arrastado (20,−20) — a grelha de
              // enquadramentos achou-o: 2 de 3 à vista, todos colados. Critério da paisagem: ≥ 2 à vista, todos colados.
              const ONDE_OLHAR = "câmara livre (abas escondidas), olhar arrastado (20,-20)";
              const LIVRE_OLHAR = { vistosMin: 2, coladosMin: 2, soParaBaixo: false };
              const daMesa = m && m.figuras;
              if (m && !(daMesa && Object.keys(daMesa).length >= 3)) conf.push("sem os ids das figuras da mesa no relatório (figuras)");
              const confereNomes = (g, o, e, onde) => {
                if (e.assente !== "sim") conf.push(g + ", " + o + ": a medida não é a do ecrã assente (assente=" + e.assente + ")");
                const v = e.vistos || [], c = e.colados || [], d = e.descolados, ei = e.escondidosIds, ci = e.coladosIds;
                const livre = onde === ONDE_LIVRE ? LIVRE_COM_NOMES[g] : (onde === ONDE_OLHAR && g === "retrato") ? LIVRE_OLHAR : null;
                if (!Array.isArray(d)) conf.push(g + ", " + o + ": sem descolados na consola");
                else {
                  if (!(c[0] + d.length === v[0] && d.every((x) => Number.isFinite(x.dx) && Number.isFinite(x.dy)))) conf.push(g + ", " + o + ": nomes à vista sem conta de colados/descolados " + JSON.stringify([c, d.length, v]));
                  if (!CEDENCIA_COLADOS.includes(onde) && !(livre && livre.soParaBaixo) && c[0] !== v[0]) conf.push(g + ", " + o + ": nomes descolados das figuras " + JSON.stringify(d));
                  if (livre && livre.soParaBaixo && !d.every((x) => x.dx === 0 && x.dy > 0)) conf.push(g + ", " + o + ": descolado que não só desce " + JSON.stringify(d));
                }
                if (livre && !(v[0] >= livre.vistosMin && c[0] >= livre.coladosMin)) conf.push(g + ", " + o + ": câmara livre com " + v[0] + " nomes à vista e " + c[0] + " colados (mínimos " + livre.vistosMin + " e " + livre.coladosMin + ")");
                // FU-1 VOLTA 6 (FU-2): cada COLADO também com o id da figura (`colados_id`), um por colado.
                if (!Array.isArray(ci)) conf.push(g + ", " + o + ": sem os colados com id na consola");
                else if (ci.length !== c[0]) conf.push(g + ", " + o + ": " + ci.length + " colados com id para " + c[0] + " colados");
                if (!Array.isArray(ei)) conf.push(g + ", " + o + ": sem os escondidos com id na consola");
                else {
                  const ids = [...(Array.isArray(ci) ? ci : []), ...(Array.isArray(d) ? d : []), ...ei].map((x) => x.id);
                  if (!(ei.length === e.escondidos && ids.every((x) => typeof x === "string" && x !== "" && daMesa && x in daMesa) && new Set(ids).size === ids.length)) conf.push(g + ", " + o + ": colados/descolados/escondidos sem o id da figura " + JSON.stringify([ids, e.escondidos]));
                }
              };
              const confereEstado = (g, o, e) => {
                confereNomes(g, o, e, e.onde);
                if (!(e.foraCss === 0)) conf.push(g + ", " + o + ": fora " + e.foraCss);
                if (!(e.nomesSobreCaixas === 0)) conf.push(g + ", " + o + ": nomes sobre caixas " + e.nomesSobreCaixas);
                if (!(e.glifos === 0)) conf.push(g + ", " + o + ": glifos em falta " + e.glifos);
                if (!(e.textosSobCaixa === 0)) conf.push(g + ", " + o + ": textos debaixo da caixa " + e.textosSobCaixa);
                if (!Number.isFinite(e.foraNomes)) conf.push(g + ", " + o + ": sem nomes_fora na consola");
                else if (!(e.escondidos + e.foraNomes === 0 || e.aviso === "sim")) conf.push(g + ", " + o + ": nomes fora da vista sem indicador");
                if (!(e.textoMinCss >= 13 && e.toqueMinCss >= 44)) conf.push(g + ", " + o + ": letra/toque " + e.textoMinCss + "/" + e.toqueMinCss);
                const v = e.vistos || [];
                if (!(v[1] > 0 && v[0] + e.escondidos + e.foraNomes === v[1] && e.colados && e.colados[1] === v[1])) conf.push(g + ", " + o + ": as contas dos nomes não fecham sobre o total " + JSON.stringify([v, e.escondidos, e.foraNomes]));
                if (e.avisoSobre !== "nenhum") conf.push(g + ", " + o + ": o indicador dos nomes cobre um controlo (" + e.avisoSobre + ")");
                // PAISAGEM VOLTA 2 (F1): e o SÍTIO dele, à vista ou não (sem o campo, chumba)
                if (e.avisoSitioSobre !== "nenhum") conf.push(g + ", " + o + ": o sítio do indicador dos nomes cobre um controlo (" + e.avisoSitioSobre + ")");
              };
              const confere = (g, x, retrato) => {
                if (!x) { conf.push(g + ": sem a medida no relatório"); return; }
                if (!(x.textoMinCss >= 13)) conf.push(g + ": letra " + x.textoMinCss + " px CSS < 13");
                if (!(x.toqueMinCss >= 44)) conf.push(g + ": toque " + x.toqueMinCss + " px CSS < 44");
                // retrato: a folha ≥ 95 % de 360 px CSS é o critério declarado (como no teste sem cabeça); paisagem: a
                // folha à direita, a toda a altura, e o tabuleiro com ≥ 30 % de 640
                const f = x.folha || [];
                if (retrato && !(f[2] >= 342)) conf.push(g + ": folha " + JSON.stringify(f) + " sem a largura do ecrã");
                if (!retrato && !(f[1] === 0 && f[3] >= 359 && f[0] + f[2] >= 639 && f[0] >= 192)) conf.push(g + ": folha " + JSON.stringify(f) + " não está à direita a toda a altura");
                // FU-2: o fora mede os glifos (texto que passa da borda ou do contentor, nomes 3D incluídos).
                // R4 (FU-1 volta 2): 0,0 exactos (a 1.ª volta tolerava 0,5 sem o declarar)
                if (!(x.foraCss === 0)) conf.push(g + ": texto fora da borda: " + x.foraCss + " px CSS");
                // FU-1 volta 2: nenhum nome sobre uma caixa E o denominador é o TOTAL de nomes da cena — todos à vista
                // e colados às figuras ao entrar (nunca só «> 0»: um nome à vista bastava para a 1.ª volta passar)
                if (!(x.nomesSobreCaixas === 0)) conf.push(g + ": nomes 3D sobre caixas: " + x.nomesSobreCaixas);
                if (!(x.nTotal > 0 && x.nNomes === x.nTotal)) conf.push(g + ": nomes à vista " + x.nNomes + " de " + x.nTotal);
                if (!(x.colados && x.colados[0] === x.nTotal)) conf.push(g + ": nomes colados " + JSON.stringify(x.colados) + " de " + x.nTotal);
                confereNomes(g, "ao entrar", x, "ao entrar");
                if (!(x.escondidos === 0)) conf.push(g + ": nomes escondidos: " + x.escondidos);
                if (x.avisoSobre !== "nenhum") conf.push(g + ": o indicador dos nomes cobre um controlo (" + x.avisoSobre + ")");
                if (x.avisoSitioSobre !== "nenhum") conf.push(g + ": o sítio do indicador dos nomes cobre um controlo (" + x.avisoSitioSobre + ")");
                // R3: nenhuma letra sem glifo na letra do jogo
                if (!(x.glifos === 0)) conf.push(g + ": glifos em falta: " + x.glifos);
                // ORDEM PAISAGEM: a caixa da ordem não tapa nenhum texto da folha
                if (!(x.textosSobCaixa === 0)) conf.push(g + ": textos debaixo da caixa da ordem: " + x.textosSobCaixa);
                // FU-2: a fila da aba Mesa (o «Procurar») medida com a aba à vista
                if (!x.mesa) conf.push(g + ": sem a medida da aba Mesa");
                else if (!(x.mesa.foraCss === 0)) conf.push(g + ": aba Mesa: texto fora " + x.mesa.foraCss + " px CSS");
                // R5 (FU-1 volta 2): todas as abas e estados que o navegador alcança (6 abas, abas escondidas, voltar,
                // câmara livre, voltar), cada um com fora 0, sem nomes sobre caixas, sem glifos em falta e sem nomes
                // escondidos em silêncio; nas abas escondidas, todos os nomes à vista
                const precisos = ["aba Agir", "aba Mesa", "aba Ambiente", "aba Registo", "aba Sala", "aba Figuras", "abas escondidas (câmara do jogo)", ONDE_LIVRE, ...(retrato ? [ONDE_OLHAR] : []), "de volta às abas escondidas", "abas visíveis outra vez", "câmara livre", "de volta à câmara do jogo"];
                const est = x.estados || [];
                for (const o of precisos) if (!est.find((y) => y.onde === o)) conf.push(g + ": sem a medida de «" + o + "»");
                // FU-1 VOLTA 3 (F5/R5): o critério em TODOS os estados medidos (não só nos de cima), com os totais
                for (const e of est) confereEstado(g, e.onde, e);
                const esc = est.find((y) => y.onde === "abas escondidas (câmara do jogo)");
                if (esc && !(esc.vistos && esc.vistos[0] === esc.vistos[1] && esc.vistos[1] > 0)) conf.push(g + ", abas escondidas: nomes à vista " + JSON.stringify(esc.vistos));
                console.log(g + ": letra " + x.textoMinCss + " / toque " + x.toqueMinCss + " px CSS, folha " + JSON.stringify(f) + ", " + est.length + " estados medidos");
                // FU-1 VOLTA 5: quantos nomes à vista e colados em cada estado (o «colados = à vista» com 0 à vista não prova nada)
                console.log(g + ": à vista/colados por estado — ao entrar " + (x.vistos || []).join("/") + " " + (x.colados || [])[0] + "; " + est.map((y) => y.onde + " " + (y.vistos || []).join("/") + " " + (y.colados || [])[0] + (y.descolados && y.descolados.length ? " desc " + JSON.stringify(y.descolados) : "") + (y.coladosIds && y.coladosIds.length ? " col " + y.coladosIds.map((z) => z.nome + "[" + z.id + "]").join(",") : "")).join("; "));
              };
              confere("retrato", m, true);
              confere("paisagem", m.paisagem, false);
              // FU-1 VOLTA 3 (F5/R5): os cartões e o «Escolher outra» dentro da guarda web (pelo caminho de verdade da
              // mesa: dados físicos → cartão de dados → falha crítica → cartão de desgraça → «Escolher outra»), em
              // paisagem e de volta ao retrato. Fail-closed: sem estes 6 estados no relatório, chumba.
              const c = m.cartoes || {};
              const ce = c.estados || [];
              const comCartao = { "cartão de dados": "dados", "cartão de desgraça": "desgraca", "«Escolher outra» aberto": "desgraca",
                "retrato: «Escolher outra» aberto": "desgraca", "retrato: cartão de desgraça": "desgraca", "com o Lobo posto (sem cartão)": "nenhum",
                // FU-1 VOLTA 4 (D-pinca): a pinça (afastar e aproximar, sem levantar os dedos), o último gesto da guarda
                "retrato: pinça com o cartão de desgraça": "desgraca" };
              for (const [o, tipo] of Object.entries(comCartao)) {
                const e = ce.find((y) => y.onde === o);
                if (!e) { conf.push("cartões: sem a medida de «" + o + "»"); continue; }
                if (e.cartao !== tipo) conf.push("cartões, " + o + ": cartão " + e.cartao + " (esperado " + tipo + ")");
                if (/Escolher/.test(o) && e.escolha !== "aberta") conf.push("cartões, " + o + ": a lista do «Escolher outra» não está aberta");
                confereEstado(o.startsWith("retrato") ? "retrato" : "paisagem", "cartões, " + o, e);
              }
              const pin = ce.find((y) => y.onde === "retrato: pinça com o cartão de desgraça");
              if (pin && !(pin.pinca && pin.pinca.amostrasAMeio > 0)) conf.push("pinça: sem medidas a meio da pinça " + JSON.stringify(pin.pinca));
              else if (pin) console.log("pinça: " + pin.pinca.amostrasAMeio + " medidas a meio (dedos afastados), maior fora a meio " + pin.pinca.maiorForaAMeio + " px CSS, no rasto " + pin.pinca.maiorForaNoRasto + "; assente: fora " + pin.foraCss + ", colados " + JSON.stringify(pin.colados) + ", descolados " + JSON.stringify(pin.descolados));
              console.log("cartões: " + ce.length + " estados medidos (" + ce.map((y) => y.onde + " [" + y.cartao + "/" + y.escolha + "] à vista " + (y.vistos || []).join("/") + " colados " + (y.colados || [])[0] + (y.descolados && y.descolados.length ? " desc " + JSON.stringify(y.descolados) : "")).join(", ") + ")");
            }
            // FU-1 VOLTA 6 (FU-3): o estado de cada cadeia — «retrato|<onde>» — para não repetir, por outras palavras, o que
            // o relatório já chumbou nesse estado. Os nomes dos estados vêm do próprio relatório.
            const ondes = new Set(["ao entrar (câmara do jogo, abas visíveis)"]);
            for (const x of [m, m && m.paisagem]) for (const y of ((x && x.estados) || [])) ondes.add(y.onde);
            for (const y of (((m && m.cartoes) || {}).estados || [])) ondes.add(y.onde);
            const ordenados = [...ondes].sort((p1, p2) => p2.length - p1.length);
            const estadoDe = (t, geo, prefixo) => {
              if (t === geo + prefixo || t.startsWith(geo + prefixo + " ") || t.startsWith(geo + ":")) return geo + "|ao entrar (câmara do jogo, abas visíveis)";
              for (const o of ordenados) {
                for (const cab of [geo + prefixo + ", " + o + ":", geo + prefixo + ", cartões, " + o + ":"]) if (t.startsWith(cab)) return geo + "|" + o;
              }
              if (geo === "retrato" && /^cartões, /.test(t)) for (const o of ordenados) if (t.startsWith("cartões, " + o + ":")) return (o.startsWith("retrato") ? "retrato" : "paisagem") + "|" + o;
              return null;
            };
            const chave = (t, doRel) => {
              for (const geo of ["retrato", "paisagem"]) {
                const k = doRel ? (t.startsWith("Mestre em " + geo) ? estadoDe(t.slice("Mestre em ".length), geo, "") : null) : estadoDe(t, geo, "");
                if (k) return k;
              }
              return null;
            };
            const chumbados = new Set(doMestre.map((t) => chave(t, true)).filter(Boolean));
            const soDaConf = conf.filter((t) => { const k = chave(t, false); return !(k && chumbados.has(k)); });
            console.log("conferência do passo: " + conf.length + " acha(s), " + (conf.length - soDaConf.length) + " em estados que o relatório já chumbou");
            if (doMestre.length || soDaConf.length) {
              console.error("FALHA:", doRelatorio.join(" | "));
              if (soDaConf.length) console.error("CONFERÊNCIA DO PASSO — chumbos que o relatório não diz (" + soDaConf.length + "):", soDaConf.join(" | "));
              process.exit(1);
            }
            console.log("ok: o Mestre entrou pelo PIN por toque —", m.vista, "|", m.ecra);
          