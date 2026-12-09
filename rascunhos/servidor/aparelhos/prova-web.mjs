// Ordem PLANO-2-F2 — a prova do export web num Chromium sem janela (JV0.2, JV2.1b, JV3.4 e V1.0).
//
//   node aparelhos/prova-web.mjs --estatica=<build/web> --saida=<pasta> [--medir] [--repetir-medicao] [--gpu]
//                                [--grelha | --grelha-parte=<retrato|paisagem>:<visiveis|escondidas>:<de>-<ate>]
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
import { BotJogadora, BotMestre, uuidDeterminista } from './bots.mjs';
import { criarMotorFalso } from '../testes/motor-falso.mjs';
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
const ESPERA_1A_MEDIDA_MS = 60000; // APARELHOS-F2: a espera pela 1.ª medida de um estado depois do gesto (era 15 s; ver medirDepois)
// WEBGRELHA-6H (09/12/2026): UMA PARTE da grelha (`--grelha-parte=<geo>:<entrada>:<de>-<ate>`, índices de VARIACOES, os
// dois incluídos). A grelha inteira (132 medidas) levava 2 h 50 a 6 h num só runner do CI (o tempo de quadro do
// SwiftShader varia ~2× de runner para runner) e passava das 6 h, o tecto de um job. No CI corre-se em 8 partes
// paralelas (2 geometrias × 2 entradas × 2 metades das 33 variações) e o job `web-grelha` junta-as
// (`grelha-juntar.mjs`) e confere as 132 com o mesmo critério. Cada parte faz o mesmo caminho até à sua grelha (a
// entrada, o Mestre pelo PIN, a bateria de retrato e, se for de paisagem, a de paisagem) e cada variação parte da
// mesma câmara de entrada, como na grelha inteira. O que a parte NÃO faz é o que o `web-chromium` já guarda e a grelha
// nunca contou: a bateria de paisagem nas partes de retrato e a fase dos cartões.
const PARTE = (() => {
  if (a['grelha-parte'] === undefined) return null;
  const m = /^(retrato|paisagem):(visiveis|escondidas):(\d+)-(\d+)$/.exec(String(a['grelha-parte']));
  if (!m || Number(m[3]) > Number(m[4])) {
    console.error(`--grelha-parte inválida: ${a['grelha-parte']} (ex.: retrato:visiveis:0-16)`);
    process.exit(2);
  }
  return { geo: m[1], entrada: m[2] === 'visiveis' ? 'abas visíveis' : 'abas escondidas', de: Number(m[3]), ate: Number(m[4]) };
})();
const GRELHA = Boolean(a.grelha) || PARTE !== null;

// FU-1 VOLTA 3 (F5): o motor falso da mesa de prova (acerta sempre, 2 de dano), com uma diferença só desta prova: a
// face 1 nos dados físicos é falha crítica — é assim que o cartão de desgraça (e o «Escolher outra») chega ao Mestre da
// página pelo caminho de verdade da mesa. Mais nada nesta prova ataca com a face 1.
const motorDaProva = criarMotorFalso({ dano: 2, resultado: (e) => (Array.isArray(e.contexto?.faces) && e.contexto.faces[0] === 1 ? 'falha_critica' : 'acerto') });
// As casas onde o Mestre-bot tenta pôr o Lobo para a fase dos cartões (a Arqueira está em 11,4): a primeira livre.
const CASAS_LOBO = [{ x: 13, y: 4 }, { x: 13, y: 5 }, { x: 12, y: 6 }, { x: 14, y: 4 }, { x: 13, y: 3 }, { x: 10, y: 7 }];
const sala = criarMesaProva({ pin: PIN, motores: motorDaProva });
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
await mestre.abrirCombate({ disponiveis: ['lobo-bancada'] }); // F5: o Lobo fica à mão (só se põe na fase dos cartões)
log('combate aberto pelo Mestre-bot');

const relatorio = { formato: 'prova-web/1', origem, resultados: {} };
const falhas = [];
const conferir = (ok, texto) => {
  console.log(`  ${ok ? 'ok   ' : 'FALHA'} ${texto}`);
  if (!ok) falhas.push(texto);
};

const nav = await abrirNavegador({ registo: log, gpu: Boolean(a.gpu) });
const p = nav.pagina;
// APARELHOS-FOLLOWUPS (F1, 09/12/2026): UMA base de tempo para o índice e para o relógio. `marca()` devolve o índice da
// consola de agora (o `d` de um gesto) e guarda o instante em que foi tirado; `instanteDe(d)` devolve-o. Os tempos de
// `medirDepois` (`primeiraMedidaMs`, o `s` do rasto) contam-se desse instante. Antes contavam-se de um `Date.now()` tirado
// DEPOIS do gesto, mas as linhas vinham do índice tirado ANTES dele: no SwiftShader cada `dispatchTouchEvent` espera um
// quadro, a pinça leva dezenas de segundos, e o relatório trazia tempos negativos (−74 104 ms no run 48203566341).
// Uma linha de índice ≥ d chega sempre depois da marca de d: os tempos são ≥ 0 por construção.
const instantes = new Map();
const marca = () => {
  const i = p.consola.length;
  instantes.set(i, Date.now());
  return i;
};
const instanteDe = (i) => {
  if (!instantes.has(i)) throw new Error(`índice da consola ${i} sem marca (usa marca(), não p.consola.length)`);
  return instantes.get(i);
};
try {
  // 2. «pronto» em ≤ 30 s.
  const tNav = Date.now();
  await p.navegar(origem + '/');
  const pronto = await p.esperarConsola(/^pronto$/, 90000);
  const sPronto = (pronto.t - tNav) / 1000;
  relatorio.resultados.prontoS = sPronto;
  conferir(sPronto <= LIMITE_PRONTO_S, `o export web disse «pronto» em ${sPronto.toFixed(1)} s (≤ ${LIMITE_PRONTO_S} s)`);
  // A arena pede a entrada e o lobby abre (o 2.º «pronto»).
  const pronto2 = await p.esperarConsola(/^pronto$/, 20000, pronto.indice + 1);
  // FU-1 VOLTA 7 (04/12/2026): sem esperas fixas no caminho da porta. Antes, 1,5 s depois do 2.º «pronto» (e 0,8 s
  // depois de pôr o celular) e só então se tocava; agora espera-se pela PORTA PRONTA: o lobby ligado à porta
  // («entrada: lobby ligado»), a classe `entrada-visivel` no <html> e o botão a tocar à vista com a caixa parada
  // PORTA_PRONTA_MS seguidos; tecto PORTA_PRONTA_TECTO_MS. O tempo fica no relatório (`portaPronta`).
  const avaliar = async (expr) => (await p.enviar('Runtime.evaluate', { returnByValue: true, expression: expr })).result.value;
  const PORTA_PRONTA_MS = 500, PORTA_PRONTA_TECTO_MS = 30000;
  const portaPronta = async (desde, sel, nome) => {
    const t0 = Date.now();
    let caixa = null, desdeParada = null;
    for (;;) {
      const ligado = p.consola.slice(desde).some((c) => /^entrada: lobby ligado/.test(c.texto));
      const c = await avaliar(`(() => { if (!document.documentElement.classList.contains("entrada-visivel")) return null; const e = document.querySelector(${JSON.stringify(sel)}); if (!e) return null; const b = e.getBoundingClientRect(); return b.width > 0 && b.height > 0 ? [b.x, b.y, b.width, b.height].map((v) => Math.round(v)).join(",") : null; })()`);
      const agora = Date.now();
      const ok = ligado && c !== null;
      desdeParada = ok && c === caixa ? (desdeParada ?? agora) : (ok ? agora : null);
      caixa = c;
      if (desdeParada !== null && agora - desdeParada >= PORTA_PRONTA_MS) {
        const r = { pronta: true, esperouS: Number(((agora - t0) / 1000).toFixed(2)), caixa: c };
        (relatorio.resultados.portaPronta ??= {})[nome] = r;
        return r;
      }
      if (agora - t0 >= PORTA_PRONTA_TECTO_MS) {
        const r = { pronta: false, esperouS: Number(((agora - t0) / 1000).toFixed(2)), caixa: c, ligado };
        (relatorio.resultados.portaPronta ??= {})[nome] = r;
        conferir(false, `a porta ficou pronta para o toque (${nome}: ${sel}) em ${PORTA_PRONTA_TECTO_MS / 1000} s (ligado=${ligado}, caixa=${c})`);
        return r;
      }
      await new Promise((r) => setTimeout(r, 100));
    }
  };
  await portaPronta(pronto2.indice + 1, '#ent-jogadora', 'jogadora (lobby)');
  writeFileSync(path.join(saida, 'web-01-pronto-lobby.png'), await p.captura());

  // 3. A entrada como jogadora, como num celular (ORDEM CORRECÇÃO DA ENTRADA, 27/11): ecrã 360×640 com DPR 3 e
  //    toque; a porta HTML (web/entrada) com <input> nativos; o texto entra como o teclado do celular o insere
  //    (Input.insertText, sem keydown). Antes escrevia-se pelo teclado físico do DevTools — o caminho que no
  //    celular não existe, e por isso o CI passava com a caixa morta ao toque.
  await p.enviar('Emulation.setDeviceMetricsOverride', { width: 360, height: 640, deviceScaleFactor: 3, mobile: true });
  await p.enviar('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
  await portaPronta(pronto2.indice + 1, '#ent-jogadora', 'jogadora (celular)');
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
  // FU-1 VOLTA 6 (03/12/2026, FU-7): a porta ASSENTE, em vez da espera fixa de 4 s. Na volta 5 a verificação falhou
  // em 3 de 6 corridas no PC: o jogo esconde a porta («entrada: escondida» na consola, a classe `entrada-visivel` sai
  // do <html>) só depois de carregar a arena, e isso levou de 2,9 a 10,4 s depois do ROOM_SNAPSHOT nas 6 corridas da
  // volta 5 (`--gpu` ~10 s). Agora espera-se pela porta escondida (o registo e a classe) e, assente, que continue
  // escondida PORTA_ASSENTE_MS seguidos; tecto PORTA_TECTO_MS (60 s: 6 × o maior medido). O critério não muda: a
  // porta tem de sair da frente; o tempo que levou fica no relatório (`portaEscondidaS`).
  const PORTA_ASSENTE_MS = 1500, PORTA_TECTO_MS = 60000;
  const portaEscondida = () => avaliar('!document.documentElement.classList.contains("entrada-visivel")');
  const tPorta = Date.now();
  let portaFora = false;
  let desdeFora = null;
  for (;;) {
    const fora = (await portaEscondida()) && p.consola.slice(snap.indice + 1).some((c) => /^entrada: escondida/.test(c.texto));
    const agora = Date.now();
    desdeFora = fora ? (desdeFora ?? agora) : null;
    if (desdeFora !== null && agora - desdeFora >= PORTA_ASSENTE_MS) { portaFora = true; break; }
    if (agora - tPorta >= PORTA_TECTO_MS) break;
    await new Promise((r) => setTimeout(r, 200));
  }
  const portaS = Number(((Date.now() - tPorta) / 1000).toFixed(2));
  const linhaEsc = p.consola.slice(snap.indice + 1).find((c) => /^entrada: escondida/.test(c.texto));
  relatorio.resultados.porta = { assente: portaFora, esperouS: portaS, escondidaS: linhaEsc ? Number(((linhaEsc.t - snap.t) / 1000).toFixed(2)) : null,
    assenteMs: PORTA_ASSENTE_MS, tectoMs: PORTA_TECTO_MS };
  writeFileSync(path.join(saida, 'web-02-arena-na-mesa.png'), await p.captura());
  conferir(portaFora && (await portaEscondida()), `na arena, a porta HTML saiu da frente (o toque é do jogo) — escondida ${relatorio.resultados.porta.escondidaS ?? '?'} s depois do ROOM_SNAPSHOT, assente ${PORTA_ASSENTE_MS} ms (esperou ${portaS} s; tecto ${PORTA_TECTO_MS / 1000} s)`);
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
  const desdeMestre = marca();
  try {
    await p.enviar('Storage.clearDataForOrigin', { origin: origem, storageTypes: 'all' });
    await p.enviar('Emulation.setDeviceMetricsOverride', { width: 360, height: 640, deviceScaleFactor: 3, mobile: true });
    await p.enviar('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
    await p.navegar(origem + '/');
    await p.esperarConsola(/^entrada: lobby ligado/, 90000, desdeMestre);
    await portaPronta(desdeMestre, '#ent-mestre', 'Mestre');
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
        // FU-1 VOLTA 3: o controlo que o indicador cobre (F2), o cartão aberto e a lista do «Escolher outra» (F5).
        avisoSobre: (/ aviso_sobre=(nenhum|«[^»]*»)/.exec(texto) || [])[1] || null,
        // PAISAGEM VOLTA 2 (F1): o controlo que o SÍTIO do indicador cobre — à vista ou não (sem ele, nos estados sem
        // nomes escondidos o `aviso_sobre` dava «nenhum» sem provar nada).
        avisoSitioSobre: (/ aviso_sitio_sobre=(nenhum|«[^»]*»)/.exec(texto) || [])[1] || null,
        cartao: (/ cartao=(\S+)/.exec(texto) || [])[1] || null, escolha: (/ escolha=(\S+)/.exec(texto) || [])[1] || null,
        // FU-1 VOLTA 4 (D-col): cada nome à vista descolado da sua figura, com o desvio medido em px CSS (x para a
        // direita, y para baixo). null: a consola não deu o campo (fail-closed no critério).
        // FU-1 VOLTA 5 (30/11/2026, FU-2): cada descolado e cada escondido com o id da FIGURA («nome»[id]) — na mesa de
        // prova a Arqueira e a Batedora levam a mesma ficha e o mesmo nome. Sem o id, o campo não se lê (fail-closed).
        descolados: ((d) => (d == null ? null : d === 'nenhum' ? []
          : [...d.matchAll(/«([^»]*)»\[([^\]]+)\]\((-?[\d.]+),(-?[\d.]+)\)/g)].map((x) => ({ nome: x[1], id: x[2], dx: Number(x[3]), dy: Number(x[4]) }))))(
          (/ descolados=(nenhum|(?:«[^»]*»\[[^\]]+\]\(-?[\d.]+,-?[\d.]+\))+)/.exec(texto) || [])[1]),
        escondidosIds: ((d) => (d == null ? null : d === 'nenhum' ? []
          : [...d.matchAll(/«([^»]*)»\[([^\]]+)\]/g)].map((x) => ({ nome: x[1], id: x[2] }))))(
          (/ escondidos=(nenhum|(?:«[^»]*»\[[^\]]+\])+)/.exec(texto) || [])[1]),
        // FU-1 VOLTA 6 (03/12/2026, FU-2): cada COLADO também com o id da figura e o desvio, no formato dos descolados
        // («nome»[id](dx,dy)): quem está à vista diz-se por medida directa. Sem o campo, null (fail-closed).
        coladosIds: ((d) => (d == null ? null : d === 'nenhum' ? []
          : [...d.matchAll(/«([^»]*)»\[([^\]]+)\]\((-?[\d.]+),(-?[\d.]+)\)/g)].map((x) => ({ nome: x[1], id: x[2], dx: Number(x[3]), dy: Number(x[4]) }))))(
          (/ colados_id=(nenhum|(?:«[^»]*»\[[^\]]+\]\(-?[\d.]+,-?[\d.]+\))+)/.exec(texto) || [])[1]),
      };
    };
    const tocarEm = async (x, y) => {
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] });
      await new Promise((r) => setTimeout(r, 60));
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    };
    const ABAS = ['Agir', 'Mesa', 'Ambiente', 'Registo', 'Sala', 'Figuras'];
    // ORDEM PAISAGEM (29/11/2026): a mesma bateria nas duas geometrias — retrato (360×640) e paisagem (640×360, o
    // celular deitado). `geo` é a palavra que o ecrã imprime («mestre: ecra retrato …» / «mestre: ecra paisagem …»).
    // FU-1 VOLTA 3 (30/11/2026): as ferramentas de cada geometria (esperar o ecrã assente, o critério, tocar num centro
    // que o ecrã imprime) saem da bateria para a fase dos cartões (abaixo) as usar também.
    // FU-1 VOLTA 4 (30/11/2026, D-col): a CEDÊNCIA DECLARADA dos nomes colados. Em todos os estados medidos aqui, cada
    // nome à vista tem de estar colado à sua figura — menos nestes três: em retrato com um cartão aberto o tabuleiro
    // fica com 159 px CSS de altura, os 4 nomes empilhados por cima das figuras não cabem entre elas e o «Entrar na
    // câmera livre», e um deles é empurrado (o desvio vem medido na consola e fica no relatório). Nunca em silêncio:
    // as contas fecham e cada desvio vem na medida. O ESTADO-FINAL da FU-1 volta 4 di-lo e dá os desvios.
    const CEDENCIA_COLADOS = new Set(['retrato: «Escolher outra» aberto', 'retrato: cartão de desgraça', 'retrato: pinça com o cartão de desgraça']);
    // FU-1 VOLTA 5 (30/11/2026, FU-1): a câmara livre com NOMES À VISTA — entrar nela com as abas escondidas (o estado
    // da foto 08d). Com as abas visíveis o tabuleiro é pequeno e a câmara livre dá 0 nomes à vista (3 escondidos com o
    // indicador), e o «colados = à vista» era 0 = 0. Medido nesta volta (export de 145ed9b, `--gpu`): em paisagem, 2 de 3
    // à vista e os 2 colados — exige-se tudo colado e pelo menos 2 à vista; em retrato, 2 de 3 à vista e 1 colado — o
    // nome da figura do meio cruzaria a fila «1× 2× 4×» e desce para baixo dela (a cedência declarada na volta 4: «para
    // baixo de uma caixa»), e o 3.º está por trás dessa fila (escondido, com o indicador). Aí exige-se pelo menos 2 à
    // vista, pelo menos 1 colado, e cada descolado SÓ a descer (dx = 0, dy > 0). Os arrastos e a subida da câmara não
    // dão um enquadramento melhor em retrato (ESTADO.md da volta 5).
    const LIVRE_COM_NOMES = {
      paisagem: { onde: 'câmara livre (abas escondidas)', vistosMin: 2, coladosMin: 2, soParaBaixo: false },
      retrato: { onde: 'câmara livre (abas escondidas)', vistosMin: 2, coladosMin: 1, soParaBaixo: true },
    };
    // FU-1 VOLTA 6 (03/12/2026, FU-4 → FU-1): a grelha de enquadramentos desta volta (132 medidas no PC) achou em
    // retrato o que a volta 5 dava por inexistente: a partir da 08d, um arrasto de dedo na diagonal, 20 px para a
    // direita e 20 para cima, dá 2 de 3 nomes à vista e OS DOIS COLADOS (o 3.º com a figura fora da câmara, com o
    // indicador). É um arrasto (0,0045 rad por px, sem tempo): dá o mesmo no CI. A guarda mede-o a seguir à 08d, em
    // retrato, com o critério da paisagem: ≥ 2 à vista e todos colados (sem cedência).
    const LIVRE_OLHAR = { onde: 'câmara livre (abas escondidas), olhar arrastado (20,-20)', arrasto: [20, -20], vistosMin: 2, coladosMin: 2, soParaBaixo: false };
    // FU-1 VOLTA 5 (FU-2): quem é cada id — da vista do Mestre-bot: o nome, a ficha, a casa, e o lugar (a jogadora cuja
    // casa inicial é a da figura). null enquanto o Mestre-bot não tem a vista.
    const figurasDaMesa = () => {
      const fs = mestre.vista && mestre.vista.mestre && mestre.vista.mestre.figuras;
      if (!Array.isArray(fs)) return null;
      return Object.fromEntries(fs.filter((x) => x.colocada).map((x) => [x.id, { nome: x.nome, fichaId: x.fichaId, casa: [x.x, x.y],
        lugar: (JOGADORAS.find((j) => x.casaInicial && j.casa.x === x.casaInicial.x && j.casa.y === x.casaInicial.y) || {}).nome ?? null }]));
    };
    const ferramentas = (geo, desde) => {
      const G = geo === 'retrato' ? 'Mestre em retrato' : 'Mestre em paisagem';
      const reGeo = (resto) => new RegExp(`^mestre: ecra ${geo} ${resto}`);
      // ORDEM PAISAGEM (29/11/2026): «o ecrã assente» deixa de ser uma espera fixa (3,5 s). No SwiftShader do CI um quadro
      // pode levar segundos: o CI de a3dac82 leu «abas escondidas» a meio do reenquadramento (19,81 px fora, 2/3), e a
      // medida seguinte, 7,6 s depois, dava 3/3 e 0,00. Agora é o ECRÃ que diz quando está assente: a medida leva
      // «assente=sim» quando a câmara à vista não mexe há 10 quadros (mestre.gd `ecra_assente`). Espera-se pela última
      // medida desta geometria (e deste estado, `re`) com «assente=sim», no mínimo MIN_MS depois do toque; tecto
      // TECTO_MS (depois, lê-se a última que houver, assente ou não — fica no relatório `assente`). O critério não muda.
      // FU-1 VOLTA 4 (30/11/2026): o tecto passa de 45 s a 120 s. Com o `assente=sim` exigido no critério (follow-up 3),
      // o CI de 0e60aff (run 46407491379) chumbou 6 estados lidos no tecto com «assente=nao» — e o ecrã assentava
      // depois: na consola desse run, a entrada em retrato assenta 48 s depois da 1.ª medida, as abas escondidas 61 s
      // (o runner do CI dá poucos quadros por segundo). O CI verde de d456bec já tinha passado uma destas sem o ver
      // («abas escondidas», retrato, 45,07 s, assente=nao). O tecto só diz quanto se espera; o critério não muda.
      const MIN_MS = 1500, TECTO_MS = 120000;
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
      // FU-1 VOLTA 3 (F6): a transitória regista-se como RASTO — todas as medidas que o ecrã imprimiu entre o toque e a
      // medida assente que vale (o tempo, o `fora`, os nomes e o `assente` de cada uma), não só a 1.ª. O juiz viu
      // `fora_css=6.11` a meio de uma pinça na consola crua: o relatório mostra o caminho todo até ao ecrã assente.
      const rasto = (linhas, t0) => linhas.map((x) => {
        const m = ler(x.texto);
        return { s: Number(((x.t - t0) / 1000).toFixed(2)), foraCss: m.foraCss, vistos: m.vistos, colados: m.colados,
          escondidos: m.escondidos, foraNomes: m.foraNomes, assente: m.assente, estado: m.estado, cartao: m.cartao, descolados: m.descolados,
          escondidosIds: m.escondidosIds, coladosIds: m.coladosIds };
      });
      // O critério de cada estado medido no navegador: letra ≥ 13, toque ≥ 44, fora 0,0, nenhum nome sobre uma caixa,
      // nenhuma letra sem glifo, nenhum nome escondido sem o indicador; `todos`: todos os nomes à vista e colados.
      const criterio = (onde, m, todos) => {
        // FU-1 VOLTA 4 (D-ci, follow-up 3): a medida que vale é a do ecrã ASSENTE — sem isto a guarda passava uma medida
        // a meio do reenquadramento se ela cumprisse o resto.
        conferir(m.assente === 'sim', `${G}, ${onde}: a medida é a do ecrã assente (assente=${m.assente})`);
        // FU-1 VOLTA 4 (D-col, follow-up 1): cada nome à vista está colado à sua figura, menos nos estados da cedência
        // declarada (CEDENCIA_COLADOS); lá, cada nome descolado vem com o desvio medido e as contas fecham.
        const dsc = m.descolados;
        conferir(Array.isArray(dsc) && m.colados[0] + dsc.length === m.vistos[0] && dsc.every((x) => Number.isFinite(x.dx) && Number.isFinite(x.dy)),
          `${G}, ${onde}: cada nome à vista colado à figura ou com o desvio medido (${m.colados[0]} colados + ${dsc ? dsc.length : '?'} descolados = ${m.vistos[0]} à vista)`);
        // FU-1 VOLTA 5 (FU-2): cada descolado e cada escondido identificado pela figura (o id), ids sem repetir, e (com a
        // vista do Mestre-bot) cada id é de uma figura da mesa.
        // FU-1 VOLTA 6 (FU-2): e cada COLADO (`colados_id`): um por colado, e nenhum id repetido entre os três.
        const esIds = m.escondidosIds;
        const clIds = m.coladosIds;
        const ids = [...(clIds || []), ...(dsc || []), ...(esIds || [])].map((x) => x.id);
        const daMesa = figurasDaMesa();
        conferir(Array.isArray(esIds) && esIds.length === m.escondidos && Array.isArray(clIds) && clIds.length === m.colados[0]
          && ids.every((x) => typeof x === 'string' && x !== '')
          && new Set(ids).size === ids.length && (!daMesa || ids.every((x) => x in daMesa)),
          `${G}, ${onde}: cada colado, cada descolado e cada escondido com o id da sua figura (${clIds ? clIds.length : '?'} de ${m.colados[0]} colados + ${dsc ? dsc.length : '?'} descolados + ${esIds ? esIds.length : '?'} de ${m.escondidos} escondidos: ${JSON.stringify(ids)})`);
        const livre = LIVRE_COM_NOMES[geo] && onde === LIVRE_COM_NOMES[geo].onde ? LIVRE_COM_NOMES[geo]
          : geo === 'retrato' && onde === LIVRE_OLHAR.onde ? LIVRE_OLHAR : null;
        if (livre) {
          // FU-1 VOLTA 5 (FU-1): a câmara livre COM nomes à vista (a da foto 08d). Sem isto, os dois estados de câmara
          // livre davam 0 nomes à vista e o «colados = à vista» era 0 = 0: uma regressão no arranjo passava.
          conferir(m.vistos[0] >= livre.vistosMin, `${G}, ${onde}: nomes à vista na câmara livre (${m.vistos[0]} de ${m.vistos[1]}; mínimo ${livre.vistosMin})`);
          conferir(m.colados[0] >= livre.coladosMin, `${G}, ${onde}: nomes colados na câmara livre (${m.colados[0]} de ${m.vistos[0]} à vista; mínimo ${livre.coladosMin})`);
          if (livre.soParaBaixo) {
            conferir(Array.isArray(dsc) && dsc.every((x) => x.dx === 0 && x.dy > 0),
              `${G}, ${onde}: cada descolado só desce, para baixo de uma caixa (a cedência; ${JSON.stringify(dsc)})`);
          }
        }
        if (!CEDENCIA_COLADOS.has(onde) && !(livre && livre.soParaBaixo)) {
          conferir(m.colados[0] === m.vistos[0], `${G}, ${onde}: nenhum nome à vista descolado da sua figura (${m.colados[0]} colados de ${m.vistos[0]} à vista; ${JSON.stringify(dsc)})`);
        }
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
        // FU-1 VOLTA 3 (F5/R5): os totais em TODOS os estados (a volta 2 exigia-os só em 3): o total da cena conta-se e
        // as contas fecham — à vista + escondidos + com a figura fora da câmara = total.
        conferir(m.vistos[1] > 0 && m.vistos[0] + m.escondidos + m.foraNomes === m.vistos[1] && m.colados[1] === m.vistos[1],
          `${G}, ${onde}: as contas dos nomes fecham sobre o total (${m.vistos[0]} à vista + ${m.escondidos} escondidos + ${m.foraNomes} fora da câmara = ${m.vistos[1]})`);
        // FU-1 VOLTA 3 (F2): o indicador «+N nomes ocultos» nunca cobre um controlo do tabuleiro.
        conferir(m.avisoSobre === 'nenhum', `${G}, ${onde}: o indicador dos nomes ocultos não cobre nenhum controlo (${m.avisoSobre})`);
        // PAISAGEM VOLTA 2 (F1, 30/11/2026): e o sítio dele, à vista ou não (fail-closed: sem o campo na consola, chumba).
        conferir(m.avisoSitioSobre === 'nenhum', `${G}, ${onde}: o sítio do indicador dos nomes ocultos não cobre nenhum controlo (${m.avisoSitioSobre})`);
        if (todos) {
          conferir(m.vistos[1] > 0 && m.vistos[0] === m.vistos[1], `${G}, ${onde}: todos os nomes das figuras à vista (${m.vistos[0]} de ${m.vistos[1]})`);
          conferir(m.colados[0] === m.colados[1] && m.colados[1] === m.vistos[1], `${G}, ${onde}: todos os nomes colados às suas figuras (${m.colados[0]} de ${m.colados[1]})`);
        }
      };
      // Os centros dos toques («mestre: abas_css … Mesa=x,y … Encolher=x,y Entrar=x,y»): mudam com o estado e com a
      // geometria; o ecrã só reimprime a linha quando ela muda — usa-se a última que chegou desde o início desta geometria.
      const ultimosCentros = () => {
        const u = p.consola.slice(desde).filter((x) => /^mestre: abas_css /.test(x.texto));
        return u.length ? u[u.length - 1].texto : null;
      };
      const f = { G, reGeo, assente, rasto, criterio, ultimosCentros, estados: [], linhaCentros: null };
      // Mede um estado: espera pela medida dele com o ecrã assente, guarda-a (com o rasto da transitória) e confere-a.
      // APARELHOS-F2 (08/12/2026, provas/aparelhos-f2): a 1.ª medida depois do gesto espera até ESPERA_1A_MEDIDA_MS (era
      // 15 s). No runner (SwiftShader, quadros de 2 a 6 s) o fecho do «Escolher outra» em retrato leva 4 a 18 s do fim do
      // toque à medida impressa (o botão recebe o toque; o relayout em dois passes + o temporizador de 0,5 s da medida são
      // vários quadros): 7 falhas «… em 15 s» de 06/12 a 08/12, e o 18,4 s medido no job 147938255356. 60 s, como as
      // esperas da grelha. O critério não muda (o estado tem de chegar e medir-se assente); a espera fica no relatório.
      // APARELHOS-FOLLOWUPS (F1, 09/12/2026): os tempos contam-se do instante em que o índice `d` foi marcado (`marca()`,
      // antes do gesto ou do comando que muda o estado) — a mesma base para as linhas e para o relógio. `primeiraMedidaMs`
      // é do início do gesto à 1.ª medida do estado (a linha que a espera de cima apanha); `gestoMs` é a parte disso que
      // o próprio gesto levou (da marca à chamada daqui: no SwiftShader cada evento de toque espera um quadro).
      f.medirDepois = async (d, reMedida, onde, todos, foto) => {
        const t0 = instanteDe(d);
        const gestoMs = Date.now() - t0;
        const primeira = await p.esperarConsola(reMedida, ESPERA_1A_MEDIDA_MS, d);
        const esperou = await assente(d, reMedida);
        const linhas = p.consola.slice(d).filter((x) => reGeo('').test(x.texto));
        const doEstado = linhas.filter((x) => reMedida.test(x.texto));
        const medida = doEstado[doEstado.length - 1];
        const m = ler(medida.texto);
        const ate = linhas.indexOf(medida);
        if (ate > 0) m.transitoria = rasto(linhas.slice(0, ate), t0);
        m.esperouMs = esperou;
        m.primeiraMedidaMs = primeira.t - t0; // do início do gesto (a marca de d) à 1.ª medida do estado (APARELHOS-F2; F1)
        m.gestoMs = gestoMs;
        f.estados.push({ onde, ...m });
        criterio(onde, m, todos);
        await new Promise((r) => setTimeout(r, 1200));
        f.linhaCentros = ultimosCentros() || f.linhaCentros;
        if (foto) {
          await new Promise((r) => setTimeout(r, 800));
          writeFileSync(path.join(saida, foto), await p.captura());
        }
        return m;
      };
      // FU-1 VOLTA 3 (F5): como o Mestre — se o botão não está à vista (o ecrã só dá o centro do que se vê; em paisagem o
      // «Escolher outra» fica abaixo da parte à vista da coluna 1, que rola), arrasta-se o texto do cartão para cima
      // (um arrasto de dedo: o texto deixa o toque passar para a lista) até ele aparecer. Fica no relatório (`rolou`).
      f.rolarAte = async (nome, alca = 'Cartao') => {
        let rolou = 0;
        for (let i = 0; i < 6; i++) {
          f.linhaCentros = ultimosCentros() || f.linhaCentros;
          if (new RegExp(` ${nome}=\\d+,\\d+`).test(f.linhaCentros || '')) return rolou;
          const c = new RegExp(` ${alca}=(\\d+),(\\d+)`).exec(f.linhaCentros || '');
          if (!c) throw new Error(`${G}: nem «${nome}» nem «${alca}» (por onde se arrasta) à vista: ${f.linhaCentros}`);
          const x = Number(c[1]), y = Number(c[2]);
          await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] });
          for (let k = 1; k <= 10; k++) {
            await new Promise((r) => setTimeout(r, 40));
            await p.enviar('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x, y: y - k * 8 }] });
          }
          await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
          rolou += 1;
          await new Promise((r) => setTimeout(r, 1500));
        }
        return rolou;
      };
      // FU-1 VOLTA 6: um arrasto de dedo na câmara livre, a partir do ponto «Olhar» que o ecrã imprime (o do tabuleiro
      // mais longe dos controlos), em 10 passos — como o Mestre a olhar à volta.
      f.arrastarOlhar = async ([dx, dy], reMedida, onde, todos, foto) => {
        const lc = ultimosCentros();
        const c = / Olhar=(\d+),(\d+)/.exec(lc || '');
        if (!c) throw new Error(`${G}: a consola não deu o ponto «Olhar»: ${lc}`);
        const x = Number(c[1]), y = Number(c[2]);
        const d = marca();
        await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] });
        for (let k = 1; k <= 10; k++) {
          await new Promise((r) => setTimeout(r, 40));
          await p.enviar('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: x + (dx * k) / 10, y: y + (dy * k) / 10 }] });
        }
        await new Promise((r) => setTimeout(r, 40));
        await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
        const m = await f.medirDepois(d, reMedida, onde, todos, foto);
        f.estados[f.estados.length - 1].olhar = m.olhar = { de: [x, y], arrasto: [dx, dy] };
        return m;
      };
      f.tocarNome = async (nome, reMedida, onde, todos, foto) => {
        f.linhaCentros = ultimosCentros() || f.linhaCentros || (await p.esperarConsola(/^mestre: abas_css /, 15000, desde)).texto;
        const c = new RegExp(` ${nome}=(\\d+),(\\d+)`).exec(f.linhaCentros);
        if (!c) throw new Error(`${G}: a consola não deu o centro de «${nome}»: ${f.linhaCentros}`);
        const d = marca();
        await tocarEm(Number(c[1]), Number(c[2]));
        // (retoma FU-1 volta 2) a 1.ª medida depois do toque pode sair a meio da transição (a câmara a reenquadrar as
        // figuras). O critério é o ecrã assente (`assente`) e lê-se a última medida deste estado; o caminho até lá fica
        // no relatório (`transitoria`, o rasto) e a espera em `esperouMs`.
        return f.medirDepois(d, reMedida, onde, todos, foto);
      };
      // FU-1 VOLTA 4 (D-pinca, follow-up 2): a PINÇA na guarda — dois dedos na horizontal no meio do tabuleiro, a
      // afastar (de D0 a D1 px CSS: o zoom por omissão 1,5 × 110/60 = 2,75, abaixo do tecto 3,0 da câmara — se batesse
      // no tecto, ao aproximar o zoom não voltava ao de antes) e, sem levantar os dedos, a aproximar de volta a D0. Pára-se ESPERA_MS com os dedos afastados: o ecrã imprime a medida a meio
      // da pinça (o caso `fora_css=6.11` da volta 2). O rasto guarda tudo até ao ecrã assente, e o maior `fora` a meio.
      f.pinca = async (reMedida, onde, todos, foto) => {
        const ult = p.consola.slice(desde).filter((x) => reGeo('').test(x.texto));
        const tab = (/ tabuleiro=\[(\d+), (\d+), (\d+), (\d+)\]/.exec(ult.length ? ult[ult.length - 1].texto : '') || []).slice(1).map(Number);
        if (tab.length !== 4) throw new Error(`${G}: a consola não deu o tabuleiro para a pinça`);
        const cx = tab[0] + tab[2] / 2, cy = tab[1] + tab[3] / 2, D0 = 60, D1 = 110, PASSOS = 15, ESPERA_MS = 2500;
        const pts = (dd) => [{ x: cx - dd / 2, y: cy, id: 0 }, { x: cx + dd / 2, y: cy, id: 1 }];
        const d = marca();
        await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: pts(D0) });
        for (let i = 1; i <= PASSOS; i++) {
          await new Promise((r) => setTimeout(r, 40));
          await p.enviar('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: pts(D0 + ((D1 - D0) * i) / PASSOS) });
        }
        await new Promise((r) => setTimeout(r, ESPERA_MS));
        const aMeio = p.consola.length;
        for (let i = PASSOS - 1; i >= 0; i--) {
          await new Promise((r) => setTimeout(r, 40));
          await p.enviar('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: pts(D0 + ((D1 - D0) * i) / PASSOS) });
        }
        await new Promise((r) => setTimeout(r, 40));
        await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
        const m = await f.medirDepois(d, reMedida, onde, todos, foto);
        const meio = p.consola.slice(d, aMeio).filter((x) => reGeo('').test(x.texto)).map((x) => ler(x.texto));
        const reg = f.estados[f.estados.length - 1];
        reg.pinca = m.pinca = { centro: [cx, cy], de: D0, ate: D1, passos: PASSOS, esperaMs: ESPERA_MS, amostrasAMeio: meio.length,
          maiorForaAMeio: meio.length ? Math.max(...meio.map((x) => x.foraCss)) : null,
          maiorForaNoRasto: (m.transitoria || []).length ? Math.max(...m.transitoria.map((x) => x.foraCss)) : null };
        conferir(meio.length > 0, `${G}, ${onde}: o ecrã mediu-se a meio da pinça, com os dedos afastados (${meio.length} medidas)`);
        return m;
      };
      return f;
    };
    // FU-1 VOLTA 6 (03/12/2026, FU-4): a GRELHA DE ENQUADRAMENTOS da câmara livre (`--grelha`; só exploração: não entra
    // no critério, fica no relatório `grelha` e o passo do CI da grelha conta-a). A volta 5 tentou 23 enquadramentos só
    // a partir da 08d de retrato (arrastos de 10–60 px nos 4 sentidos e subidas por tempo). Aqui, nas DUAS geometrias e
    // a partir das DUAS entradas (abas visíveis e abas escondidas), as mesmas VARIACOES: a câmara de entrada; arrastos
    // de 5, 15 e 30 px CSS nos 4 sentidos; a diagonal fina (5, 10 e 20 px nas 4 diagonais); o «zoom» — a câmara livre
    // não tem zoom (a pinça é engolida de propósito, `camara_livre.gd`: «aproxima-se andando»): mede-se a pinça a
    // afastar e a aproximar (prova que não muda nada) e o andar com o manípulo, 400 ms para a frente e para trás; e
    // arrasto + subida/descida combinados (±10 px na vertical e o «+» ou o «−» seguro 300 ms). Cada variação parte da
    // câmara de entrada («Voltar» e «Entrar» outra vez: a entrada é sempre a mesma, `camara_livre.gd` `entrar`) e
    // mede-se com o ecrã assente. O manípulo e o «+/−» andam por tempo: no CI (poucos quadros por segundo) não dão o
    // mesmo que no PC — ficam medidos, não se comparam.
    const VARIACOES = (() => {
      const v = [{ nome: 'entrada (sem gesto)' }];
      for (const d of [5, 15, 30]) for (const [sx, sy, s] of [[0, -1, 'para cima'], [0, 1, 'para baixo'], [-1, 0, 'para a esquerda'], [1, 0, 'para a direita']]) v.push({ nome: `arrasto ${s} ${d} px`, arrasto: [sx * d, sy * d] });
      for (const d of [5, 10, 20]) for (const [sx, sy] of [[1, 1], [1, -1], [-1, 1], [-1, -1]]) v.push({ nome: `diagonal (${sx * d},${sy * d}) px`, arrasto: [sx * d, sy * d] });
      v.push({ nome: 'pinça a afastar 60→110 px', pinca: [60, 110] }, { nome: 'pinça a aproximar 110→60 px', pinca: [110, 60] });
      v.push({ nome: 'manípulo para a frente 400 ms', manipulo: [0, -1], ms: 400 }, { nome: 'manípulo para trás 400 ms', manipulo: [0, 1], ms: 400 });
      for (const [dy, b] of [[-10, 'Subir'], [10, 'Subir'], [-10, 'Descer'], [10, 'Descer']]) v.push({ nome: `arrasto (0,${dy}) px + «${b === 'Subir' ? '+' : '−'}» 300 ms`, arrasto: [0, dy], botao: b, ms: 300 });
      return v;
    })();
    const grelhaLivre = async (f) => {
      const { G, reGeo, assente } = f;
      const espera = (ms) => new Promise((r) => setTimeout(r, ms));
      const centro = (linha, nome) => { const c = new RegExp(` ${nome}=(\\d+),(\\d+)`).exec(linha || ''); return c ? [Number(c[1]), Number(c[2])] : null; };
      const toque = (tipo, pts) => p.enviar('Input.dispatchTouchEvent', { type: tipo, touchPoints: pts });
      const out = [];
      if (PARTE && PARTE.ate >= VARIACOES.length) throw new Error(`--grelha-parte ${PARTE.de}-${PARTE.ate}: só há ${VARIACOES.length} variações`);
      const daParte = PARTE ? VARIACOES.slice(PARTE.de, PARTE.ate + 1) : VARIACOES;
      const correr = async (entrada, reVolta) => {
        for (const v of daParte) {
          const r = { entrada, variacao: v.nome };
          try {
            const linha0 = f.ultimosCentros();
            const ce = centro(linha0, 'Entrar');
            if (!ce) throw new Error(`sem o centro de «Entrar»: ${linha0}`);
            const dE = p.consola.length;
            await tocarEm(ce[0], ce[1]);
            // Sem esperar o ecrã assente antes do gesto: a câmara livre fica na pose de entrada no próprio toque
            // (`camara_livre.gd` `entrar`, sem animação); o que vale é a medida assente DEPOIS do gesto. No SwiftShader
            // do PC cada espera pelo assente leva 13–30 s (a grelha passava de 2 h).
            await p.esperarConsola(reGeo('.* estado=camara_livre'), 60000, dE);
            const lc = (await p.esperarConsola(/^mestre: abas_css .*Olhar=/, 60000, dE)).texto;
            const ol = centro(lc, 'Olhar');
            r.olhar = ol;
            const dG = p.consola.length;
            if (v.arrasto) {
              await toque('touchStart', [{ x: ol[0], y: ol[1] }]);
              for (let k = 1; k <= 10; k++) { await espera(40); await toque('touchMove', [{ x: ol[0] + (v.arrasto[0] * k) / 10, y: ol[1] + (v.arrasto[1] * k) / 10 }]); }
              await espera(40);
              await toque('touchEnd', []);
            }
            if (v.botao) {
              const cb = centro(lc, v.botao);
              if (!cb) throw new Error(`sem o centro de «${v.botao}»: ${lc}`);
              await espera(300);
              await toque('touchStart', [{ x: cb[0], y: cb[1] }]);
              await espera(v.ms);
              await toque('touchEnd', []);
            }
            if (v.pinca) {
              const pts = (dd) => [{ x: ol[0] - dd / 2, y: ol[1], id: 0 }, { x: ol[0] + dd / 2, y: ol[1], id: 1 }];
              await toque('touchStart', pts(v.pinca[0]));
              for (let k = 1; k <= 15; k++) { await espera(40); await toque('touchMove', pts(v.pinca[0] + ((v.pinca[1] - v.pinca[0]) * k) / 15)); }
              await espera(40);
              await toque('touchEnd', []);
            }
            if (v.manipulo) {
              const cm = centro(lc, 'Manipulo');
              if (!cm) throw new Error(`sem o centro do manípulo: ${lc}`);
              await toque('touchStart', [{ x: cm[0], y: cm[1] }]);
              for (let k = 1; k <= 5; k++) { await espera(20); await toque('touchMove', [{ x: cm[0] + v.manipulo[0] * 6 * k, y: cm[1] + v.manipulo[1] * 6 * k }]); }
              await espera(v.ms);
              await toque('touchEnd', []);
            }
            // a medida depois do gesto: espera-se uma linha nova do ecrã (até 8 s; sem ela, o gesto não mudou a medida)
            // e o ecrã assente.
            let mudou = false;
            if (v.arrasto || v.botao || v.pinca || v.manipulo) {
              try { await p.esperarConsola(reGeo(''), 8000, dG); mudou = true; } catch { mudou = false; }
            }
            r.mudou = mudou;
            r.esperouMs = await assente(dE, reGeo('.* estado=camara_livre'));
            const ls = p.consola.slice(dE).filter((x) => reGeo('.* estado=camara_livre').test(x.texto));
            const m = ler(ls[ls.length - 1].texto);
            Object.assign(r, { vistos: m.vistos, colados: m.colados, escondidos: m.escondidos, foraNomes: m.foraNomes, foraCss: m.foraCss,
              assente: m.assente, aviso: m.aviso, descolados: m.descolados, coladosIds: m.coladosIds, escondidosIds: m.escondidosIds,
              nomesSobreCaixas: m.nomesSobreCaixas, todosColados: Array.isArray(m.descolados) && m.descolados.length === 0 });
            // de volta à câmara do jogo (a mesma entrada para a variação seguinte)
            const cv = centro(f.ultimosCentros(), 'Voltar');
            if (!cv) throw new Error(`sem o centro de «Voltar»: ${f.ultimosCentros()}`);
            const dV = p.consola.length;
            await tocarEm(cv[0], cv[1]);
            // sem esperar a câmara do jogo assente: a próxima entrada na livre não depende dela (a pose de entrada é fixa)
            await p.esperarConsola(reVolta, 60000, dV);
            await p.esperarConsola(/^mestre: abas_css .*Entrar=/, 60000, dV);
          } catch (e) {
            r.erro = e.message;
          }
          out.push(r);
          console.log(`  grelha ${G}, ${entrada}, ${v.nome}: ${r.erro ? 'ERRO ' + r.erro : `à vista ${r.vistos.join('/')}, colados ${r.colados[0]}, escondidos ${r.escondidos}, fora da câmara ${r.foraNomes}, descolados ${JSON.stringify(r.descolados)}${r.mudou === false && v.nome !== VARIACOES[0].nome ? ' (o gesto não mudou a medida)' : ''}`}`);
          if (r.erro) break;
        }
      };
      // as abas visíveis (o estado em que a bateria acaba: «de volta à câmara do jogo»)
      if (!PARTE || PARTE.entrada === 'abas visíveis') await correr('abas visíveis', reGeo('.* estado=abas_visiveis'));
      // WEBGRELHA-6H: uma parte só das abas visíveis acaba aqui (o estado de partida das escondidas é o mesmo: cada
      // variação das visíveis volta à câmara do jogo com as abas visíveis, onde a bateria acabou).
      if (PARTE && PARTE.entrada !== 'abas escondidas') return { variacoes: VARIACOES.length, medidas: out, parte: PARTE };
      // as abas escondidas, e de volta às visíveis (a fase dos cartões começa daí)
      let c = centro(f.ultimosCentros(), 'Encolher');
      let d = p.consola.length;
      await tocarEm(c[0], c[1]);
      await p.esperarConsola(reGeo('.* estado=abas_escondidas'), 20000, d);
      await assente(d, reGeo('.* estado=abas_escondidas'));
      await correr('abas escondidas', reGeo('.* estado=abas_escondidas'));
      c = centro(f.ultimosCentros(), 'Encolher');
      d = p.consola.length;
      await tocarEm(c[0], c[1]);
      await p.esperarConsola(reGeo('.* estado=abas_visiveis'), 20000, d);
      await assente(d, reGeo('.* estado=abas_visiveis'));
      return { variacoes: VARIACOES.length, medidas: out, ...(PARTE ? { parte: PARTE } : {}) };
    };
    const bateria = async (geo, desde, fotos) => {
      const f = ferramentas(geo, desde);
      const { G, reGeo, assente, rasto, criterio, tocarNome } = f;
      // A entrada: a medida desta geometria com o ecrã assente — o critério é o ecrã assente (ao rodar, a câmara
      // reenquadra as figuras); o caminho até lá fica no relatório (`transitoria`, o rasto).
      // APARELHOS-FOLLOWUPS (F1): o rasto conta-se da marca de `desde` (a mesma base das linhas), como em medirDepois.
      const t0 = instanteDe(desde);
      await p.esperarConsola(reGeo(''), 30000, desde);
      const esperouEntrada = await assente(desde, reGeo(''));
      const daGeo = p.consola.slice(desde).filter((x) => reGeo('').test(x.texto));
      const ecra = daGeo[daGeo.length - 1];
      const m0 = ler(ecra.texto);
      if (daGeo.length > 1) m0.transitoria = rasto(daGeo.slice(0, -1), t0);
      m0.esperouMs = esperouEntrada;
      const res = { ...m0, nNomes: m0.vistos[0], nTotal: m0.vistos[1], estados: f.estados };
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
      // filas de uma aba só se medem com ela à vista), as abas escondidas e a câmara livre.
      for (const aba of ABAS) {
        const m = await tocarNome(aba, reGeo(`.* aba=${aba}(\\s|$)`), `aba ${aba}`, false, aba === 'Mesa' ? fotos.mesa : null);
        if (aba === 'Mesa') res.mesa = m;
      }
      await tocarNome('Encolher', reGeo('.* estado=abas_escondidas'), 'abas escondidas (câmara do jogo)', true, fotos.escondidas);
      // FU-1 VOLTA 5 (FU-1): a câmara livre com nomes à vista (LIVRE_COM_NOMES), e de volta às abas escondidas.
      await tocarNome('Entrar', reGeo('.* estado=camara_livre'), LIVRE_COM_NOMES[geo].onde, false, fotos.livreNomes);
      // FU-1 VOLTA 6: em retrato, o olhar arrastado (20,−20) — 2 nomes à vista, todos colados (LIVRE_OLHAR).
      if (geo === 'retrato') await f.arrastarOlhar(LIVRE_OLHAR.arrasto, reGeo('.* estado=camara_livre'), LIVRE_OLHAR.onde, false, fotos.livreOlhar);
      await tocarNome('Voltar', reGeo('.* estado=abas_escondidas'), 'de volta às abas escondidas', true, null);
      await tocarNome('Encolher', reGeo('.* estado=abas_visiveis'), 'abas visíveis outra vez', true, null);
      await tocarNome('Entrar', reGeo('.* estado=camara_livre'), 'câmara livre', false, fotos.livre);
      await tocarNome('Voltar', reGeo('.* estado=abas_visiveis'), 'de volta à câmara do jogo', false, null);
      const vistos = res.estados.map((e) => e.onde);
      conferir(vistos.length === ABAS.length + 6 + (geo === 'retrato' ? 1 : 0), `${G}: a guarda web mediu ${vistos.length} estados (${vistos.join(', ')})`);
      if (GRELHA && (!PARTE || PARTE.geo === geo)) res.grelha = await grelhaLivre(f);
      return res;
    };
    const mRetrato = await bateria('retrato', desdeMestre, { entrar: 'web-05-ecra-do-mestre.png', mesa: 'web-06-mestre-aba-mesa.png',
      escondidas: 'web-07-mestre-abas-escondidas.png', livre: 'web-08-mestre-camara-livre.png', livreNomes: 'web-08b-mestre-camara-livre-com-nomes.png',
      livreOlhar: 'web-08c-mestre-camara-livre-olhar-arrastado.png' });
    relatorio.resultados.mestre = { vista: vistaM.texto, ...mRetrato };
    if (PARTE) relatorio.resultados.mestre.grelhaParte = PARTE;
    // WEBGRELHA-6H: uma parte da grelha salta o que o `web-chromium` já guarda (ver PARTE): a bateria de paisagem nas
    // partes de retrato e, em todas, a fase dos cartões. O resto (os ids das figuras, a porta, os erros) corre igual.
    soAteAGrelha: {
    if (PARTE && PARTE.geo === 'retrato') break soAteAGrelha;
    // ORDEM PAISAGEM: o mesmo celular deitado (640×360 px CSS, DPR 3) — o ecrã volta a arranjar-se e mede-se outra vez,
    // com a mesma bateria. Fail-closed: sem a paisagem no relatório, o passo do CI chumba.
    const desdePaisagem = marca();
    await p.enviar('Emulation.setDeviceMetricsOverride', { width: 640, height: 360, deviceScaleFactor: 3, mobile: true,
      screenOrientation: { type: 'landscapePrimary', angle: 90 } });
    relatorio.resultados.mestre.paisagem = await bateria('paisagem', desdePaisagem, { entrar: 'web-09-mestre-paisagem.png',
      mesa: 'web-10-mestre-paisagem-aba-mesa.png', escondidas: 'web-11-mestre-paisagem-abas-escondidas.png',
      livre: 'web-12-mestre-paisagem-camara-livre.png', livreNomes: 'web-12b-mestre-paisagem-camara-livre-com-nomes.png' });
    if (PARTE) break soAteAGrelha;
    // FU-1 VOLTA 3 (F5/R5): os CARTÕES e o «Escolher outra» dentro da guarda web, pelo caminho de verdade da mesa (sem
    // atalho nenhum no jogo): o Mestre-bot põe o Lobo de bancada no tabuleiro; a Arqueira (a vez é dela; a página saiu
    // do lugar dela para entrar como Mestre) volta como bot e ataca-o com DADOS FÍSICOS (face 1) → o cartão de dados
    // chega ao Mestre da página. O Mestre-bot confirma os dados → o motor falso desta prova dá falha crítica com a
    // face 1 → o cartão de DESGRAÇA (com «Escolher outra»). Mede-se, em paisagem: o cartão de dados, o de desgraça e
    // o «Escolher outra» aberto; depois o celular volta ao retrato com o cartão aberto: o «Escolher outra» aberto, e o
    // cartão de desgraça depois de «Voltar». Cada estado com o mesmo critério dos outros (fora 0, totais, indicador…).
    const cartoes = { estados: [] };
    relatorio.resultados.mestre.cartoes = cartoes;
    try {
      const fp = ferramentas('paisagem', desdePaisagem);
      fp.estados = cartoes.estados;
      let d = marca();
      let lobo = null;
      for (const casa of CASAS_LOBO) {
        try {
          await mestre.comando('MASTER_PLACE', { fichaId: 'lobo-bancada', casa });
          lobo = { casa };
          break;
        } catch {
          /* casa sem passagem ou ocupada: a seguinte */
        }
      }
      if (!lobo) throw new Error(`o Mestre-bot não conseguiu pôr o Lobo em nenhuma de ${JSON.stringify(CASAS_LOBO)}`);
      for (let i = 0; i < 40 && !mestre.criaturas.size; i++) await new Promise((r) => setTimeout(r, 100));
      lobo.figuraId = [...mestre.criaturas].at(-1);
      cartoes.lobo = lobo;
      // A figura nova muda os nomes (4 na cena): espera-se pelo ecrã assente com o total novo antes do cartão.
      await fp.medirDepois(d, fp.reGeo('.* nomes_vistos=\\d+/4 .*cartao=nenhum'), 'com o Lobo posto (sem cartão)', true, null);
      const arq = new BotJogadora({ url: `ws://127.0.0.1:${porta}/ws`, nome: JOGADORAS[1].nome, senha: JOGADORAS[1].senha,
        rotulo: 'arqueira-cartoes', jogar: false });
      arq.ligar();
      for (let i = 0; i < 100 && !(arq.ligado && arq.figura && arq.vez); i++) await new Promise((r) => setTimeout(r, 100));
      cartoes.arqueira = { figura: arq.figura, vez: arq.vez };
      if (!arq.figura || arq.vez !== arq.figura) throw new Error(`a vez não é da Arqueira (${arq.vez} / ${arq.figura})`);
      const intentId = uuidDeterminista('arqueira-cartoes|dados-fisicos');
      const recibo = new Promise((resolver) => {
        const antes = arq.receber.bind(arq);
        arq.receber = (m) => {
          if ((m.type === 'ROOM_RECEIPT' || m.type === 'ROOM_REJECT') && m.intentId === intentId) resolver(m);
          antes(m);
        };
      });
      d = marca();
      arq.ws.send(JSON.stringify({ v: 2, type: 'ROOM_INTENT', roomId: arq.roomId, intentId, revision: arq.revision,
        acao: { tipo: 'atacar', alvoId: lobo.figuraId, arma: 'arco-bancada' }, dadosFisicos: { faces: [1] } }));
      const r1 = await Promise.race([recibo, new Promise((r) => setTimeout(() => r({ estado: 'sem recibo em 10 s' }), 10000))]);
      cartoes.reciboAtaque = r1.estado ?? r1.motivo;
      conferir(r1.estado === 'AGUARDANDO_MESTRE', `Mestre, cartões: o ataque com dados físicos fica à espera do Mestre (${cartoes.reciboAtaque})`);
      await fp.medirDepois(d, fp.reGeo('.* cartao=dados .*escolha=fechada'), 'cartão de dados', true, 'web-13-mestre-paisagem-cartao-dados.png');
      d = marca();
      await mestre.comando('MASTER_CONFIRM_DICE', { intentId, aceitar: true });
      await fp.medirDepois(d, fp.reGeo('.* cartao=desgraca .*escolha=fechada'), 'cartão de desgraça', true, 'web-14-mestre-paisagem-cartao-desgraca.png');
      cartoes.rolouParaEscolher = await fp.rolarAte('Escolher');
      await fp.tocarNome('Escolher', fp.reGeo('.* cartao=desgraca .*escolha=aberta'), '«Escolher outra» aberto', true, 'web-15-mestre-paisagem-escolher-outra.png');
      // O celular de volta ao retrato, com o cartão e a lista abertos.
      const desdeRetrato2 = marca();
      await p.enviar('Emulation.setDeviceMetricsOverride', { width: 360, height: 640, deviceScaleFactor: 3, mobile: true,
        screenOrientation: { type: 'portraitPrimary', angle: 0 } });
      const fr = ferramentas('retrato', desdeRetrato2);
      fr.estados = cartoes.estados;
      await fr.medirDepois(desdeRetrato2, fr.reGeo('.* cartao=desgraca .*escolha=aberta'), 'retrato: «Escolher outra» aberto', false, 'web-16-mestre-retrato-escolher-outra.png');
      // a pega é a parte à vista da própria lista (que rola): os botões dela deixam o dedo rolar (R1)
      cartoes.rolouParaVoltar = await fr.rolarAte('VoltarEscolha', 'ListaEscolha');
      await fr.tocarNome('VoltarEscolha', fr.reGeo('.* cartao=desgraca .*escolha=fechada'), 'retrato: cartão de desgraça', false, 'web-17-mestre-retrato-cartao-desgraca.png');
      // FU-1 VOLTA 4 (D-pinca): a pinça é o ÚLTIMO gesto da guarda — o zoom e o sítio da câmara que ela deixa são os do
      // Mestre (a 1.ª corrida com a pinça a meio da bateria: o zoom voltava a 1,5 só aproximadamente, e em paisagem o
      // «afastar para os nomes», que só corre com o zoom por omissão, deixava de correr nos estados seguintes). Aqui, em
      // retrato com o cartão de desgraça aberto e os nomes à vista; o estado depois dela tem o critério dos outros.
      await fr.pinca(fr.reGeo('.* cartao=desgraca .*escolha=fechada'), 'retrato: pinça com o cartão de desgraça', false, 'web-18-mestre-retrato-pinca.png');
      const nomes = cartoes.estados.map((e) => e.onde);
      conferir(nomes.length === 7, `Mestre, cartões: a guarda web mediu ${nomes.length} estados com cartão (${nomes.join(', ')})`);
      arq.parar();
    } catch (e) {
      conferir(false, 'Mestre, cartões: a fase dos cartões parou: ' + e.message);
    }
    } // soAteAGrelha
    // FU-1 VOLTA 5 (FU-2): quem é cada id (nome, ficha, casa, lugar), para o relatório dizer qual figura descolou.
    relatorio.resultados.mestre.figuras = figurasDaMesa();
    conferir(relatorio.resultados.mestre.figuras && Object.keys(relatorio.resultados.mestre.figuras).length >= 3,
      `Mestre: a vista do Mestre-bot dá os ids das figuras (${JSON.stringify(relatorio.resultados.mestre.figuras)})`);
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
