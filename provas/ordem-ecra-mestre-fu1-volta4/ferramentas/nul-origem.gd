extends SceneTree
## FU-1 VOLTA 4 (follow-up 5, D-nul): de onde vem «Unicode parsing error… Unexpected NUL character». Corre-se com
## `godot --headless --path rascunhos/cliente -s <este ficheiro copiado para res://testes/>`. Cada passo escreve uma
## linha na saída de erros (a mesma do aviso do motor, para a ordem das linhas ser a verdadeira); o aviso aparece logo a
## seguir à linha do passo que o causa. O escape é montado com char(92) (a barra) para não estar no fonte.
func _init() -> void:
	var u0 := char(92) + "u0000"
	printerr("1. JSON sem o escape: {\"chave\":\"a-b\"}")
	JSON.parse_string("{\"chave\":\"a-b\"}")
	printerr("2. JSON com o escape %s (o que o servidor manda: seatId + U+0000 + id, sala.js chaveRecibo)" % u0)
	var d = JSON.parse_string("{\"chave\":\"sa8c5ee39b55a53b8" + u0 + "fc-1\"}")
	printerr("   a chave lida tem %d caracteres; o 18.º é U+%04X" % [str(d["chave"]).length(), str(d["chave"]).unicode_at(17)])
	printerr("3. a fixture do servidor (mesa-mestre.json), lida como os testes a lêem")
	var p := ProjectSettings.globalize_path("res://").path_join("../servidor/dados-exemplo/mesa-mestre.json")
	JSON.parse_string(FileAccess.get_file_as_string(p))
	printerr("4. fim")
	quit()
