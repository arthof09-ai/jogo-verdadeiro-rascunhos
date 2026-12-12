// FU-1 da ESPERA DO MESTRE: o snapshot do fim da espera só a quem viu o lobby (re-fumo 2, 12/12/2026).
//
// Na nuvem a sala é restaurada a cada 10–15 s de silêncio e o adaptador avisa o núcleo das ligações que sobreviveram
// (`conexaoAberta`). Com o Mestre ligado a espera está armada mas não morde (correcção 2): ninguém vê o lobby. Mesmo
// assim, a primeira mensagem do Mestre depois de cada restauração (o MASTER_VIEW/RESYNC automático do cliente dele)
// desligava a espera e mandava a cada jogadora o snapshot da batalha e as opções outra vez (correcção 1). Inofensivo para
// o estado, mas tráfego e re-desenho escusados (no re-fumo 2: um segundo SNAPSHOT+OPTIONS ~0,5 s depois de cada
// movimento).
//
// FU-1: o fim da espera por presença do Mestre só manda o snapshot e as opções a quem viu o lobby de espera nesta sala
// (ou a quem o núcleo não sabe se está ligado: ver o comentário de `acabarEsperaPorPresencaDoMestre` em nucleo/sala.js).
// Quem viu o lobby continua a receber a batalha e as opções, antes dos eventos da mensagem do Mestre.
//
// Os casos «ninguém viu o lobby» FALHAVAM com o sala.js de d246a9e e passam depois; os de «viu o lobby» passavam antes
// e continuam a passar.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { criarSala } from '../nucleo/sala.js';
import { despejar, montarMesa, rngDeterministico, relogio, fichasDeTeste, INICIATIVA, PIN, SENHAS } from './ajudantes.mjs';
import { criarMotorFalso } from './motor-falso.mjs';

const CONFIG = () => ({
  roomId: 'sala-teste', mapa: { largura: 20, altura: 20 }, iniciativa: INICIATIVA, modoPadrao: 'auto', depurar: true,
  lugares: [
    { papel: 'jogadora', nome: 'Heroína Teste', senha: SENHAS.heroina, fichaId: 'heroina-teste', casa: { x: 2, y: 2 } },
    { papel: 'espectador', nome: 'Visita', senha: SENHAS.espectador },
    { papel: 'mestre', nome: 'Mestre', pin: PIN },
  ],
});

function restaurar(exportado) {
  return criarSala({ motores: criarMotorFalso(), fichas: fichasDeTeste(), rng: rngDeterministico(7), agora: relogio(), config: CONFIG(), restaurarDe: exportado });
}

const lugarDe = (sala, papel) => Object.values(sala.depuracao.estado().lugares).find((s) => s.papel === papel);
const respostaA = (saidas, seatId) => saidas.filter((s) => s.seatId === seatId).map((s) => s.msg);
const reciboDe = (msgs) => msgs.find((x) => x.type === 'ROOM_RECEIPT' || x.type === 'ROOM_REJECT') ?? null;
const snapDe = (msgs) => msgs.find((x) => x.type === 'ROOM_SNAPSHOT');
const tipos = (msgs) => msgs.map((x) => x.type);
let n = 0;
const id = (p) => `${p}-fu1-${++n}`;

function moverHeroina(sala, seatId, destino = { x: 3, y: 2 }) {
  const rev = lugarDe(sala, 'jogadora').revision;
  const msg = { v: 2, roomId: 'sala-teste', type: 'ROOM_INTENT', intentId: id('it'), revision: rev, acao: { tipo: 'mover', destino } };
  despejar('entra', 'heroina', msg);
  return sala.receber(seatId, msg);
}
function mestreMudaClima(sala, seatId) {
  const rev = lugarDe(sala, 'mestre').revision;
  const msg = { v: 2, roomId: 'sala-teste', type: 'MASTER_AMBIENTE', cmdId: id('cmd'), revision: rev, clima: 'nevoeiro' };
  despejar('entra', 'mestre', msg);
  return sala.receber(seatId, msg);
}
const resyncMestre = (sala, M) => sala.receber(M, { v: 2, type: 'ROOM_RESYNC', lastSeq: 0 });
const resync = (sala, seatId) => respostaA(sala.receber(seatId, { v: 2, type: 'ROOM_RESYNC' }), seatId);

function eLobbyVazio(snap) {
  assert.ok(snap, 'há snapshot');
  assert.equal(snap.fase, 'lobby');
  assert.deepEqual(snap.figuras, []);
}
function eBatalha(snap) {
  assert.ok(snap, 'recebe o snapshot da batalha');
  despejar('sai', 'heroina', snap);
  assert.equal(snap.fase, 'combate');
  assert.ok(snap.figuras.length > 0, 'vê as figuras');
}

/**
 * Sessão em combate na vez da heroína (com um espectador) → a sala hiberna e é restaurada do journal. O adaptador avisa
 * o núcleo das ligações que sobreviveram: `mestreLigado` (sim/não), a jogadora e o espectador.
 */
function restaurada({ mestreLigado }) {
  const m = montarMesa({ comEspectador: true });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 6 }], ['lobo-teste', { x: 12, y: 2 }]]);
  const H = lugarDe(m.sala, 'jogadora');
  assert.equal(m.sala.depuracao.estado().vez?.figuraId, H.figuraId, 'a sessão fica na vez da heroína');
  const sala = restaurar(m.sala.exportar());
  const M = lugarDe(sala, 'mestre').seatId;
  const E = lugarDe(sala, 'espectador').seatId;
  if (mestreLigado) sala.conexaoAberta(M);
  sala.conexaoAberta(H.seatId);
  sala.conexaoAberta(E);
  return { sala, H: H.seatId, M, E, figuraH: H.figuraId };
}

// ------------------------------------------------------------------ ninguém viu o lobby: nada de snapshot repetido

test('FU-1: restaurada com o Mestre ligado, ninguém viu o lobby, o Mestre manda uma mensagem — a jogadora não recebe snapshot; só o evento', () => {
  const { sala, H, M, E } = restaurada({ mestreLigado: true });
  const saidas = mestreMudaClima(sala, M);
  const paraEla = respostaA(saidas, H);
  assert.ok(!paraEla.some((x) => x.type === 'ROOM_SNAPSHOT'), 'sem snapshot repetido: ' + tipos(paraEla));
  // Só o que a mensagem do Mestre produz: o evento (o tempo mudou) e, a seguir, as opções que ele refresca. Nada antes.
  assert.equal(paraEla[0]?.type, 'ROOM_EVENT', 'a primeira coisa que lhe chega é o evento do Mestre: ' + tipos(paraEla));
  assert.ok(!respostaA(saidas, E).some((x) => x.type === 'ROOM_SNAPSHOT'), 'nem ao espectador');
});

test('FU-1: o padrão do re-fumo 2 — ela move-se primeiro, o cliente do Mestre faz o RESYNC automático: nenhum snapshot para ela', () => {
  const { sala, H, M } = restaurada({ mestreLigado: true });
  const r = reciboDe(respostaA(moverHeroina(sala, H), H));
  assert.equal(r?.estado, 'APLICADA', JSON.stringify(r));
  const seq = sala.depuracao.journalSeq();
  const saidas = resyncMestre(sala, M);
  assert.equal(sala.depuracao.journalSeq(), seq, 'o fim da espera não escreve no journal');
  assert.deepEqual(respostaA(saidas, H), [], 'nada para a jogadora');
  // A espera caiu na mesma (desarmada): o estado dela é o da batalha e continua a jogar.
  assert.ok(Number.isInteger(lugarDe(sala, 'jogadora').seqEspera), 'o seqEspera é marcado como sempre (V31)');
  eBatalha(snapDe(resync(sala, H)));
  sala.conexaoFechada(M); // a espera desarmada não volta a morder (nem manda o lobby)
  assert.notEqual(snapDe(resync(sala, H)).fase, 'lobby');
});

test('FU-1: várias restaurações seguidas com o Mestre ligado — a jogadora nunca recebe o snapshot do fim da espera', () => {
  const m = montarMesa({ comEspectador: true });
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 6 }], ['lobo-teste', { x: 12, y: 2 }]]);
  let exportado = m.sala.exportar();
  const H = lugarDe(m.sala, 'jogadora').seatId;
  const M = lugarDe(m.sala, 'mestre').seatId;
  for (const destino of [{ x: 3, y: 2 }, { x: 3, y: 3 }]) {
    const sala = restaurar(exportado);
    sala.conexaoAberta(M);
    sala.conexaoAberta(H);
    assert.equal(reciboDe(respostaA(moverHeroina(sala, H, destino), H))?.estado, 'APLICADA');
    assert.ok(!respostaA(resyncMestre(sala, M), H).some((x) => x.type === 'ROOM_SNAPSHOT'));
    exportado = sala.exportar();
  }
});

// ------------------------------------------------------------------ quem viu o lobby: a batalha, como sempre

test('FU-1: quem viu o lobby recebe a batalha e as opções antes do evento; quem não o viu (o espectador) não recebe snapshot', () => {
  // O núcleo não sabe do Mestre (zero ligações) → a espera morde; a jogadora pede o RESYNC e vê o lobby.
  const { sala, H, M, E } = restaurada({ mestreLigado: false });
  eLobbyVazio(snapDe(resync(sala, H)));
  // O Mestre manda uma mensagem (presente): a espera cai.
  const saidas = mestreMudaClima(sala, M);
  const paraEla = respostaA(saidas, H);
  eBatalha(snapDe(paraEla));
  assert.ok(paraEla.some((x) => x.type === 'ROOM_OPTIONS'), 'é a vez dela: recebe as opções');
  const iSnap = paraEla.findIndex((x) => x.type === 'ROOM_SNAPSHOT');
  const iEv = paraEla.findIndex((x) => x.type === 'ROOM_EVENT');
  assert.ok(iEv > iSnap, 'o snapshot chega antes dos eventos novos: ' + tipos(paraEla));
  // O espectador, ligado e calado, nunca viu o lobby: só o evento.
  const paraEle = respostaA(saidas, E);
  assert.ok(!paraEle.some((x) => x.type === 'ROOM_SNAPSHOT'), 'sem snapshot para quem não viu o lobby: ' + tipos(paraEle));
  // E a seguir, nada se repete.
  assert.ok(!respostaA(resyncMestre(sala, M), H).some((x) => x.type === 'ROOM_SNAPSHOT'));
  assert.equal(reciboDe(respostaA(moverHeroina(sala, H), H))?.estado, 'APLICADA');
});

test('FU-1: quem viu o lobby e já recebeu a batalha pela volta da ligação do Mestre (correcção 2) não a recebe outra vez com a mensagem dele', () => {
  const { sala, H, M } = restaurada({ mestreLigado: true });
  sala.conexaoFechada(M); // a espera volta a morder: ela recebe o lobby
  eLobbyVazio(snapDe(resync(sala, H)));
  // Correcção 2, intacta: ela sai do lobby (a fase é a pausa E-C4 da queda do Mestre).
  const snap = snapDe(respostaA(sala.conexaoAberta(M), H));
  assert.ok(snap && snap.fase !== 'lobby' && snap.figuras.length > 0, 'sai do lobby');
  const paraEla = respostaA(mestreMudaClima(sala, M), H);
  assert.ok(!paraEla.some((x) => x.type === 'ROOM_SNAPSHOT'), 'sem segundo snapshot: ' + tipos(paraEla));
});

test('FU-1: quem viu o lobby mas tem a ligação fechada no núcleo não recebe; ao voltar (ROOM_JOIN) recebe a batalha', () => {
  const { sala, H, M } = restaurada({ mestreLigado: false });
  eLobbyVazio(snapDe(resync(sala, H)));
  sala.conexaoFechada(H);
  assert.ok(!respostaA(mestreMudaClima(sala, M), H).some((x) => x.type === 'ROOM_SNAPSHOT'));
  const rh = sala.entrar({ v: 2, type: 'ROOM_JOIN', papel: 'jogadora', nome: 'Heroína Teste', senha: SENHAS.heroina }, { ip: '10.0.9.5' });
  assert.equal(rh.ok, true);
  eBatalha(snapDe(rh.mensagens));
});
