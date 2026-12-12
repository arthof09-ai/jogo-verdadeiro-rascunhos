extends Node
## F5: godot --fixed-fps 30 --path rascunhos/cliente res://testes/estatua.tscn
## Cada medição usa o corpo real, isolado num SubViewport transparente e com luz fixa.
const Modelo := preload("res://cenas/comum/modelo_figura.gd")
const CASOS := [
	{"nome": "humanoide", "marcador": "marcador", "alturaM": 2.25},
	{"nome": "orc", "marcador": "marcador", "alturaM": 3.6},
	{"nome": "lobo", "marcador": "marcador-lobo", "alturaM": 1.35},
	{"nome": "manequim andar", "glb": "res://testes/manequim/andar-v3.glb", "alturaM": 2.25},
	{"nome": "manequim nado", "glb": "res://testes/manequim/nado-v1.glb", "alturaM": 2.25},
]

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("O teste de píxeis precisa de renderização, por exemplo WebGL num navegador headless.")
		get_tree().quit(1)
		return
	var passou := true
	for i in CASOS.size():
		var fracao := await _medir(CASOS[i], i)
		print("ESTATUA %s: %.3f %%" % [CASOS[i]["nome"], fracao * 100.0])
		if fracao < 0.02:
			passou = false
	print("ESTATUA ", "PASSOU" if passou else "FALHOU")
	get_tree().quit(0 if passou else 1)


func _medir(visual: Dictionary, indice: int) -> float:
	var palco := SubViewport.new()
	palco.size = Vector2i(192, 192)
	palco.transparent_bg = true
	palco.own_world_3d = true
	palco.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(palco)
	var modelo := Modelo.criar(visual, indice)
	palco.add_child(modelo)
	Modelo.assentar(modelo, Vector3.UP, false)
	if visual.has("glb") and modelo.get_meta("modelo") != "glb":
		palco.queue_free()
		return -1.0
	modelo.get_node("Anel").hide()
	modelo.get_node("Contacto").hide()
	var altura := float(visual.alturaM)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = altura * 1.6
	palco.add_child(cam)
	var centro := Vector3.UP * altura * 0.5
	cam.position = centro + Vector3(0.75, 0.8, 1.5) * altura
	cam.look_at(centro)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45.0, 20.0, 0.0)
	palco.add_child(luz)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var inicial := palco.get_texture().get_image()
	var corpo := PackedInt32Array()
	for y in inicial.get_height():
		for x in inicial.get_width():
			if inicial.get_pixel(x, y).a >= 0.5:
				corpo.append(y * inicial.get_width() + x)
	var mudou := PackedByteArray()
	mudou.resize(corpo.size())
	# 36 intervalos a 30 FPS, seis amostras espaçadas de 0,2 s.
	var tempo := 0.0
	for quadro in range(1, 37):
		await RenderingServer.frame_post_draw
		tempo += get_process_delta_time()
		if quadro % 6 != 0:
			continue
		var atual := palco.get_texture().get_image()
		for i in corpo.size():
			if mudou[i]:
				continue
			var x := corpo[i] % inicial.get_width()
			var y := floori(float(corpo[i]) / inicial.get_width())
			var a := inicial.get_pixel(x, y)
			var b := atual.get_pixel(x, y)
			if maxi(maxi(absi(a.r8 - b.r8), absi(a.g8 - b.g8)), maxi(absi(a.b8 - b.b8), absi(a.a8 - b.a8))) >= 8:
				mudou[i] = 1
	palco.queue_free()
	if corpo.is_empty() or absf(tempo - 1.2) > 0.02:
		printerr("Medição inválida: %d píxeis, %.3f s. Usar --fixed-fps 30." % [corpo.size(), tempo])
		return -1.0
	return float(mudou.count(1)) / corpo.size()
