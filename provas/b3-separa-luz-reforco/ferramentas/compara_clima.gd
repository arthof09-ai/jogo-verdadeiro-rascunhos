extends SceneTree
## compara_clima.gd -- -- <pasta_base> <pasta_par>. Por hora: L* médio e p5/p50/p95 do quadro (sem flocos), e o
## efeito da CAMADA DE CLIMA isolado: Δclima = (nevasca − limpo) no par menos (nevasca − limpo) na base, píxel a píxel.
## Ignora a faixa da HUD (topo 12 %, fundo 12 %).
func _lab(c: Color) -> Vector3:
	var r := c.srgb_to_linear()
	var x := (0.4124 * r.r + 0.3576 * r.g + 0.1805 * r.b) / 0.95047
	var y := 0.2126 * r.r + 0.7152 * r.g + 0.0722 * r.b
	var z := (0.0193 * r.r + 0.1192 * r.g + 0.9505 * r.b) / 1.08883
	var f := func(t: float) -> float: return pow(t, 1.0 / 3.0) if t > 0.008856 else 7.787 * t + 16.0 / 116.0
	var fx: float = f.call(x); var fy: float = f.call(y); var fz: float = f.call(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))
func _pc(a: Array, p: float) -> float:
	return a[clampi(int(p * (a.size() - 1)), 0, a.size() - 1)]
func _init() -> void:
	var args := OS.get_cmdline_user_args(); var pb := args[0]; var pp := args[1]
	print("| hora | L* méd. limpo base→par | L* méd. nevasca base→par | Δclima L* méd. | Δclima L* p95 | Δclima b* méd. | px |Δclima L*|>3 % | p95 L* nevasca base→par |")
	print("|---|---|---|---|---|---|---|---|")
	for t in ["15,0", "18,5", "19,5", "22,0", "5,25"]:
		var im := {}
		for k in [["nb", pb, "nevasca"], ["lb", pb, "limpo"], ["np", pp, "nevasca"], ["lp", pp, "limpo"]]:
			im[k[0]] = Image.load_from_file("%s/%s_%s_sem_flocos.png" % [k[1], k[2], t])
		var w: int = im["nb"].get_width(); var h: int = im["nb"].get_height()
		var s := {"lb": 0.0, "lp": 0.0, "nb": 0.0, "np": 0.0}; var dl: Array = []; var db := 0.0; var gr := 0; var n := 0
		var lnb: Array = []; var lnp: Array = []
		for y in range(int(h * 0.12), int(h * 0.88), 2):
			for x in range(0, w, 2):
				var L := {}
				for k in ["nb", "lb", "np", "lp"]:
					L[k] = _lab(im[k].get_pixel(x, y)); s[k] += L[k].x
				var d: Vector3 = (L["np"] - L["lp"]) - (L["nb"] - L["lb"])
				dl.append(d.x); db += d.z; gr += int(absf(d.x) > 3.0); n += 1
				lnb.append(L["nb"].x); lnp.append(L["np"].x)
		dl.sort(); lnb.sort(); lnp.sort()
		var med := 0.0
		for v in dl: med += v
		print("| %s | %.1f → %.1f | %.1f → %.1f | %+.2f | %+.2f | %+.2f | %.2f | %.1f → %.1f |" % [t, s["lb"] / n, s["lp"] / n, s["nb"] / n, s["np"] / n, med / n, _pc(dl, 0.95), db / n, 100.0 * gr / n, _pc(lnb, 0.95), _pc(lnp, 0.95)])
	quit()
