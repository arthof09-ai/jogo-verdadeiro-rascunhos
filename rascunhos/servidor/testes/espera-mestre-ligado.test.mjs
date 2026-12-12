// ESPERA DO MESTRE com o Mestre LIGADO no núcleo (correcção 2; fumo repetido de 12/12/2026, 14:52–15:23).
//
// Na nuvem a sala é restaurada ao fim de 10–15 s sem mensagens, e cada restauração voltava a armar a espera da ordem 22
// (17-2). Com a correcção 1 a espera só caía com a primeira mensagem do Mestre: a jogadora que agia primeiro (a que
// pensa antes de jogar) recebia `fora_da_vez` e o lobby vazio outra vez, com o Mestre ligado.
//
// Correcção 2: a espera só morde enquanto o lugar do Mestre não tiver NENHUMA ligação aberta no núcleo
// (`conexaoAberta`/`conexaoFechada`, que o adaptador chama para os sockets que sobrevivem). A restauração continua a
// armá-la; o ROOM_JOIN do Mestre e a mensagem dele continuam a desligá-la de vez; a última ligação do Mestre a fechar
// fá-la morder outra vez.
//
// Os casos «restaurada com o Mestre ligado» FALHAVAM com o sala.js de 91c80f6 e passam depois.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { criarSala } from '../nucleo/sala.js';
import { despejar, montarMesa, rngDeterministico, relogio, fichasDeTeste, INICIATIVA, PIN, SENHAS } from './ajudantes.mjs';
import { criarMotorFalso } from './motor-falso.mjs';

const CONFIG = () => ({
  roomId: 'sala-teste', mapa: { largura: 20, altura: 20 }, iniciativa: INICIATIVA, modoPadrao: 'auto', depurar: true,
  lugares: [
    { papel: 'jogadora', nome: 'Heroína Teste', senha: SENHAS.heroina, fichaId: 'heroina-teste', casa: { x: 2, y: 2 } },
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
let n = 0;
const id = (p) => `${p}-lig-${++n}`;

function moverHeroina(sala, seatId, destino = { x: 3, y: 2 }) {
  const rev = lugarDe(sala, 'jogadora').revision;
  const msg = { v: 2, roomId: 'sala-teste', type: 'ROOM_INTENT', intentId: id('it'), revision: rev, acao: { tipo: 'mover', destino } };
  despejar('entra', 'heroina', msg);
  return sala.receber(seatId, msg);
}
/** RESYNC sem lastSeq: a resposta é sempre um snapshot (o da batalha, ou o lobby se estiver na espera). */
const resync = (sala, seatId) => respostaA(sala.receber(seatId, { v: 2, type: 'ROOM_RESYNC' }), seatId);

function eLobbyVazio(snap) {
  assert.ok(snap, 'há snapshot');
  assert.equal(snap.fase, 'lobby');
  assert.deepEqual(snap.figuras, []);
}
function eBatalha(snap) {
  assert.ok(snap, 'a jogadora recebe o snapshot da batalha');
  despejar('sai', 'heroina', snap);
  assert.equal(snap.fase, 'combate');
  assert.ok(snap.figuras.length > 0, 'vê as figuras');
  assert.ok(snap.propria, 'e a ficha dela');
}
function jogaBem(sala, H, figuraH) {
  const r = reciboDe(respostaA(moverHeroina(sala, H), H));
  assert.equal(r?.type, 'ROOM_RECEIPT', 'a intenção é aceite: ' + JSON.stringify(r));
  assert.equal(r.estado, 'APLICADA');
  const fig = sala.depuracao.estado().figuras[figuraH];
  assert.deepEqual({ x: fig.x ?? fig.casa?.x, y: fig.y ?? fig.casa?.y }, { x: 3, y: 2 }, 'a heroína moveu-se');
}
function emEspera(sala, H) {
  assert.equal(reciboDe(respostaA(moverHeroina(sala, H), H))?.motivo, 'fora_da_vez', 'a jogada é recusada (espera)');
  const rs = resync(sala, H);
  eLobbyVazio(snapDe(rs));
  assert.ok(!rs.some((x) => x.type === 'ROOM_EVENT' || x.type === 'ROOM_OPTIONS'), 'nada da batalha');
}

/**
 * Sessão em combate na vez da heroína → a sala hiberna e é restaurada do journal. O adaptador avisa o núcleo das
 * ligações que sobreviveram: `ligacoesMestre` do Mestre (0, 1 ou 2 aparelhos) e uma da jogadora.
 */
function restauradaCom({ ligacoesMestre }) {
  const m = montarMesa();
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 6 }], ['lobo-teste', { x: 12, y: 2 }]]);
  const heroina = lugarDe(m.sala, 'jogadora');
  const mestre = lugarDe(m.sala, 'mestre');
  assert.equal(m.sala.depuracao.estado().vez?.figuraId, heroina.figuraId, 'a sessão fica na vez da heroína');
  const sala = restaurar(m.sala.exportar());
  assert.equal(sala.depuracao.estado().fase, 'combate');
  for (let i = 0; i < ligacoesMestre; i++) assert.deepEqual(sala.conexaoAberta(mestre.seatId), []);
  sala.conexaoAberta(heroina.seatId);
  return { sala, H: heroina.seatId, M: mestre.seatId, figuraH: heroina.figuraId };
}

// ------------------------------------------------------------------ o caso do fumo repetido: a jogadora fala primeiro

test('espera (Mestre ligado): restaurada com o Mestre ligado, a jogadora joga primeiro — intenção APLICADA, sem mensagem do Mestre', () => {
  const { sala, H, M, figuraH } = restauradaCom({ ligacoesMestre: 1 });
  const seq = sala.depuracao.journalSeq();
  const saidas = moverHeroina(sala, H);
  const r = reciboDe(respostaA(saidas, H));
  assert.notEqual(r?.motivo, 'fora_da_vez', 'o Mestre está ligado: não há espera');
  assert.equal(r?.estado, 'APLICADA', JSON.stringify(r));
  assert.ok(respostaA(saidas, H).some((x) => x.type === 'ROOM_EVENT'), 'recebe os eventos do movimento');
  assert.ok(sala.depuracao.journalSeq() > seq, 'a batalha andou');
  const fig = sala.depuracao.estado().figuras[figuraH];
  assert.deepEqual({ x: fig.x ?? fig.casa?.x, y: fig.y ?? fig.casa?.y }, { x: 3, y: 2 });
  // O RESYNC dela devolve a batalha; e o Mestre, que não disse nada, recebeu o que aconteceu.
  eBatalha(snapDe(resync(sala, H)));
  assert.ok(respostaA(saidas, M).some((x) => x.type === 'ROOM_EVENT'), 'o Mestre vê o movimento');
});

test('espera (Mestre ligado): restaurada com o Mestre ligado, o RESYNC é a primeira mensagem dela — snapshot da batalha e opções', () => {
  const { sala, H, figuraH } = restauradaCom({ ligacoesMestre: 1 });
  const rs = resync(sala, H);
  eBatalha(snapDe(rs));
  assert.ok(rs.some((x) => x.type === 'ROOM_OPTIONS'), 'é a vez dela: recebe as opções');
  jogaBem(sala, H, figuraH);
});

test('espera (Mestre ligado): várias restaurações seguidas (hibernação a cada 10–15 s) — ela joga sempre primeiro, nunca fora_da_vez', () => {
  const m = montarMesa();
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 6 }], ['lobo-teste', { x: 12, y: 2 }]]);
  let exportado = m.sala.exportar();
  const H = lugarDe(m.sala, 'jogadora').seatId;
  const M = lugarDe(m.sala, 'mestre').seatId;
  for (const destino of [{ x: 3, y: 2 }, { x: 3, y: 3 }]) {
    const sala = restaurar(exportado);
    sala.conexaoAberta(M);
    sala.conexaoAberta(H);
    eBatalha(snapDe(resync(sala, H)));
    const r = reciboDe(respostaA(moverHeroina(sala, H, destino), H));
    assert.equal(r?.estado, 'APLICADA', JSON.stringify(r));
    exportado = sala.exportar();
  }
});

// ------------------------------------------------------------------ a espera volta a morder quando o Mestre sai

test('espera (Mestre ligado): restaurada com o Mestre ligado e a ligação dele fecha — a jogadora volta à espera (recebe o lobby)', () => {
  const { sala, H, M, figuraH } = restauradaCom({ ligacoesMestre: 1 });
  eBatalha(snapDe(resync(sala, H)));
  const saidas = sala.conexaoFechada(M);
  // A sala de espera é-lhe dita logo (a batalha que ela via desaparece) e o anúncio da pausa não lhe chega.
  const paraEla = respostaA(saidas, H);
  eLobbyVazio(snapDe(paraEla));
  assert.ok(!paraEla.some((x) => x.type === 'ROOM_PAUSED' || x.type === 'ROOM_EVENT'), 'nada da batalha na sala de espera');
  emEspera(sala, H);

  // O Mestre volta (ROOM_JOIN, como sempre): a espera cai de vez e ela recebe a batalha e joga.
  const rm = sala.entrar({ v: 2, type: 'ROOM_JOIN', papel: 'mestre', pin: PIN }, { ip: '10.0.9.2' });
  assert.equal(rm.ok, true);
  sala.conexaoAberta(rm.seatId);
  const snap = snapDe(respostaA(rm.saidas, H));
  assert.ok(snap, 'recebe a batalha quando o Mestre volta');
  assert.ok(['combate', 'pausa'].includes(snap.fase), snap.fase);
  assert.ok(snap.figuras.length > 0);
  sala.receber(rm.seatId, { v: 2, type: 'ROOM_RESYNC', lastSeq: 0 }); // E-C4: a pausa da queda retoma com o RESYNC do Mestre
  jogaBem(sala, H, figuraH);
});

test('espera (Mestre ligado): o Mestre cai e volta só com a ligação (sem ROOM_JOIN nem mensagem) — a jogadora recebe a batalha', () => {
  const { sala, H, M } = restauradaCom({ ligacoesMestre: 1 });
  sala.conexaoFechada(M);
  emEspera(sala, H);
  const saidas = sala.conexaoAberta(M);
  const paraEla = respostaA(saidas, H);
  const snap = snapDe(paraEla);
  assert.ok(snap, 'sai do lobby');
  assert.ok(['combate', 'pausa'].includes(snap.fase), snap.fase);
  assert.ok(snap.figuras.length > 0);
  assert.notEqual(snapDe(resync(sala, H)).fase, 'lobby', 'o RESYNC dela já não é o lobby');
});

// ------------------------------------------------------------------ sem o Mestre: a espera de sempre

test('espera (Mestre ligado): restaurada SEM o Mestre — espera como na ordem 22, e a restauração não manda nada a ninguém', () => {
  const { sala, H } = restauradaCom({ ligacoesMestre: 0 });
  const seq = sala.depuracao.journalSeq();
  for (let i = 0; i < 3; i++) emEspera(sala, H);
  assert.equal(sala.depuracao.journalSeq(), seq, 'a batalha não andou');
});

// ------------------------------------------------------------------ o Mestre em dois aparelhos

test('espera (Mestre ligado): o Mestre em dois aparelhos — fechar um não arma a espera; fechar os dois, arma', () => {
  const { sala, H, M, figuraH } = restauradaCom({ ligacoesMestre: 2 });
  const primeira = sala.conexaoFechada(M);
  assert.ok(!respostaA(primeira, H).some((x) => x.type === 'ROOM_SNAPSHOT'), 'fechar uma ligação não manda o lobby');
  eBatalha(snapDe(resync(sala, H)));
  jogaBem(sala, H, figuraH);

  const segunda = sala.conexaoFechada(M);
  eLobbyVazio(snapDe(respostaA(segunda, H)));
  emEspera(sala, H);
});
