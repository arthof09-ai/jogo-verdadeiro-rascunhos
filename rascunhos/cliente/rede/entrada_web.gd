extends Node
## ORDEM CORRECÇÃO DA ENTRADA (achado do ensaio de 27/11/2026): a ponte com a porta HTML da web.
##
## Na web, a entrada é HTML por cima do canvas (web/entrada/entrada.js — <input> nativos, como o protótipo do Mestre),
## porque a caixa desenhada pelo Godot não recebia o teclado do celular. Este autoload só faz duas coisas:
##   - diz ao lobby se a porta HTML existe (`ativa()`) e leva-lhe as chamadas (`chamar`);
##   - esconde a porta quando a cena deixa de ser o lobby (arena, ecrã do Mestre), para o jogo receber o toque.
##     O lobby mostra-a de novo quando volta (`mostrar(true)` no _ready dele).
## Fora da web (Windows, Android, testes sem cabeça) não faz nada: `ativa()` é false e o lobby desenha a caixa dele.

const CENA_LOBBY := "res://cenas/lobby/lobby.tscn"
## A arena é a cena principal e passa ao lobby logo a seguir quando não há token: só se esconde a porta depois de a
## cena «não lobby» durar isto, para não piscar.
const ESPERA_ESCONDER_S := 0.6

var _porta = null  # JavaScriptObject (sem tipo: as chamadas ao JS são dinâmicas)
var _visivel := true
var _fora_s := 0.0
var _callbacks: Array = []  # as JavaScriptObject das funções registadas (têm de viver enquanto a página vive)


func _ready() -> void:
	if not OS.has_feature("web"):
		set_process(false)
		return
	_porta = JavaScriptBridge.get_interface("EntradaHTML")
	if _porta == null:
		print("entrada: sem a porta HTML (web/entrada não foi copiada para o export): fica a caixa do Godot")
		set_process(false)
		return
	print("entrada: porta HTML presente")


func ativa() -> bool:
	return _porta != null


## Regista uma função do lobby na porta (args do JS → callable(args: Array)).
func registar(nome: String, f: Callable) -> void:
	if _porta == null:
		return
	var cb := JavaScriptBridge.create_callback(f)
	_callbacks.append(cb)
	_porta.registar(nome, cb)


func estado(d: Dictionary) -> void:
	if _porta != null:
		_porta.estado(JSON.stringify(d))


func mostrar(sim: bool) -> void:
	_fora_s = 0.0
	if _porta == null or sim == _visivel:
		return
	_visivel = sim
	_porta.mostrar(sim)


func _process(delta: float) -> void:
	var cena := get_tree().current_scene
	if cena == null or cena.scene_file_path == CENA_LOBBY:
		_fora_s = 0.0
		return
	if not _visivel:
		return
	_fora_s += delta
	if _fora_s >= ESPERA_ESCONDER_S:
		mostrar(false)
