// ESPERA DO MESTRE com o Mestre PRESENTE (defeito medido no fumo do passo 7, 12/12/2026).
//
// Na nuvem a sala (Durable Object) hiberna ao fim de poucos segundos sem mensagens e é RESTAURADA do journal à
// mensagem seguinte. Os sockets sobrevivem à hibernação: o Mestre continua ligado e não volta a fazer ROOM_JOIN.
// Antes desta correcção a espera da ordem 22 (17-2) só caía com um ROOM_JOIN do Mestre, por isso a jogadora ficava
// presa no lobby vazio («Ainda não é a sua vez.» = fora_da_vez) com o Mestre ali, a jogar.
//
// Correcção: qualquer mensagem válida do lugar do Mestre (não só o ROOM_JOIN) diz «o Mestre está presente» e desliga a
// espera; quem está na sala de espera recebe logo a batalha (snapshot + opções). O Mestre verdadeiramente ausente
// continua a segurar a espera (o comportamento da ordem 22, intacto).
//
// Os testes «Mestre presente» FALHAVAM com o sala.js de f654c7c e passam depois; os de «Mestre ausente» passavam antes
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
    { papel: 'mestre', nome: 'Mestre', pin: PIN },
  ],
});

/** A sala acordada da hibernação: restaurada do journal exportado (o que o adaptador da nuvem faz). */
function restaurar(exportado) {
  return criarSala({ motores: criarMotorFalso(), fichas: fichasDeTeste(), rng: rngDeterministico(7), agora: relogio(), config: CONFIG(), restaurarDe: exportado });
}

/** Sessão em combate, deixada na vez da heroína, com os dois lugares ligados (como no fumo). */
function sessaoEmCombate() {
  const m = montarMesa();
  m.entrarTodos();
  m.iniciarCombate([['orc-teste', { x: 2, y: 6 }], ['lobo-teste', { x: 12, y: 2 }]]);
  return m;
}

const lugarDe = (sala, papel) => Object.values(sala.depuracao.estado().lugares).find((s) => s.papel === papel);
const respostaA = (saidas, seatId) => saidas.filter((s) => s.seatId === seatId).map((s) => s.msg);
const reciboDe = (msgs) => msgs.find((x) => x.type === 'ROOM_RECEIPT' || x.type === 'ROOM_REJECT') ?? null;
let n = 0;
const id = (p) => `${p}-esp-${++n}`;

/** A intenção «mover» da heroína (casa livre ao lado), com a revisão que ela tem na sala. */
function moverHeroina(sala, seatId, destino = { x: 3, y: 2 }) {
  const rev = lugarDe(sala, 'jogadora').revision;
  const msg = { v: 2, roomId: 'sala-teste', type: 'ROOM_INTENT', intentId: id('it'), revision: rev, acao: { tipo: 'mover', destino } };
  despejar('entra', 'heroina', msg);
  return sala.receber(seatId, msg);
}

/** Uma mensagem válida e corrente do Mestre a jogar: mudar o tempo (o que o fumo tentou e «caiu na espera»). */
function mestreMudaClima(sala, seatId) {
  const rev = lugarDe(sala, 'mestre').revision;
  const msg = { v: 2, roomId: 'sala-teste', type: 'MASTER_AMBIENTE', cmdId: id('cmd'), revision: rev, clima: 'nevoeiro' };
  despejar('entra', 'mestre', msg);
  return sala.receber(seatId, msg);
}

function eLobbyVazio(snap) {
  assert.ok(snap, 'há snapshot');
  assert.equal(snap.fase, 'lobby');
  assert.deepEqual(snap.figuras, []);
}

function eBatalha(snap) {
  assert.ok(snap, 'a jogadora recebe o snapshot da batalha');
  despejar('sai', 'heroina', snap);
  assert.equal(snap.fase, 'combate', 'sai do lobby vazio para a batalha');
  assert.ok(snap.figuras.length > 0, 'vê as figuras');
  assert.ok(snap.propria, 'e a ficha dela');
}

/**
 * Prepara o cenário do fumo: sessão em combate na vez da heroína, a sala hiberna e acorda restaurada. Os sockets dos
 * dois sobreviveram — nenhum faz ROOM_JOIN. `adaptadorReligaSockets`: o adaptador da nuvem diz ao núcleo que as
 * ligações sobreviventes existem (conexaoAberta) ou não diz nada (conexões desconhecidas). Os dois têm de funcionar.
 */
function acordarComOsDoisLigados({ adaptadorReligaSockets }) {
  const m = sessaoEmCombate();
  const heroina = lugarDe(m.sala, 'jogadora');
  const mestre = lugarDe(m.sala, 'mestre');
  assert.equal(m.sala.depuracao.estado().vez?.figuraId, heroina.figuraId, 'a sessão fica na vez da heroína');
  const sala = restaurar(m.sala.exportar());
  assert.equal(sala.depuracao.estado().fase, 'combate');
  if (adaptadorReligaSockets) {
    sala.conexaoAberta(mestre.seatId);
    sala.conexaoAberta(heroina.seatId);
  }
  return { sala, H: heroina.seatId, M: mestre.seatId, figuraH: heroina.figuraId };
}

// ------------------------------------------------------------------ o defeito, tal como o fumo o viu

for (const adaptadorReligaSockets of [true, false]) {
  const rotulo = adaptadorReligaSockets ? 'adaptador religa os sockets' : 'adaptador não diz nada ao núcleo';

  // Correcção 2 (espera-mestre-ligado.test.mjs): com o adaptador a religar os sockets o Mestre está LIGADO no núcleo e a
  // espera não morde — a jogadora que fala primeiro já joga. «Ainda espera» só vale quando o núcleo não sabe do Mestre.
  if (!adaptadorReligaSockets) test(`espera (Mestre presente, ${rotulo}): a jogadora fala primeiro → ainda espera; o Mestre manda uma mensagem → a espera cai e ela joga`, () => {
    const { sala, H, M, figuraH } = acordarComOsDoisLigados({ adaptadorReligaSockets });

    // A jogadora fala primeiro depois do acordar: o Mestre ainda não deu sinal → sala de espera (ordem 22, intacta).
    const antes = respostaA(moverHeroina(sala, H), H);
    assert.equal(reciboDe(antes)?.motivo, 'fora_da_vez', 'sem sinal do Mestre, a espera mantém-se');
    const rs = respostaA(sala.receber(H, { v: 2, type: 'ROOM_RESYNC', lastSeq: 0 }), H);
    eLobbyVazio(rs.find((x) => x.type === 'ROOM_SNAPSHOT'));

    // O Mestre, ligado o tempo todo, manda uma mensagem válida (sem ROOM_JOIN): está presente → a espera cai.
    const saidas = mestreMudaClima(sala, M);
    const paraEla = respostaA(saidas, H);
    eBatalha(paraEla.find((x) => x.type === 'ROOM_SNAPSHOT'));
    assert.ok(paraEla.some((x) => x.type === 'ROOM_OPTIONS'), 'é a vez dela: recebe as opções');
    assert.ok(paraEla.some((x) => x.type === 'ROOM_EVENT'), 'e o evento do Mestre (o tempo mudou) chega-lhe');
    const iSnap = paraEla.findIndex((x) => x.type === 'ROOM_SNAPSHOT');
    const iEv = paraEla.findIndex((x) => x.type === 'ROOM_EVENT');
    assert.ok(iSnap < iEv, 'o snapshot chega antes dos eventos novos');

    // A jogadora joga: move, sem fora_da_vez, e recebe os eventos.
    const depois = respostaA(moverHeroina(sala, H), H);
    const r = reciboDe(depois);
    assert.equal(r?.type, 'ROOM_RECEIPT', 'a intenção é aceite: ' + JSON.stringify(r));
    assert.equal(r.estado, 'APLICADA');
    assert.ok(depois.some((x) => x.type === 'ROOM_EVENT'), 'recebe os eventos do movimento');
    const fig = sala.depuracao.estado().figuras[figuraH];
    assert.deepEqual({ x: fig.x ?? fig.casa?.x, y: fig.y ?? fig.casa?.y }, { x: 3, y: 2 }, 'a heroína moveu-se');

    // O RESYNC dela também já é o da batalha.
    const rs2 = respostaA(sala.receber(H, { v: 2, type: 'ROOM_RESYNC', lastSeq: 0 }), H);
    assert.ok(rs2.some((x) => x.type === 'ROOM_EVENT'), 'o fluxo da batalha');
  });

  test(`espera (Mestre presente, ${rotulo}): o Mestre fala primeiro depois do acordar → a jogadora joga logo`, () => {
    const { sala, H, M } = acordarComOsDoisLigados({ adaptadorReligaSockets });
    const paraEla = respostaA(mestreMudaClima(sala, M), H);
    // Primeiro a jogada (é o que o fumo viu: «Ainda não é a sua vez.»), depois o snapshot que a tira do lobby.
    const r = reciboDe(respostaA(moverHeroina(sala, H), H));
    assert.equal(r?.motivo, undefined, 'sem fora_da_vez com o Mestre presente');
    assert.equal(r?.estado, 'APLICADA', 'move: ' + JSON.stringify(r));
    // FU-1: com o adaptador a religar os sockets ela nunca viu o lobby (a espera não mordeu: correcção 2) e já tem a
    // batalha no ecrã — o fim da espera não lhe repete o snapshot. Sem aviso do adaptador o núcleo não sabe: recebe.
    if (adaptadorReligaSockets) assert.ok(!paraEla.some((x) => x.type === 'ROOM_SNAPSHOT'), 'FU-1: sem snapshot repetido');
    else eBatalha(paraEla.find((x) => x.type === 'ROOM_SNAPSHOT'));
  });
}

// FU-1: estes dois corriam na variante «adaptador religa os sockets», onde a jogadora nunca vê o lobby e por isso já não
// recebe o snapshot do fim da espera (espera-mestre-snapshot-lobby.test.mjs). Passaram para a variante em que o núcleo
// não sabe das ligações, onde o snapshot continua a sair; o que afirmam não mudou.
test('espera (Mestre presente): mesmo uma mensagem do Mestre só de leitura (RESYNC) prova que ele está lá', () => {
  const { sala, H, M } = acordarComOsDoisLigados({ adaptadorReligaSockets: false });
  // Um RESYNC do Mestre (o cliente dele pede-o ao voltar do segundo plano): não escreve nada, mas é o Mestre.
  const seq = sala.depuracao.journalSeq();
  const saidas = sala.receber(M, { v: 2, type: 'ROOM_RESYNC', lastSeq: 0 });
  assert.equal(sala.depuracao.journalSeq(), seq, 'o fim da espera não escreve eventos no journal');
  eBatalha(respostaA(saidas, H).find((x) => x.type === 'ROOM_SNAPSHOT'));
  assert.equal(reciboDe(respostaA(moverHeroina(sala, H), H))?.estado, 'APLICADA');
});

test('espera (Mestre presente): o fim da espera sai uma só vez; as mensagens seguintes do Mestre não repetem o snapshot', () => {
  const { sala, H, M } = acordarComOsDoisLigados({ adaptadorReligaSockets: false });
  assert.ok(respostaA(mestreMudaClima(sala, M), H).some((x) => x.type === 'ROOM_SNAPSHOT'));
  const segunda = respostaA(sala.receber(M, { v: 2, type: 'ROOM_RESYNC', lastSeq: 0 }), H);
  assert.ok(!segunda.some((x) => x.type === 'ROOM_SNAPSHOT'), 'nada de snapshot repetido para a jogadora');
});

// ------------------------------------------------------------------ controlo: o Mestre ausente continua a segurar a espera

test('espera (Mestre AUSENTE): a sala restaurada sem o Mestre não anda sozinha até ele voltar (ordem 22 intacta)', () => {
  const m = sessaoEmCombate();
  const H = lugarDe(m.sala, 'jogadora').seatId;
  const sala = restaurar(m.sala.exportar());
  const seq = sala.depuracao.journalSeq();
  // Só a jogadora está ligada; o Mestre não manda nada. Tudo o que ela faz continua na sala de espera.
  sala.conexaoAberta(H);
  for (let i = 0; i < 3; i++) {
    assert.equal(reciboDe(respostaA(moverHeroina(sala, H), H))?.motivo, 'fora_da_vez', 'tentativa ' + (i + 1));
    const rs = respostaA(sala.receber(H, { v: 2, type: 'ROOM_RESYNC', lastSeq: 0 }), H);
    eLobbyVazio(rs.find((x) => x.type === 'ROOM_SNAPSHOT'));
    assert.ok(!rs.some((x) => x.type === 'ROOM_EVENT' || x.type === 'ROOM_OPTIONS'));
  }
  // Mensagens que NÃO são válidas do lugar do Mestre não contam: lugar inexistente, protocolo errado, sala errada.
  sala.receber('lugar-que-nao-existe', { v: 2, type: 'MASTER_PAUSE', cmdId: 'c-x', revision: 0 });
  const M = lugarDe(sala, 'mestre').seatId;
  sala.receber(M, { v: 1, type: 'ROOM_RESYNC', lastSeq: 0 });
  sala.receber(M, { v: 2, roomId: 'outra-sala', type: 'ROOM_RESYNC', lastSeq: 0 });
  sala.receber(M, 'não é objecto');
  assert.equal(reciboDe(respostaA(moverHeroina(sala, H), H))?.motivo, 'fora_da_vez', 'mensagens inválidas não acabam a espera');
  assert.equal(sala.depuracao.estado().fase, 'combate');
  assert.equal(sala.depuracao.journalSeq(), seq, 'a batalha não andou');

  // O Mestre volta (ROOM_JOIN, como sempre): a espera cai e a jogadora recebe a batalha.
  const rm = sala.entrar({ v: 2, type: 'ROOM_JOIN', papel: 'mestre', pin: PIN }, { ip: '10.0.9.2' });
  assert.equal(rm.ok, true);
  sala.conexaoAberta(rm.seatId);
  eBatalha(respostaA(rm.saidas, H).find((x) => x.type === 'ROOM_SNAPSHOT'));
  assert.equal(reciboDe(respostaA(moverHeroina(sala, H), H))?.estado, 'APLICADA');
});

test('espera (controlo): o Mestre ligado e a jogadora fora — quando ela entra depois da mensagem do Mestre, vê a batalha', () => {
  const m = sessaoEmCombate();
  const sala = restaurar(m.sala.exportar());
  const M = lugarDe(sala, 'mestre').seatId;
  sala.conexaoAberta(M);
  mestreMudaClima(sala, M);
  const rh = sala.entrar({ v: 2, type: 'ROOM_JOIN', papel: 'jogadora', nome: 'Heroína Teste', senha: SENHAS.heroina }, { ip: '10.0.9.3' });
  assert.equal(rh.ok, true);
  eBatalha(rh.mensagens.find((x) => x.type === 'ROOM_SNAPSHOT'));
});

test('espera (controlo): a ligação da jogadora que o núcleo sabe fechada não recebe o snapshot; ao voltar, recebe a batalha', () => {
  const { sala, H, M } = acordarComOsDoisLigados({ adaptadorReligaSockets: true });
  sala.conexaoFechada(H);
  const saidas = mestreMudaClima(sala, M);
  assert.ok(!respostaA(saidas, H).some((x) => x.type === 'ROOM_SNAPSHOT'), 'sem snapshot para quem está fechado');
  const rh = sala.entrar({ v: 2, type: 'ROOM_JOIN', papel: 'jogadora', nome: 'Heroína Teste', senha: SENHAS.heroina }, { ip: '10.0.9.4' });
  assert.equal(rh.ok, true);
  eBatalha(rh.mensagens.find((x) => x.type === 'ROOM_SNAPSHOT'));
});
