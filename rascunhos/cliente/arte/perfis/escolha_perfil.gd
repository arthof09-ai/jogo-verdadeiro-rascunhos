extends RefCounted
## escolha_perfil.gd — Ordem 52. A ESCOLHA do perfil gráfico nas definições, num só sítio. Antes vivia só no HUD da
## jogadora (hud/hud.gd, a ⚙: lista, nomes, ficheiro, linha «Gráficos»). Tirou-se de lá sem mudar um valor, para o
## ecrã do Mestre escolher pelo MESMO caminho em vez de uma cópia:
##
##   - `PERFIS` / `NOMES`    os três perfis da ⚙ e os nomes que se lêem («Baixo», «Médio», «Alto»);
##   - `ARQ` / `SECCAO` / `CHAVE`  onde a escolha fica guardada: user://preferencias.cfg, [pref] perfil;
##   - `seletor()`           o OptionButton «Gráficos» (os mesmos itens nas duas ⚙);
##   - `escolhido()`         o perfil guardado, ou "" se ninguém escolheu (sem ficheiro, sem chave, nome estranho);
##   - `guardar(nome)`       escreve a escolha na mesma chave, sem tocar nas outras preferências do ficheiro.
##
## O que cada perfil FAZ é do AplicadorPerfil (arte/perfis/aplicar_perfil.gd, a tabela única). Isto é só a escolha.
## Não lê Estado, Rede nem nada do Mestre.

## HUD-MESA-PROTÓTIPO (item 13): os CINCO perfis do protótipo (index.html, «Qualidade»), pela ordem dele: Automática,
## Ultra Leve, Leve, Média, Alta. As chaves de antes ficam (baixo = Leve, medio = Média, alto = Alta: uma escolha já
## guardada continua a valer); «auto» escolhe pelo aparelho e, na jogadora, desce sozinho se o jogo for lento.
const PERFIS: Array[String] = ["auto", "ultraleve", "baixo", "medio", "alto"]
const NOMES: Array[String] = ["Automática", "Ultra Leve", "Leve", "Média", "Alta"]
## O degrau abaixo de cada perfil (o «Automática» desce por esta escada: cena.js, fpsBench < 42).
const ABAIXO := {"alto": "medio", "medio": "baixo", "baixo": "ultraleve", "ultraleve": "ultraleve"}
## O FPS abaixo do qual o «Automática» desce um degrau (o número do protótipo).
const FPS_MINIMO_AUTO := 42.0
const ARQ := "user://preferencias.cfg"
const SECCAO := "pref"
const CHAVE := "perfil"


## O perfil que o «Automática» escolhe ao nascer (cena.js detectarPerfilInicial): computador → Alta; aparelho de toque
## → Média (a web num telemóvel não tem a etiqueta «mobile»: vê-se pelas etiquetas web_android/web_ios).
static func automatico_inicial() -> String:
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return "medio"
	return "alto"


## O perfil que se APLICA para uma escolha: o próprio, ou o do aparelho se a escolha é «auto».
static func resolver(nome: String) -> String:
	var chave := AplicadorPerfil.normalizar(nome)
	return automatico_inicial() if chave == "auto" else chave


## A linha «Gráficos» da ⚙: um OptionButton com os cinco perfis, por esta ordem, sem nenhum marcado (quem o monta
## marca o que lhe cabe e liga o item_selected; o índice é o de PERFIS).
static func seletor() -> OptionButton:
	var op := OptionButton.new()
	for i in NOMES.size():
		op.add_item(NOMES[i], i)
	op.select(-1)
	return op


## O perfil que ficou escolhido nas definições ("baixo", "medio" ou "alto"), ou "" se não há escolha guardada.
static func escolhido(arq: String = ARQ) -> String:
	var cfg := ConfigFile.new()
	if cfg.load(arq) != OK or not cfg.has_section_key(SECCAO, CHAVE):
		return ""
	var nome := AplicadorPerfil.normalizar(str(cfg.get_value(SECCAO, CHAVE, "")))
	return nome if PERFIS.has(nome) else ""


## Guarda a escolha na mesma chave da ⚙ da jogadora, deixando o resto do ficheiro como estava.
static func guardar(nome: String, arq: String = ARQ) -> bool:
	var chave := AplicadorPerfil.normalizar(nome)
	if not PERFIS.has(chave):
		return false
	var cfg := ConfigFile.new()
	cfg.load(arq)  # sem ficheiro: começa vazio
	cfg.set_value(SECCAO, CHAVE, chave)
	return cfg.save(arq) == OK
