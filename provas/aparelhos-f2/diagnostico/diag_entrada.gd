extends Node
## DIAGNÓSTICO (aparelhos-f2, 08/12/2026) — só no .pck de diagnóstico, nunca comitado no cliente.
## Imprime cada evento de entrada (com o n.º do quadro), o controlo sob o rato quando muda e os sinais dos botões.

var _sob := ""

func _ready() -> void:
	process_priority = -1000
	get_tree().node_added.connect(_no)

func _no(n: Node) -> void:
	if n is BaseButton:
		var b := n as BaseButton
		b.button_down.connect(func(): print("diag-in f=%d botao_down %s" % [Engine.get_process_frames(), b.name]))
		b.button_up.connect(func(): print("diag-in f=%d botao_up %s" % [Engine.get_process_frames(), b.name]))
		b.pressed.connect(func(): print("diag-in f=%d botao_pressed %s" % [Engine.get_process_frames(), b.name]))

func _input(e: InputEvent) -> void:
	var f := Engine.get_process_frames()
	if e is InputEventScreenTouch:
		print("diag-in f=%d touch idx=%d pressed=%s pos=%s cancel=%s" % [f, e.index, e.pressed, e.position, e.canceled])
	elif e is InputEventScreenDrag:
		print("diag-in f=%d drag idx=%d pos=%s" % [f, e.index, e.position])
	elif e is InputEventMouseButton:
		print("diag-in f=%d mouse_btn %d pressed=%s pos=%s" % [f, e.button_index, e.pressed, e.position])
	elif e is InputEventMouseMotion:
		print("diag-in f=%d mouse_mov pos=%s mask=%d" % [f, e.position, e.button_mask])

func _process(_d: float) -> void:
	var c := get_viewport().gui_get_hovered_control()
	var s := (str(c.get_path()).get_file() + "(" + c.get_class() + ")") if c != null else "-"
	if s != _sob:
		_sob = s
		print("diag-in f=%d sob_rato %s" % [Engine.get_process_frames(), s])
