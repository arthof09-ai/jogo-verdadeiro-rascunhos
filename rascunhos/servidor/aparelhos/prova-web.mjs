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
//     combate e, em retrato, tem a letra ≥ 13 px CSS, o toque ≥ 44 px CSS e a folha a toda a largura (F1/F2).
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
    const ecra = await p.esperarConsola(/^mestre: ecra retrato /, 30000, desdeMestre);
    const num = (re) => Number((re.exec(ecra.texto) || [])[1]);
    const textoMin = num(/texto_min_css=([\d.]+)/);
    const toqueMin = num(/toque_min_css=([\d.]+)/);
    const folha = (/folha=\[([^\]]*)\]/.exec(ecra.texto) || [, ''])[1].split(',').map(Number);
    // FU-2 / FU-1 (28/11/2026): o `fora` mede os glifos (o texto que passa da borda ou do contentor que o corta, nomes
    // 3D incluídos) e `nomes_sobre_caixas` conta os nomes das figuras que cruzam uma caixa por cima do tabuleiro.
    const foraCss = num(/fora_css=([\d.]+)/);
    const sobre = /nomes_sobre_caixas=(\d+)\/(\d+)/.exec(ecra.texto) || [];
    const nomesSobre = Number(sobre[1]);
    const nNomes = Number(sobre[2]);
    relatorio.resultados.mestre = { vista: vistaM.texto, ecra: ecra.texto, textoMinCss: textoMin, toqueMinCss: toqueMin, folha,
      foraCss, nomesSobreCaixas: nomesSobre, nNomes };
    // FU-8: os limiares exactos — letra ≥ 13,00 e toque ≥ 44,00 px CSS (a consola dá 2 casas); a folha ≥ 95 % de 360
    // (342 px CSS) é o critério declarado.
    conferir(textoMin >= 13, `Mestre em retrato: nenhum texto abaixo de 13 px CSS (menor ${textoMin})`);
    conferir(toqueMin >= 44, `Mestre em retrato: botões/abas com ≥ 44 px CSS (menor ${toqueMin})`);
    conferir(folha[2] >= 360 * 0.95, `Mestre em retrato: a folha usa a largura do ecrã (${folha[2]} de 360 px CSS)`);
    conferir(foraCss <= 0.5, `Mestre em retrato: nenhum texto (glifos) passa da borda ou do contentor (${foraCss} px CSS fora)`);
    conferir(nomesSobre === 0 && nNomes > 0, `Mestre em retrato: nenhum nome de figura cruza uma caixa (${nomesSobre} de ${nNomes})`);
    await new Promise((r) => setTimeout(r, 1500));
    writeFileSync(path.join(saida, 'web-05-ecra-do-mestre.png'), await p.captura());
    // FU-2 (28/11/2026): a fila da aba Mesa («Nome da criatura ou do NPC · 0/64 · Procurar», que deixava o «Procurar»
    // cortado). As filas de uma aba só se medem com ela à vista: toca-se na «Mesa» pelo centro que o ecrã imprime
    // («mestre: abas_css … Mesa=x,y») e lê-se a medida que ele imprime com «aba=Mesa».
    const abasCss = await p.esperarConsola(/^mestre: abas_css /, 15000, desdeMestre);
    const cMesa = / Mesa=(\d+),(\d+)/.exec(abasCss.texto);
    if (!cMesa) throw new Error('a consola não deu o centro da aba Mesa: ' + abasCss.texto);
    const desdeMesa = p.consola.length;
    await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: Number(cMesa[1]), y: Number(cMesa[2]) }] });
    await new Promise((r) => setTimeout(r, 60));
    await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    const ecraMesa = await p.esperarConsola(/^mestre: ecra retrato .* aba=Mesa(\s|$)/, 15000, desdeMesa);
    const numMesa = (re) => Number((re.exec(ecraMesa.texto) || [])[1]);
    const mesa = { ecra: ecraMesa.texto, textoMinCss: numMesa(/texto_min_css=([\d.]+)/), toqueMinCss: numMesa(/toque_min_css=([\d.]+)/),
      foraCss: numMesa(/fora_css=([\d.]+)/) };
    relatorio.resultados.mestre.mesa = mesa;
    conferir(mesa.foraCss <= 0.5, `Mestre em retrato, aba Mesa: nenhum texto (glifos) passa da borda, do contentor ou da barra de rolar (${mesa.foraCss} px CSS fora)`);
    conferir(mesa.textoMinCss >= 13 && mesa.toqueMinCss >= 44, `Mestre em retrato, aba Mesa: letra ≥ 13 e toque ≥ 44 px CSS (${mesa.textoMinCss} / ${mesa.toqueMinCss})`);
    await new Promise((r) => setTimeout(r, 800));
    writeFileSync(path.join(saida, 'web-06-mestre-aba-mesa.png'), await p.captura());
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
