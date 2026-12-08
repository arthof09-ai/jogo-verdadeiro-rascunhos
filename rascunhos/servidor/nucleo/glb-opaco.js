// Volta de Código 7, item 1 (conferência da Volta 4): o canal do `visual.glb` fecha-se ANTES de haver GLB.
// O texto de `visual.glb` vai verbatim à jogadora (projecao.js visualDaFigura). Um caminho como
// `res://…/nie-li.glb` diria a quem joga a identidade de uma figura escondida atrás de um `nomePublico`.
// Regra: o GLB de uma ficha é uma REFERÊNCIA OPACA — `res://modelos/figuras/` + 12 dígitos hexadecimais + `.glb`.
// O nome do ficheiro não diz nada (nem nome, nem id, nem espécie). Quem prepara o GLB dá-lhe um código, p. ex.
// os 12 primeiros hex do sha256 do ficheiro. Aplica-se em dois sítios:
//   - carregar-fichas.js: a ficha com outro valor é RECUSADA (a sala não abre);
//   - projecao.js visualDaFigura: falha fechada; um valor fora da regra sai como null (fica o marcador).
// O canário sobre o VALOR está em testes/glb-opaco.test.mjs.
// Sem node:*.

/** O padrão da referência opaca (texto, para o schema e o protocolo; e RegExp abaixo). */
export const PADRAO_GLB_OPACO = '^res://modelos/figuras/[0-9a-f]{12}\\.glb$';
const RE = new RegExp(PADRAO_GLB_OPACO);

/** true se `v` é uma referência opaca de GLB válida. */
export function glbOpaco(v) {
  return typeof v === 'string' && RE.test(v);
}
