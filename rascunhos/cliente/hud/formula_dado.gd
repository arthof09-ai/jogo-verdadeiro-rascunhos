extends RefCounted
## Plano 2, F3 item 2 (DESENHO-CONTADOR-VD-v2 §7.3; R06): a FÓRMULA DO DADO da jogadora, escrita a partir do que o
## motor devolveu (servidor: sala.js `formulaDoAtaque`, evento `ataque`, campo `formula` só dela).
##
## O cliente NÃO calcula nada (P2 §A1.2, «o Godot nunca calcula regra»): os números são os do motor — as faces de cada
## conjunto, o bónus da expressão, o ajuste da Vantagem/Desvantagem, o resultado de cada conjunto e o total. Aqui só
## se juntam em texto (o sinal de um número é escrita, não conta). Nunca há CA nem RD do alvo: não vêm no campo.
##
## Formas (o mais simples que cumpre o critério; registado no ESTADO da ordem para o olho do Mestre):
##   1 conjunto:       «1d20+4: [12] +4. Total 16.»
##   com V/D:          «1d20+4 com Desvantagem 1: [12] +4 -2 = 14 | [5] +4 -2 = 7. Total 7.»
##   motor sem bónus:  «1d20+4: [12]. Total 17.» (o falso dos testes não dá bónus nem resultados por conjunto)
## Pontuação simples e não setas: com «→» o OCR (P3 §B3) engolia as faces curtas ao lado delas.


## O texto da fórmula, ou "" se o campo não tem a forma esperada (o HUD fica com o «Total N» de antes).
static func texto(formula) -> String:
	if not (formula is Dictionary):
		return ""
	var expressao = formula.get("expressao")
	var conjuntos = formula.get("conjuntos")
	var total = formula.get("total")
	if not (expressao is String) or expressao == "" or not (conjuntos is Array) or conjuntos.is_empty() or not _e_inteiro(total):
		return ""
	var resultados = formula.get("resultados")
	if not (resultados is Array) or resultados.size() != conjuntos.size():
		resultados = null
	var bonus = formula.get("bonus")
	var ajuste = formula.get("ajusteVD")
	var niveis = formula.get("niveisVD")
	var cabeca: String = expressao
	if _e_inteiro(niveis) and int(niveis) != 0:
		cabeca += " com %s %d" % ["Vantagem" if int(niveis) > 0 else "Desvantagem", absi(int(niveis))]
	var partes: Array[String] = []
	for i in conjuntos.size():
		var c = conjuntos[i]
		if not (c is Array):
			return ""
		var faces: Array[String] = []
		for f in c:
			if not _e_inteiro(f):
				return ""
			faces.append(str(int(f)))
		var s := "[%s]" % ", ".join(faces)
		if _e_inteiro(bonus) and int(bonus) != 0:
			s += " " + _com_sinal(int(bonus))
		if _e_inteiro(ajuste) and int(ajuste) != 0:
			s += " " + _com_sinal(int(ajuste))
		if resultados != null and conjuntos.size() > 1 and _e_inteiro(resultados[i]):
			s += " = %d" % int(resultados[i])
		partes.append(s)
	return "%s: %s. Total %d." % [cabeca, " | ".join(partes), int(total)]


static func _com_sinal(n: int) -> String:
	return ("+%d" % n) if n >= 0 else ("-%d" % absi(n))


static func _e_inteiro(v) -> bool:
	return (v is int) or (v is float and v == floorf(v))
