extends SceneTree
const C := preload("res://mapa/floresta/ciclo_dia.gd")
func _init() -> void:
	for h in [5.25, 5.5, 5.75, 6.5, 15.0, 17.5, 18.0, 18.5, 19.0, 19.25, 19.5, 19.75, 20.0, 22.0]:
		var d: Dictionary = C.calcular(h)
		print("h=%5.2f e=%6.2f noite=%.3f arrebol=%.3f manha=%.2f expo=%.3f sombra=%s ceu=%s luz=%s ressalto=%.4f" % [h, d.sol_elevacao, d.noite, d.arrebol, d.manha, d.get("exposicao_sombra", 1.0), d.cor_sombra.to_html(false), d.cor_ceu.to_html(false), d.cor_luz.to_html(false), d.ressalto])
	quit()
