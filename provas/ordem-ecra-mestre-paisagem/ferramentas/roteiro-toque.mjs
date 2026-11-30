// Roteiro de toque num Chromium sem janela com ecrã de celular (toque verdadeiro do CDP, DPR 3, mobile).
//   node roteiro-toque.mjs --url=<url> --saida=<pasta> --passos=<ficheiro.json> [--w=360 --h=640 --dpr=3 --gpu]
// passos (FU-1 volta 2: também {"tocarNome":"Mesa"}, pelo centro que a consola do Mestre imprime): [{"espera":ms} | {"foto":"nome"} | {"tocar":"#selector"} | {"tocarXY":[x,y]} | {"inserir":"texto"} (o que o
//  teclado do celular faz: Input.insertText, sem keydown) | {"tecla":"Enter"} | {"consola":"regex","ms":n} | {"estado":"nome"}
//  | {"arrastar":[x0,y0,x1,y1,passos]} (um dedo) | {"pinca":[cx,cy,d0,d1,passos]} (dois dedos na horizontal, distância
//  d0 → d1 px CSS) | {"roda":[x,y,dy]} (a roda do rato: rola uma lista)] — FU-1/FU-9 (28/11/2026): mudar o enquadramento
//  da câmara por toque, como o Mestre no celular, e rolar a aba Sala até ao «Gráficos».
// «estado» grava o elemento focado (o teclado do celular só abre com um <input>/<textarea> focado) e o valor dele.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { pathToFileURL } from 'node:url';

const a = Object.fromEntries(process.argv.slice(2).map((x) => /^--([a-z-]+)(?:=(.*))?$/.exec(x)).filter(Boolean).map((m) => [m[1], m[2] ?? true]));
const repo = a.repo || path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..'); // ferramentas -> o repo
const { abrirNavegador } = await import(pathToFileURL(path.join(repo, 'rascunhos/servidor/aparelhos/navegador.mjs')));
const w = Number(a.w || 360), h = Number(a.h || 640), dpr = Number(a.dpr || 3);
const passos = JSON.parse(readFileSync(a.passos, 'utf8'));
mkdirSync(a.saida, { recursive: true });
const esperar = (ms) => new Promise((r) => setTimeout(r, ms));
const t0 = Date.now();
const log = (t) => console.log(`[${((Date.now() - t0) / 1000).toFixed(1).padStart(6)} s] ${t}`);
const nav = await abrirNavegador({ largura: w, altura: h, gpu: Boolean(a.gpu), registo: log });
const p = nav.pagina;
if (!a.pc) {
  await p.enviar('Emulation.setDeviceMetricsOverride', { width: w, height: h, deviceScaleFactor: dpr, mobile: true });
  await p.enviar('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
}
const relatorio = { url: a.url, ecran: [w, h, dpr], passos: [] };
let falhou = false;
const avaliar = async (expr) => (await p.enviar('Runtime.evaluate', { returnByValue: true, expression: expr })).result.value;
const tocar = async (x, y) => {
  await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] });
  await esperar(60);
  await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
};
// --video=<pasta>: grava o ecrã (Page.startScreencast) e marca cada toque com um círculo de ouro (só no vídeo:
// o marcador é posto pelo arnês, não faz parte do jogo). Os fotogramas e a lista de durações vão para <pasta>.
const quadros = [];
if (a.video) {
  mkdirSync(a.video, { recursive: true });
  await p.enviar('Page.addScriptToEvaluateOnNewDocument', { source: `addEventListener('touchstart', (e) => { for (const t of e.changedTouches) {
    const d = document.createElement('div'); d.style.cssText = 'position:fixed;z-index:99999;pointer-events:none;width:44px;height:44px;margin:-22px 0 0 -22px;border-radius:50%;border:3px solid #ffd94d;background:rgba(255,217,77,.35);left:' + t.clientX + 'px;top:' + t.clientY + 'px;transition:opacity .6s';
    document.documentElement.appendChild(d); setTimeout(() => { d.style.opacity = 0; }, 350); setTimeout(() => d.remove(), 1000); } }, true);` });
  p.ouvir((m) => {
    if (m.method !== 'Page.screencastFrame') return;
    const n = String(quadros.length).padStart(5, '0');
    writeFileSync(path.join(a.video, `q${n}.jpg`), Buffer.from(m.params.data, 'base64'));
    quadros.push({ f: `q${n}.jpg`, t: m.params.metadata.timestamp });
    p.enviar('Page.screencastFrameAck', { sessionId: m.params.sessionId }).catch(() => {});
  });
  await p.enviar('Page.startScreencast', { format: 'jpeg', quality: 85, maxWidth: w >= h ? 1280 : 720, maxHeight: w >= h ? 720 : 1280 });
}
if (a.lento) {
  // rede lenta (Mbit/s): o motor (~128 MB) demora a chegar — prova a porta antes de o jogo estar pronto
  await p.enviar('Network.enable');
  const bps = Number(a.lento) * 1e6 / 8;
  await p.enviar('Network.emulateNetworkConditions', { offline: false, latency: 40, downloadThroughput: bps, uploadThroughput: bps });
}
await p.navegar(a.url);
try {
  for (const s of passos) {
    const r = { passo: s };
    if (s.espera) await esperar(s.espera);
    if (s.foto) writeFileSync(path.join(a.saida, s.foto + '.png'), await p.captura());
    if (s.tocar) {
      const c = await avaliar(`(() => { const e = document.querySelector(${JSON.stringify(s.tocar)}); if (!e) return null; const b = e.getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()`);
      if (!c) throw new Error('não há ' + s.tocar);
      r.xy = c.map(Math.round);
      await tocar(c[0], c[1]);
    }
    if (s.tocarXY) await tocar(s.tocarXY[0], s.tocarXY[1]);
    // FU-1 volta 2: {"tocarNome":"Encolher"} — toca no centro que o ecrã do Mestre imprimiu por último
    // («mestre: abas_css … Mesa=x,y … Encolher=x,y Entrar=x,y Voltar=x,y»): o arranjo mudou e as coordenadas fixas não.
    if (s.tocarNome) {
      const linhas = p.consola.filter((c) => /^mestre: abas_css /.test(c.texto));
      const ultima = linhas.length ? linhas[linhas.length - 1].texto : '';
      const c = new RegExp(` ${s.tocarNome}=(\\d+),(\\d+)`).exec(ultima);
      if (!c) throw new Error(`a consola não deu o centro de «${s.tocarNome}»: ${ultima}`);
      r.tocou = [Number(c[1]), Number(c[2])];
      await tocar(r.tocou[0], r.tocou[1]);
    }
    if (s.arrastar) {
      const [x0, y0, x1, y1, n = 12] = s.arrastar;
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: x0, y: y0 }] });
      for (let i = 1; i <= n; i++) {
        await esperar(30);
        await p.enviar('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: x0 + ((x1 - x0) * i) / n, y: y0 + ((y1 - y0) * i) / n }] });
      }
      await esperar(30);
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    }
    if (s.roda) await p.enviar('Input.dispatchMouseEvent', { type: 'mouseWheel', x: s.roda[0], y: s.roda[1], deltaX: 0, deltaY: s.roda[2] });
    if (s.pinca) {
      const [cx, cy, d0, d1, n = 12] = s.pinca;
      const pts = (d) => [{ x: cx - d / 2, y: cy, id: 0 }, { x: cx + d / 2, y: cy, id: 1 }];
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: pts(d0) });
      for (let i = 1; i <= n; i++) {
        await esperar(30);
        await p.enviar('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: pts(d0 + ((d1 - d0) * i) / n) });
      }
      await esperar(30);
      await p.enviar('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    }
    if (s.clicar) { // --pc: o rato
      const c = await avaliar(`(() => { const e = document.querySelector(${JSON.stringify(s.clicar)}); if (!e) return null; const b = e.getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()`);
      if (!c) throw new Error('não há ' + s.clicar);
      r.xy = c.map(Math.round);
      await p.clicar(c[0], c[1]);
    }
    if (s.escrever != null) await p.escrever(s.escrever); // --pc: o teclado físico (keydown tecla a tecla)
    if (s.inserir != null) await p.enviar('Input.insertText', { text: s.inserir });
    if (s.tecla) await p.tecla(s.tecla, s.tecla === 'Enter' ? 13 : 9);
    if (s.consola) r.consola = (await p.esperarConsola(new RegExp(s.consola), s.ms || 30000)).texto;
    if (s.estado) {
      r.estado = await avaliar(`(() => { const e = document.activeElement; return { focado: e ? e.tagName + (e.id ? '#' + e.id : '') + (e.className ? '.' + String(e.className).split(' ')[0] : '') : null,
        teclado_abre: !!e && (e.tagName === 'INPUT' || e.tagName === 'TEXTAREA' || e.isContentEditable),
        tipo: e && e.type, valor_len: e && e.value != null ? e.value.length : null, janela: [innerWidth, innerHeight] }; })()`);
      writeFileSync(path.join(a.saida, s.estado + '.png'), await p.captura());
      // FU-1 volta 2: a medida do ecrã do Mestre que valia nesta foto (a última linha «mestre: ecra retrato»).
      // ORDEM PAISAGEM (29/11/2026): ou «mestre: ecra paisagem» (a mesma medida com o celular deitado).
      const ms = p.consola.filter((c) => /^mestre: ecra (retrato|paisagem) /.test(c.texto));
      if (ms.length) r.medida = ms[ms.length - 1].texto.replace(/ fonte_css=\S+/, '');
    }
    log(JSON.stringify(r));
    relatorio.passos.push(r);
  }
} catch (e) {
  falhou = true;
  relatorio.erro = e.message;
  log('PAROU: ' + e.message);
  writeFileSync(path.join(a.saida, 'onde-parou.png'), await p.captura());
}
if (a.video && quadros.length) {
  try { await p.enviar('Page.stopScreencast'); } catch {}
  // a lista do concat do ffmpeg: cada fotograma dura até ao seguinte (o último 1 s)
  const NL = String.fromCharCode(10);
  const linhas = quadros.map((q, i) => `file '${q.f}'` + NL + `duration ${(i + 1 < quadros.length ? Math.max(0.001, quadros[i + 1].t - q.t) : 1).toFixed(3)}`);
  writeFileSync(path.join(a.video, 'lista.txt'), linhas.join(NL) + NL + `file '${quadros.at(-1).f}'` + NL);
  // inicio_s: o 1.º fotograma em segundos do relógio da consola (`consola[].s`), para as legendas do vídeo
  relatorio.video = { quadros: quadros.length, segundos: Number((quadros.at(-1).t - quadros[0].t).toFixed(2)), inicio_s: Number(((quadros[0].t * 1000 - t0) / 1000).toFixed(2)) };
}
relatorio.consola = p.consola.map((c) => ({ s: Number(((c.t - t0) / 1000).toFixed(2)), texto: c.texto.slice(0, 1200) }));
writeFileSync(path.join(a.saida, 'roteiro.json'), JSON.stringify(relatorio, null, 1));
await nav.fechar();
process.exit(falhou ? 1 : 0);
