// Plano 2, F3 item 5 (ordem F3 núcleo, item 3): o CONTADOR DE VANTAGEM/DESVANTAGEM (DESENHO-CONTADOR-VD-v2.md).
// REGRA: sem node:*.
//
// Uma só matemática (desenho §7.1): as fontes vêm da MESMA função que monta o contexto que vai ao motor
// (sala.js `camposVD`); aqui só se juntam em números para a caixa — o cliente não soma nada (P2 §A1.2).
//  - MOSTRA (§6, EM-VD-18): a soma inteira das fontes e o líquido depois da anulação 1×1, SEM tecto.
//  - APLICA: a P-VD-1 foi respondida «usam-se todas, sem tecto» (questionário de 17/11, Q1; desenho §9).
// Só níveis DELA (§3, §5.3): nunca CA, RD, Vida ou níveis de outra figura.

/** As fontes que a caixa sabe nomear e o lado de cada uma. As palavras do mundo (§5.2) são do cliente (apresentação). */
export const FONTES_VD = Object.freeze({
  caida: Object.freeze({ lado: 'desvantagem' }),
  fraca: Object.freeze({ lado: 'desvantagem' }),
  corpoPartido: Object.freeze({ lado: 'desvantagem' }),
  elevado: Object.freeze({ lado: 'vantagem' }),
  flanco: Object.freeze({ lado: 'vantagem' }),
  oportunidade: Object.freeze({ lado: 'vantagem' }),
});

/**
 * A caixa, a partir das fontes [{fonte, niveis}] (as de `camposVD`).
 * @returns {{estado:'neutro'|'vantagem'|'desvantagem', numero:number, liquido:number, vantagem:number,
 *   desvantagem:number, anula:number, fontes:Array<{fonte:string, lado:string, niveis:number}>}}
 */
export function contadorVD(fontes) {
  const lista = [];
  let vantagem = 0;
  let desvantagem = 0;
  for (const f of Array.isArray(fontes) ? fontes : []) {
    const def = FONTES_VD[f?.fonte];
    if (!def || !Number.isSafeInteger(f.niveis) || f.niveis <= 0) continue; // fonte sem nome não entra (falha fechada)
    if (def.lado === 'vantagem') vantagem += f.niveis;
    else desvantagem += f.niveis;
    lista.push({ fonte: f.fonte, lado: def.lado, niveis: f.niveis });
  }
  const liquido = vantagem - desvantagem;
  return {
    estado: liquido > 0 ? 'vantagem' : liquido < 0 ? 'desvantagem' : 'neutro',
    numero: Math.abs(liquido),
    liquido,
    vantagem,
    desvantagem,
    // «a Vantagem 2 anula 2 da Desvantagem 6» (§5.2): só quando há os dois lados.
    anula: Math.min(vantagem, desvantagem),
    fontes: lista,
  };
}
