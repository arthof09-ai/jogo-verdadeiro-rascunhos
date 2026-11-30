extends RefCounted
## Nomes das figuras legíveis com figuras juntas (ordem 15 do CM-000009, parte F; 2026-11-10).
##
## Os nomes são Label3D por cima de cada figura, todos à mesma altura: com figuras vizinhas, ou umas atrás das outras
## na câmara Fixa, os textos caem uns em cima dos outros (fotos 1 e 3 da arena do Mestre). Isto arruma-os NO ECRÃ:
## projecta a caixa de cada nome pela câmara activa e, quando duas se tocam, sobe a de trás (a mais acima no ecrã,
## que é a mais longe) até ficar por cima da outra, com uma folga. Só mexe na altura do Label3D; a figura, a casa e
## a mecânica não mudam. Corre a cada quadro (a câmara mexe-se: 360°, panorama, zoom, câmara livre).
##
## A altura de base de cada nome fica no meta "nome_base_y" (posta na primeira vez); quem muda a altura de base
## (ex.: outra figura) deve actualizar o meta.

const META_BASE := "nome_base_y"
## Folga entre dois nomes, em px do ecrã.
const FOLGA_PX := 4.0
## Teto de voltas por nome (cada volta passa por cima de um nome que lhe tocava).
const MAX_VOLTAS := 32


## FU-1 (ECRÃ DO MESTRE, 28/11/2026): o nome escondido por cair debaixo de uma caixa do ecrã (meta; volta a medir-se a
## cada quadro).
const META_OCULTO := "nome_oculto_por_caixa"
## FU-1 volta 2 (29/11/2026): o nome cuja figura está fora do viewport (a câmara não a apanha) esconde-se com ela
## (não fica meio cortado na borda nem é puxado para dentro, solto da figura). Não é um nome escondido por uma caixa.
const META_FORA := "nome_com_figura_fora"


## Arruma os `rotulos` (Label3D) para a câmara `cam`. Devolve as caixas finais no ecrã (Rect2 por rótulo arrumado),
## na mesma ordem em que foram arrumados (para os testes).
##
## FU-1: `obstaculos` (Rect2 em px DESTE viewport — as caixas 2D que o ecrã põe por cima do tabuleiro) e `dentro`
## (true: o nome inteiro fica dentro do viewport). Sem eles (a arena da jogadora, a paisagem) tudo fica como sempre.
## Com eles, depois de os nomes se afastarem uns dos outros, cada nome: (1) encosta-se para dentro pelos lados (o
## `offset` do Label3D, em px da letra); (2) se toca numa caixa, desce para debaixo dela (e de outro nome que encontre
## no caminho); (3) FU-1 volta 2: se em baixo não cabe, sobe para cima delas; (4) se ainda assim não cabe no viewport,
## esconde-se nesse quadro com o meta META_OCULTO — nunca texto por cima de texto, nunca em silêncio (o ecrã do Mestre
## conta os escondidos e mostra um indicador).
static func arrumar(rotulos: Array, cam: Camera3D, obstaculos: Array = [], dentro := false) -> Array[Rect2]:
	var itens: Array = []
	var area := Rect2()
	if cam != null and cam.is_inside_tree():
		area = cam.get_viewport().get_visible_rect()
	var desviar := dentro or not obstaculos.is_empty()
	for r in rotulos:
		var l := r as Label3D
		if l == null or not is_instance_valid(l) or not l.is_inside_tree():
			continue
		if l.has_meta(META_OCULTO):
			l.remove_meta(META_OCULTO)
			l.visible = true
		if l.has_meta(META_FORA):
			l.remove_meta(META_FORA)
			l.visible = true
		if not l.offset.is_zero_approx():
			l.offset = Vector2.ZERO
		if not l.has_meta(META_BASE):
			l.set_meta(META_BASE, l.position.y)
		var base_y: float = l.get_meta(META_BASE)
		if cam == null or not l.is_visible_in_tree() or l.text.strip_edges() == "":
			l.position.y = base_y
			continue
		var pai := l.get_parent() as Node3D
		var ancora: Vector3 = (pai.global_transform if pai != null else Transform3D.IDENTITY) * Vector3(l.position.x, base_y, l.position.z)
		if cam.is_position_behind(ancora):
			l.position.y = base_y
			continue
		var p := cam.unproject_position(ancora)
		# FU-1 volta 2: o pé da figura no ecrã (se a figura está fora do viewport, o nome vai com ela).
		var pe := ancora
		if pai != null and not cam.is_position_behind(pai.global_position):
			pe = pai.global_position
		var p_pe := cam.unproject_position(pe)
		# Px do ecrã por unidade do mundo, para cima (o eixo em que o nome sobe) e na direcção da câmara (o
		# billboard do nome está virado para ela).
		var px_cima := absf(cam.unproject_position(ancora + Vector3.UP).y - p.y)
		var px_dir := cam.unproject_position(ancora + cam.global_basis.x).distance_to(p)
		var px_cam_cima := cam.unproject_position(ancora + cam.global_basis.y).distance_to(p)
		if px_cima < 0.001 or px_dir < 0.001:
			l.position.y = base_y
			continue
		var tam := _tamanho_mundo(l)
		var caixa := Rect2(p - Vector2(tam.x * px_dir, tam.y * px_cam_cima) * 0.5, Vector2(tam.x * px_dir, tam.y * px_cam_cima))
		itens.append({"l": l, "base": base_y, "caixa": caixa, "p": p_pe, "px_cima": px_cima, "px_dir": px_dir, "px_cam_cima": px_cam_cima, "nome": str(l.get_path())})
	# Primeiro os de baixo no ecrã (os mais perto da câmara ficam onde estão); empate: o caminho do nó (estável).
	itens.sort_custom(func(a, b):
		var ya: float = (a["caixa"] as Rect2).position.y
		var yb: float = (b["caixa"] as Rect2).position.y
		return ya > yb if absf(ya - yb) > 0.01 else str(a["nome"]) < str(b["nome"]))
	var postas: Array[Rect2] = []
	for it in itens:
		var caixa: Rect2 = it["caixa"]
		var y0 := caixa.position.y
		for _volta in MAX_VOLTAS:
			var bate := false
			for outra in postas:
				if _tocam(caixa, outra):
					caixa.position.y = outra.position.y - caixa.size.y - FOLGA_PX
					bate = true
			if not bate:
				break
		var l: Label3D = it["l"]
		if desviar:
			# FU-1 volta 2: a figura fora do viewport (a câmara não a apanha) leva o nome com ela — não se puxa o nome
			# para dentro (ficava solto, longe da figura) nem conta como escondido por uma caixa.
			if dentro and area.size.x > 0.0 and not area.has_point(it["p"]):
				l.position.y = float(it["base"])
				l.visible = false
				l.set_meta(META_FORA, true)
				continue
			# (1) Pelos lados, para dentro do viewport.
			var dx := 0.0
			if dentro and area.size.x > 0.0:
				if caixa.size.x + FOLGA_PX * 2.0 >= area.size.x or caixa.position.x < area.position.x + FOLGA_PX:
					dx = area.position.x + FOLGA_PX - caixa.position.x
				elif caixa.end.x > area.end.x - FOLGA_PX:
					dx = area.end.x - FOLGA_PX - caixa.end.x
			caixa.position.x += dx
			# (2) Para dentro do viewport por cima (o nome que subiu acima do topo desce até ele) e para baixo das caixas
			# do ecrã (e dos nomes já postos que encontrar ao descer).
			if dentro and area.size.y > 0.0 and caixa.position.y < area.position.y + FOLGA_PX:
				caixa.position.y = area.position.y + FOLGA_PX
			if dentro and area.size.y > 0.0 and caixa.end.y > area.end.y - FOLGA_PX:
				caixa.position.y = area.end.y - FOLGA_PX - caixa.size.y
			var inicio := caixa
			caixa = _descer(caixa, obstaculos + postas)
			var cabe := _cabe(caixa, obstaculos + postas, area if dentro else Rect2())
			# (3) FU-1 volta 2: em baixo não coube — tenta por cima das caixas (a subir a partir de onde estava).
			if not cabe:
				var acima := _subir(inicio, obstaculos + postas)
				if _cabe(acima, obstaculos + postas, area if dentro else Rect2()):
					caixa = acima
					cabe = true
			l.position.y = float(it["base"])
			# (4) Não coube em lado nenhum: esconde-se neste quadro, com o meta (quem mostra o ecrã conta-os e põe um
			# indicador à vista — nunca se esconde em silêncio; mestre.gd `_indicar_nomes_escondidos`).
			if not cabe:
				l.visible = false
				l.set_meta(META_OCULTO, true)
				continue
			# Tudo no ecrã, pelo `offset` (px da letra, no plano virado para a câmara): linear no ecrã. Mexer na altura
			# do mundo não serve aqui — com a câmara inclinada, descer o nome uns metros quase não o mexe no ecrã
			# (ficava debaixo do chão e por cima da caixa na mesma).
			var desvio := caixa.position - (it["caixa"] as Rect2).position
			if l.pixel_size > 0.0:
				l.offset = Vector2(desvio.x / (l.pixel_size * float(it["px_dir"])), -desvio.y / (l.pixel_size * float(it["px_cam_cima"])))
			postas.append(caixa)
			continue
		postas.append(caixa)
		l.position.y = float(it["base"]) + (y0 - caixa.position.y) / float(it["px_cima"])
	return postas


## FU-1 volta 2: desce a caixa para baixo de tudo o que toca (até não tocar em nada).
static func _descer(caixa: Rect2, outras: Array) -> Rect2:
	for _volta in MAX_VOLTAS:
		var bate := false
		for o in outras:
			if _tocam(caixa, o as Rect2):
				caixa.position.y = (o as Rect2).end.y + FOLGA_PX
				bate = true
		if not bate:
			break
	return caixa


## FU-1 volta 2: sobe a caixa para cima de tudo o que toca.
static func _subir(caixa: Rect2, outras: Array) -> Rect2:
	for _volta in MAX_VOLTAS:
		var bate := false
		for o in outras:
			if _tocam(caixa, o as Rect2):
				caixa.position.y = (o as Rect2).position.y - caixa.size.y - FOLGA_PX
				bate = true
		if not bate:
			break
	return caixa


## FU-1 volta 2: a caixa não toca em nenhuma das `outras` e (com `area`) fica dentro dela.
static func _cabe(caixa: Rect2, outras: Array, area: Rect2) -> bool:
	for o in outras:
		if _tocam(caixa, o as Rect2):
			return false
	if area.size.y > 0.0:
		return caixa.position.y >= area.position.y and caixa.end.y <= area.end.y
	return true


## FU-1 volta 2 (29/11/2026): duas caixas ficam a menos de FOLGA_PX uma da outra. Uma centésima de px de tolerância:
## o nome posto exactamente a FOLGA_PX de outro (é assim que sobe) já não conta como a tocar-lhe por um erro de
## arredondamento (antes, isso fazia-o descer para baixo do outro e, perto do fundo, esconder-se).
static func _tocam(a: Rect2, b: Rect2) -> bool:
	var g := FOLGA_PX * 0.5 - 0.01
	return a.grow(g).intersects(b.grow(g))


## FU-1: a caixa do nome no ecrã (px do viewport da câmara) onde ele está agora — a altura arrumada e o `offset` dos
## lados contam. Vazia se o nome não se vê (escondido, sem texto, atrás da câmara).
static func caixa_no_ecra(l: Label3D, cam: Camera3D) -> Rect2:
	if l == null or cam == null or not l.is_visible_in_tree() or l.text.strip_edges() == "":
		return Rect2()
	var ancora := l.global_position
	if cam.is_position_behind(ancora):
		return Rect2()
	var p := cam.unproject_position(ancora)
	var px_dir := cam.unproject_position(ancora + cam.global_basis.x).distance_to(p)
	var px_cam_cima := cam.unproject_position(ancora + cam.global_basis.y).distance_to(p)
	var tam := _tamanho_mundo(l)
	var c := p + Vector2(l.offset.x * l.pixel_size * px_dir, -l.offset.y * l.pixel_size * px_cam_cima)
	return Rect2(c - Vector2(tam.x * px_dir, tam.y * px_cam_cima) * 0.5, Vector2(tam.x * px_dir, tam.y * px_cam_cima))


## FU-1 VOLTA 3 (30/11/2026): a caixa do nome no ecrã no sítio NATURAL — por cima da figura, à altura arrumada, SEM o
## `offset` dos lados (o empurrão para dentro da borda) e quer o nome se veja quer não (escondido por não caber, ou
## com a figura fora da câmara). Vazia só sem texto ou atrás da câmara. É a medida para enquadrar a câmara: a caixa
## arrumada (`caixa_no_ecra`) depende do arranjo, que depende da câmara — enquadrar por ela fazia um ciclo (a câmara
## andava, um nome deixava de caber ou saía, a caixa sumia, o centro saltava e a câmara voltava: zoom 3,0, 3 quadros).
static func caixa_natural(l: Label3D, cam: Camera3D) -> Rect2:
	if l == null or cam == null or not l.is_inside_tree() or l.text.strip_edges() == "":
		return Rect2()
	var ancora := l.global_position
	if cam.is_position_behind(ancora):
		return Rect2()
	var p := cam.unproject_position(ancora)
	var px_dir := cam.unproject_position(ancora + cam.global_basis.x).distance_to(p)
	var px_cam_cima := cam.unproject_position(ancora + cam.global_basis.y).distance_to(p)
	var tam := _tamanho_mundo(l)
	return Rect2(p - Vector2(tam.x * px_dir, tam.y * px_cam_cima) * 0.5, Vector2(tam.x * px_dir, tam.y * px_cam_cima))


## Largura e altura do texto do nome, em unidades do mundo (o Label3D mede font_size × pixel_size por px de letra).
static func _tamanho_mundo(l: Label3D) -> Vector2:
	var fonte: Font = l.font if l.font != null else ThemeDB.fallback_font
	var px := fonte.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size)
	var contorno := float(l.outline_size)
	return Vector2(px.x + contorno, maxf(px.y, fonte.get_height(l.font_size)) + contorno) * l.pixel_size
