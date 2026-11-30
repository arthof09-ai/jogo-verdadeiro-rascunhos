// Ordem PLANO-2-F2 — a prova do export web num Chromium sem janela (JV0.2, JV2.1b, JV3.4 e V1.0).
//
//   node aparelhos/prova-web.mjs --estatica=<build/web> --saida=<pasta> [--medir] [--repetir-medicao] [--gpu]
//
//  1. A mesa de prova (servidor de verdade) serve o export web e o ws://…/ws na MESMA origem; o Mestre-bot abre o combate.
//  2. O Chromium abre http://127.0.0.1:<porta>/ : o export tem de dizer «pronto» na consola em ≤ 30 s.
//  3. A entrada pela porta HTML, como uma jogadora num celular (360×640, DPR 3, toque): tocar «Entrar como Jogadora»,
//     tocar no nome (tem de focar um <input>), o texto como o teclado do celular o insere, a senha, tocar «Entrar».
//     Aceite: «rede: ROOM_SNAPSHOT seq=…» na consola (o snapshot do combate chegou ao aparelho) e a porta fora da frente.
//  4. Com --medir: abre /?medir=1 e espera o JSON da V1.0 (1 minuto) na consola e no servidor (POST /medicao, 204).
//     Com --repetir-medicao, mede duas vezes e compara (±10 %). --gpu: a GPU da máquina em vez do SwiftShader (no PC).
//  5. A entrada do MESTRE pelo PIN, pelo mesmo caminho de toque (360×640, DPR 3): o ecrã do Mestre recebe a vista do
//     combate e, em retrato, tem a letra ≥ 13 px CSS, o toque ≥ 44 px CSS e a folha a toda a largura (F1/F2); depois,
//     com o celular deitado (640×360 px CSS), o mesmo critério em paisagem (ORDEM PAISAGEM, 29/11/2026).
// Capturas PNG e o relatório JSON vão para --saida. Sai com 0 se tudo passa.
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { criarServidor } from '../adaptadores/node/servidor-ws.js';
import { criarMesaProva, JOGADORAS } from './mesa-prova.mjs';
import { BotMestre } from './bots.mjs';
import { abrirNavegador } from './navegador.mjs';

const a = Object.fromEntries(process.argv.slice(2).map((x) => /^--([a-z-]+)(?:=(.*))?$/.exec(x)).filter(Boolean).map((m) => [m[1], m[2] ?? true]));
if (typeof a.estatica !== 'string' || typeof a.saida !== 'string') {
  console.error('uso: node aparelhos/prova-web.mjs --estatica=<build/web> --saida=<pasta> [--medir] [--repetir-medicao]');
  process.exit(2);
}
const saida = path.resolve(a.saida);
const medicoes = path.join(saida, 'medicoes-servidor');
mkdirSync(medicoes, { recursive: true });
const t0 = Date.now();
const log = (t) => console.log(`[${((Date.now() - t0) / 1000).toFixed(1).padStart(6)} s] ${t}`);
const PIN = '13572468';
const LIMITE_PRONTO_S = 30;

const sala = criarMesaProva({ pin: PIN });
const servidor = criarServidor({
  sala, pastaEstatica: path.resolve(a.estatica), medicoes, registo: (t) => log('[servidor] ' + t),
  urlsMesa: () => [`http://127.0.0.1:${servidor.address().port}/`],
});
await new Promise((r) => servidor.listen(0, '127.0.0.1', r));
const porta = servidor.address().port;
const origem = `http://127.0.0.1:${porta}`;
log(`mesa de prova em ${origem} (estática: o export web; ws na mesma origem)`);
const mestre = new BotMestre({ url: `ws://127.0.0.1:${porta}/ws`, pin: PIN });
await mestre.ligar();
await mestre.abrirCombate();
log('combate aberto pelo Mestre-bot');

const relatorio = { formato: 'prova-web/1', origem, resultados: {} };
const falhas = [];
const conferir = (ok, texto) => {
  console.log(`  ${ok ? 'ok   ' : 'FALHA'} ${texto}`);
  if (!ok) falhas.push(texto);
};

const nav = await abrirNavegador({ registo: log, gpu: Boolean(a.gpu) });
const p = nav.pagina;
try {
  // 2. «pronto» em ≤ 30 s.
  const tNav = Date.now();
  await p.navegar(origem + '/');
  const pronto = await p.esperarConsola(/^pronto$/, 90000);
  const sPronto = (pronto.t - tNav) / 1000;
  relatorio.resultados.prontoS = sPronto;
  conferir(sPronto <= LIMITE_PRONTO_S, `o export web disse «pronto» em ${sPronto.toFixed(1)} s (≤ ${LIMITE_PRONTO_S} s)`);
  // A arena pede a entrada e o lobby abre (o 2.º «pronto»).
  await p.esperarConsola(/^pronto$/, 20000, pronto.indice + 1);
  await new Promise((r) => setTimeout(r, 1500));
  writeFileSync(path.join(saida, 'web-01-pronto-lobby.png'), await p.captura());

  // 3. A entrada como jogadora, como num celular (ORDEM CORRECÇÃO DA ENTRADA, 27/11): ecrã 360×640 com DPR 3 e
  //    toque; a porta HTML (web/entrada) com <input> nativos; o texto entra como o teclado do celular o insere
  //    (Input.insertText, sem keydown). Antes escrevia-se pelo teclado físico do DevTools — o caminho que no
  //    celular não existe, e por isso o CI passava com a caixa morta ao toque.
  await p.enviar('Emulation.setDeviceMetricsOverride', { width: 360, height: 640, deviceScaleFactor: 3, mobile: true });
  await p.enviar('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
  await new Promise((r) => setTimeout(r, 800));
  const avaliar = async (expr) => (await p.enviar('Runtime.evaluate', { returnByValue: true, expression: expr })).result.value;
  const tocar = async (sel) => {
    const c = await avaliar(`(() => { const e = document.querySelector(${JSON.stringify(sel)}); if (!e) return null; const b = e.getBoundingClientRect(); return b.width > 0 ? [b.x + b.width / 2, b.y + b.height / 2] : null; })()`);
    if (!c) throw new Error(`a porta não mostra ${sel}`);
    await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: c[0], y: c[1] }] });
    await new Promise((r) => setTimeout(r, 60));
    await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    await new Promise((r) => setTimeout(r, 250));
  };
  const focado = () => avaliar('(() => { const e = document.activeElement; return e ? e.tagName + "#" + e.id : ""; })()');
  const j = JOGADORAS[1];
  await tocar('#ent-jogadora');
  await tocar('#ent-nome');
  const fNome = await focado();
  conferir(fNome === 'INPUT#ent-nome', `tocar no nome foca um <input> (o teclado do celular abre): ${fNome}`);
  await p.enviar('Input.insertText', { text: j.nome });
  await tocar('#ent-senha');
  await p.enviar('Input.insertText', { text: j.senha });
  const nomeEscrito = await avaliar('document.querySelector("#ent-nome").value');
  conferir(nomeEscrito === j.nome, `o nome escrito aparece no campo («${nomeEscrito}»)`);
  writeFileSync(path.join(saida, 'web-01b-porta-escrita.png'), await p.captura());
  await tocar('#ent-entrar-jogadora');
  const snap = await p.esperarConsola(/^rede: ROOM_SNAPSHOT seq=/, 30000);
  relatorio.resultados.snapshot = snap.texto;
  conferir(/fase=combate/.test(snap.texto), `a web recebeu o ROOM_SNAPSHOT do combate («${snap.texto}»)`);
  await new Promise((r) => setTimeout(r, 4000));
  writeFileSync(path.join(saida, 'web-02-arena-na-mesa.png'), await p.captura());
  const portaFora = await avaliar('!document.documentElement.classList.contains("entrada-visivel")');
  conferir(portaFora, 'na arena, a porta HTML saiu da frente (o toque é do jogo)');
  // A medição V1.0 é a de sempre: o ecrã do navegador sem a emulação do celular.
  await p.enviar('Emulation.clearDeviceMetricsOverride');
  await p.enviar('Emulation.setTouchEmulationEnabled', { enabled: false });
  const erros = p.consola.filter((c) => /SCRIPT ERROR|Parse Error|EXCEPÇÃO/.test(c.texto));
  conferir(erros.length === 0, `0 erros de script na consola (${erros.length})`);

  // 4. A medição V1.0.
  if (a.medir) {
    const vezes = a['repetir-medicao'] ? 2 : 1;
    relatorio.resultados.medicoes = [];
    for (let v = 1; v <= vezes; v++) {
      const desde = p.consola.length;
      await p.navegar(origem + '/?medir=1');
      const m = await p.esperarConsola(/^medicao-v1\.0 \{/, 150000, desde);
      const json = JSON.parse(m.texto.slice('medicao-v1.0 '.length));
      const envio = await p.esperarConsola(/^medicao-v1\.0 envio /, 20000, desde);
      relatorio.resultados.medicoes.push({ json, envio: envio.texto });
      writeFileSync(path.join(saida, `web-03-medicao-${v}.png`), await p.captura());
      const campos = ['fps_mediana', 'fps_p5', 'chamadas_mediana', 'chamadas_max', 'gpu', 'viewport', 'dpr', 'quadros'];
      conferir(campos.every((c) => c in json), `medição ${v}: o JSON traz ${campos.join(', ')}`);
      conferir(/envio 204/.test(envio.texto), `medição ${v}: chegou ao servidor sozinha («${envio.texto}»)`);
      log(`medição ${v}: FPS mediana ${json.fps_mediana}, p5 ${json.fps_p5}, chamadas ${json.chamadas_mediana}, GPU ${json.gpu_webgl ?? json.gpu}`);
    }
    const noServidor = readdirSync(medicoes).filter((f) => f.endsWith('.json'));
    conferir(noServidor.length === vezes, `o servidor gravou ${noServidor.length} medição(ões) em ${path.basename(medicoes)}/`);
    relatorio.resultados.ficheirosNoServidor = noServidor.map((f) => JSON.parse(readFileSync(path.join(medicoes, f), 'utf8')));
    if (vezes === 2) {
      const [m1, m2] = relatorio.resultados.medicoes.map((x) => x.json);
      const perto = (x, y) => Math.abs(x - y) <= 0.1 * Math.max(Math.abs(x), Math.abs(y));
      for (const c of ['fps_mediana', 'fps_p5', 'chamadas_mediana']) {
        conferir(perto(m1[c], m2[c]), `repetir dá o mesmo ±10 %: ${c} ${m1[c]} → ${m2[c]}`);
      }
    }
  }

  // 5. A entrada do MESTRE pelo PIN, como num celular em retrato (ORDEM CORRECÇÃO DO ECRÃ DO MESTRE, F2, 28/11/2026):
  //    o mesmo caminho de toque da jogadora — tocar «Entrar como Mestre», tocar no PIN (tem de focar INPUT#ent-pin),
  //    o PIN como o teclado do celular o insere, tocar «Entrar». Aceite: o ecrã do Mestre recebe a MASTER_VIEW do
  //    combate e, em retrato, mede-se a si próprio (F1): a menor letra ≥ 13 px CSS, o menor toque ≥ 44 px CSS e a
  //    folha com a largura do ecrã. Sem o armazenamento da origem (o token da jogadora entrava sozinho).
  const desdeMestre = p.consola.length;
  try {
    await p.enviar('Storage.clearDataForOrigin', { origin: origem, storageTypes: 'all' });
    await p.enviar('Emulation.setDeviceMetricsOverride', { width: 360, height: 640, deviceScaleFactor: 3, mobile: true });
    await p.enviar('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
    await p.navegar(origem + '/');
    await p.esperarConsola(/^entrada: lobby ligado/, 90000, desdeMestre);
    await new Promise((r) => setTimeout(r, 1500));
    await tocar('#ent-mestre');
    await tocar('#ent-pin');
    const fPin = await focado();
    conferir(fPin === 'INPUT#ent-pin', `Mestre: tocar no PIN foca o <input> (o teclado do celular abre): ${fPin}`);
    for (const d of PIN) await p.enviar('Input.insertText', { text: d });
    const pinLen = await avaliar('document.querySelector("#ent-pin").value.length');
    conferir(pinLen === PIN.length, `Mestre: o PIN escrito chega ao campo (${pinLen} de ${PIN.length} dígitos)`);
    writeFileSync(path.join(saida, 'web-04-mestre-pin.png'), await p.captura());
    await tocar('#ent-entrar-mestre');
    const vistaM = await p.esperarConsola(/^mestre: MASTER_VIEW /, 30000, desdeMestre);
    conferir(/fase=combate/.test(vistaM.texto), `Mestre: o ecrã do Mestre recebeu a vista do combate («${vistaM.texto}»)`);
    // FU-2 / FU-1 (28/11/2026): o `fora` mede os glifos (o texto que passa da borda ou do contentor que o corta, nomes
    // 3D incluídos) e `nomes_sobre_caixas` conta os nomes das figuras que cruzam uma caixa por cima do tabuleiro.
    // FU-1 volta 2 (29/11/2026): os nomes contam-se sobre o TOTAL da cena (`nomes_vistos=v/t`, `nomes_colados=c/t`,
    // `nomes_escondidos=n` com o indicador `aviso_nomes`), e `glifos_em_falta` conta as letras que a letra do jogo não
    // tem (R3). R4: o `fora` é 0,0 exactos (a 1.ª volta tolerava 0,5 sem o declarar).
    const ler = (texto) => {
      const n = (re) => Number((re.exec(texto) || [])[1]);
      const par = (re) => { const m = re.exec(texto) || []; return [Number(m[1]), Number(m[2])]; };
      return {
        ecra: texto, textoMinCss: n(/texto_min_css=([\d.]+)/), toqueMinCss: n(/toque_min_css=([\d.]+)/),
        folha: (/folha=\[([^\]]*)\]/.exec(texto) || [, ''])[1].split(',').map(Number), foraCss: n(/fora_css=([\d.]+)/),
        nomesSobreCaixas: n(/nomes_sobre_caixas=(\d+)/), vistos: par(/nomes_vistos=(\d+)\/(\d+)/),
        colados: par(/nomes_colados=(\d+)\/(\d+)/), escondidos: n(/nomes_escondidos=(\d+)/), foraNomes: n(/nomes_fora=(\d+)/),
        aviso: (/aviso_nomes=(\w+)/.exec(texto) || [])[1], glifos: n(/glifos_em_falta=(\d+)/),
        textosSobCaixa: n(/textos_sob_caixa=(\d+)/),
        aba: (/ aba=(\S+)/.exec(texto) || [])[1] || null, estado: (/ estado=(\S+)/.exec(texto) || [])[1] || null,
        assente: (/ assente=(\w+)/.exec(texto) || [])[1] || null,
      };
    };
    const tocarEm = async (x, y) => {
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] });
      await new Promise((r) => setTimeout(r, 60));
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    };
    const ABAS = ['Agir', 'Mesa', 'Ambiente', 'Registo', 'Sala', 'Figuras'];
    // ORDEM PAISAGEM (29/11/2026): a mesma bateria nas duas geometrias — retrato (360×640) e paisagem (640×360, o
    // celular deitado). `geo` é a palavra que o ecrã imprime («mestre: ecra retrato …» / «mestre: ecra paisagem …»);
    // `fotos` dá o nome das capturas. `esperaMs`: já não se usa (a espera é pelo ecrã assente, `assente`).
    const bateria = async (geo, desde, fotos, esperaMs) => {
      const G = geo === 'retrato' ? 'Mestre em retrato' : 'Mestre em paisagem';
      const reGeo = (resto) => new RegExp(`^mestre: ecra ${geo} ${resto}`);
      // ORDEM PAISAGEM (29/11/2026): «o ecrã assente» deixa de ser uma espera fixa (3,5 s). No SwiftShader do CI um quadro
      // pode levar segundos: o CI de a3dac82 leu «abas escondidas» a meio do reenquadramento (19,81 px fora, 2/3), e a
      // medida seguinte, 7,6 s depois, dava 3/3 e 0,00. Agora é o ECRÃ que diz quando está assente: a medida leva
      // «assente=sim» quando a câmara à vista não mexe há 10 quadros (mestre.gd `ecra_assente`). Espera-se pela última
      // medida desta geometria (e deste estado, `re`) com «assente=sim», no mínimo MIN_MS depois do toque; tecto
      // TECTO_MS (depois, lê-se a última que houver, assente ou não — fica no relatório `assente`). O critério não muda.
      const MIN_MS = 1500, TECTO_MS = 45000;
      const assente = async (desdeIdx, re) => {
        const t0 = Date.now();
        for (;;) {
          await new Promise((r) => setTimeout(r, 250));
          const linhas = p.consola.slice(desdeIdx).filter((x) => reGeo('').test(x.texto));
          const ultima = linhas.length ? linhas[linhas.length - 1].texto : '';
          const agora = Date.now();
          if (agora - t0 >= MIN_MS && re.test(ultima) && / assente=sim/.test(ultima)) return agora - t0;
          if (agora - t0 >= TECTO_MS) return agora - t0;
        }
      };
      // O critério de cada estado medido no navegador: letra ≥ 13, toque ≥ 44, fora 0,0, nenhum nome sobre uma caixa,
      // nenhuma letra sem glifo, nenhum nome escondido sem o indicador; `todos`: todos os nomes à vista e colados.
      const criterio = (onde, m, todos) => {
        conferir(m.textoMinCss >= 13 && m.toqueMinCss >= 44, `${G}, ${onde}: letra ≥ 13 e toque ≥ 44 px CSS (${m.textoMinCss} / ${m.toqueMinCss})`);
        conferir(m.foraCss === 0, `${G}, ${onde}: nenhum texto (glifos) passa da borda, do contentor ou da barra de rolar (${m.foraCss} px CSS fora)`);
        conferir(m.nomesSobreCaixas === 0, `${G}, ${onde}: nenhum nome de figura cruza uma caixa (${m.nomesSobreCaixas})`);
        conferir(m.glifos === 0, `${G}, ${onde}: todas as letras existem na letra do jogo (${m.glifos} em falta)`);
        // ORDEM PAISAGEM: a caixa da ordem (na faixa do topo da folha) não tapa nenhum texto da folha (a foto web-09 da
        // 1.ª corrida desta ordem: tapava o «Nada por decidir.» depois de rodar o celular)
        conferir(m.textosSobCaixa === 0, `${G}, ${onde}: a caixa da ordem não tapa nenhum texto da folha (${m.textosSobCaixa})`);
        // (retoma) os nomes das figuras que a câmara não apanha (`nomes_fora`) também precisam do indicador
        conferir(Number.isFinite(m.foraNomes), `${G}, ${onde}: a consola dá nomes_fora`);
        conferir(m.escondidos + m.foraNomes === 0 || m.aviso === 'sim', `${G}, ${onde}: nenhum nome fora da vista em silêncio (${m.escondidos} escondidos + ${m.foraNomes} com a figura fora da câmara, indicador ${m.aviso})`);
        if (todos) {
          conferir(m.vistos[1] > 0 && m.vistos[0] === m.vistos[1], `${G}, ${onde}: todos os nomes das figuras à vista (${m.vistos[0]} de ${m.vistos[1]})`);
          conferir(m.colados[0] === m.colados[1] && m.colados[1] === m.vistos[1], `${G}, ${onde}: todos os nomes colados às suas figuras (${m.colados[0]} de ${m.colados[1]})`);
        }
      };
      // A entrada: a 1.ª medida desta geometria e, com o ecrã assente, a última — o critério é o ecrã assente (ao rodar,
      // a câmara reenquadra as figuras); a 1.ª fica no relatório (`transitoria`).
      const primeira = await p.esperarConsola(reGeo(''), 30000, desde);
      const esperouEntrada = await assente(desde, reGeo(''));
      const daGeo = p.consola.slice(desde).filter((x) => reGeo('').test(x.texto));
      const ecra = daGeo.length ? daGeo[daGeo.length - 1] : primeira;
      const m0 = ler(ecra.texto);
      if (ecra !== primeira) m0.transitoria = primeira.texto;
      m0.esperouMs = esperouEntrada;
      const res = { ...m0, nNomes: m0.vistos[0], nTotal: m0.vistos[1], estados: [] };
      // FU-8: os limiares exactos — letra ≥ 13,00 e toque ≥ 44,00 px CSS (a consola dá 2 casas). Retrato: a folha
      // ≥ 95 % de 360 (342 px CSS) é o critério declarado. Paisagem: a folha à direita, a toda a altura (360 px CSS),
      // e o tabuleiro à esquerda com ≥ 30 % de 640 (192 px CSS).
      const folha = m0.folha;
      if (geo === 'retrato') conferir(folha[2] >= 360 * 0.95, `${G}: a folha usa a largura do ecrã (${folha[2]} de 360 px CSS)`);
      else conferir(folha[1] === 0 && folha[3] >= 359 && folha[0] + folha[2] >= 639 && folha[0] >= 640 * 0.3, `${G}: a folha à direita, a toda a altura, e o tabuleiro com ≥ 192 px CSS (${JSON.stringify(folha)})`);
      criterio('ao entrar (câmara do jogo, abas visíveis)', m0, true);
      await new Promise((r) => setTimeout(r, 1500));
      writeFileSync(path.join(saida, fotos.entrar), await p.captura());
      // R5 (FU-1 volta 2): a guarda passa por TODAS as abas e estados que o navegador consegue alcançar: cada aba (as
      // filas de uma aba só se medem com ela à vista), as abas escondidas e a câmara livre. Toca-se pelos centros que o
      // ecrã imprime («mestre: abas_css … Mesa=x,y … Encolher=x,y Entrar=x,y») e lê-se a medida que ele imprime depois.
      // Os centros mudam com o estado e com a geometria: o ecrã só reimprime a linha quando ela muda — usa-se a última
      // que chegou desde o início desta geometria.
      const ultimosCentros = () => {
        const u = p.consola.slice(desde).filter((x) => /^mestre: abas_css /.test(x.texto));
        return u.length ? u[u.length - 1].texto : null;
      };
      let linhaCentros = ultimosCentros() || (await p.esperarConsola(/^mestre: abas_css /, 15000, desde)).texto;
      const tocarNome = async (nome, reMedida, onde, todos, foto) => {
        const c = new RegExp(` ${nome}=(\\d+),(\\d+)`).exec(linhaCentros);
        if (!c) throw new Error(`${G}: a consola não deu o centro de «${nome}»: ${linhaCentros}`);
        const d = p.consola.length;
        await tocarEm(Number(c[1]), Number(c[2]));
        const primeiraM = await p.esperarConsola(reMedida, 15000, d);
        // (retoma FU-1 volta 2) a 1.ª medida depois do toque pode sair a meio da transição (a câmara a reenquadrar as
        // figuras: no SwiftShader do CI viu-se 2/3 nomes e 19,72 px fora num quadro e 3/3 / 0,00 três segundos depois).
        // O critério é o ecrã assente (`assente`, acima: a medida do estado com «assente=sim») e lê-se a última
        // medida deste estado. A transitória fica no relatório (`transitoria`), e a espera em `esperouMs`.
        const esperou = await assente(d, reMedida);
        const doEstado = p.consola.slice(d).filter((x) => reMedida.test(x.texto));
        const medida = doEstado.length ? doEstado[doEstado.length - 1] : primeiraM;
        const m = ler(medida.texto);
        if (medida !== primeiraM) m.transitoria = primeiraM.texto;
        m.esperouMs = esperou;
        res.estados.push({ onde, ...m });
        criterio(onde, m, todos);
        await new Promise((r) => setTimeout(r, 1200));
        linhaCentros = ultimosCentros() || linhaCentros;
        if (foto) {
          await new Promise((r) => setTimeout(r, 800));
          writeFileSync(path.join(saida, foto), await p.captura());
        }
        return m;
      };
      for (const aba of ABAS) {
        const m = await tocarNome(aba, reGeo(`.* aba=${aba}(\\s|$)`), `aba ${aba}`, false, aba === 'Mesa' ? fotos.mesa : null);
        if (aba === 'Mesa') res.mesa = m;
      }
      await tocarNome('Encolher', reGeo('.* estado=abas_escondidas'), 'abas escondidas (câmara do jogo)', true, fotos.escondidas);
      await tocarNome('Encolher', reGeo('.* estado=abas_visiveis'), 'abas visíveis outra vez', true, null);
      await tocarNome('Entrar', reGeo('.* estado=camara_livre'), 'câmara livre', false, fotos.livre);
      await tocarNome('Voltar', reGeo('.* estado=abas_visiveis'), 'de volta à câmara do jogo', false, null);
      const vistos = res.estados.map((e) => e.onde);
      conferir(vistos.length === ABAS.length + 4, `${G}: a guarda web mediu ${vistos.length} estados (${vistos.join(', ')})`);
      return res;
    };
    const mRetrato = await bateria('retrato', desdeMestre, { entrar: 'web-05-ecra-do-mestre.png', mesa: 'web-06-mestre-aba-mesa.png',
      escondidas: 'web-07-mestre-abas-escondidas.png', livre: 'web-08-mestre-camara-livre.png' }, 0);
    relatorio.resultados.mestre = { vista: vistaM.texto, ...mRetrato };
    // ORDEM PAISAGEM: o mesmo celular deitado (640×360 px CSS, DPR 3) — o ecrã volta a arranjar-se e mede-se outra vez,
    // com a mesma bateria. Fail-closed: sem a paisagem no relatório, o passo do CI chumba.
    const desdePaisagem = p.consola.length;
    await p.enviar('Emulation.setDeviceMetricsOverride', { width: 640, height: 360, deviceScaleFactor: 3, mobile: true,
      screenOrientation: { type: 'landscapePrimary', angle: 90 } });
    relatorio.resultados.mestre.paisagem = await bateria('paisagem', desdePaisagem, { entrar: 'web-09-mestre-paisagem.png',
      mesa: 'web-10-mestre-paisagem-aba-mesa.png', escondidas: 'web-11-mestre-paisagem-abas-escondidas.png',
      livre: 'web-12-mestre-paisagem-camara-livre.png' }, 6000);
    const portaForaM = await avaliar('!document.documentElement.classList.contains("entrada-visivel")');
    conferir(portaForaM, 'Mestre: no ecrã do Mestre, a porta HTML saiu da frente');
    const errosM = p.consola.slice(desdeMestre).filter((c) => /SCRIPT ERROR|Parse Error|EXCEPÇÃO/.test(c.texto));
    conferir(errosM.length === 0, `Mestre: 0 erros de script na consola (${errosM.length})`);
  } catch (e) {
    conferir(false, 'Mestre: a entrada parou: ' + e.message);
    try {
      writeFileSync(path.join(saida, 'web-98-mestre-onde-parou.png'), await p.captura());
    } catch {
      /* sem captura */
    }
  }
} catch (e) {
  conferir(false, 'a prova parou: ' + e.message);
  try {
    writeFileSync(path.join(saida, 'web-99-onde-parou.png'), await p.captura());
  } catch {
    /* sem captura */
  }
} finally {
  relatorio.consola = p.consola.map((c) => ({ s: Number(((c.t - t0) / 1000).toFixed(2)), texto: c.texto }));
  relatorio.falhas = falhas;
  writeFileSync(path.join(saida, 'prova-web.json'), JSON.stringify(relatorio, null, 1) + '\n');
  await nav.fechar();
  mestre.ws.close();
  servidor.close();
}
console.log(falhas.length ? `PROVA WEB FALHOU (${falhas.length})` : 'PROVA WEB OK');
process.exit(falhas.length ? 1 : 0);
