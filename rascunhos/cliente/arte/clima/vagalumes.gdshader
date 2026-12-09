// vagalumes.gdshader — V2.0c. Um vagalume por instância da MultiMesh (arte/clima/vagalumes.gd), virado para a
// câmara. A mesma receita das nuvens do clima: Compatibility (WebGL 2 / telemóvel), sem luz, sem escrever
// profundidade, a conta toda no vértice; os pesos vêm do INSTANCE_CUSTOM (Integrador.empacotar → clima_pesos).
// A posição é a de `vagalumes.gd posicao()` (o espelho na CPU, para os testes), mais o relevo lido da grelha `chao`.
// Aditivo e sem névoa: a névoa somava a cor dela a cada cartão (o vagalume ao longe virava mancha); o esbater ao
// longe é feito aqui.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform, fog_disabled;

#include "res://arte/clima/clima_comum.gdshaderinc"

uniform sampler2D chao : filter_linear, repeat_disable;
uniform float chao_min = 0.0;
uniform float chao_alcance = 1.0;
uniform float altura_min = 0.3;
uniform float altura_max = 2.1;
// Os acumuladores do movimento (somados quadro a quadro na CPU) e as 2 fases do brilho.
uniform vec2 vag_a[3];
uniform vec3 vag_b = vec3(0.0);
uniform vec2 vag_fase = vec2(0.0);
// 0..1: a hora (discreto de dia, cheio de noite).
uniform float brilho = 1.0;
uniform vec4 cor : source_color = vec4(0.86, 1.0, 0.45, 1.0);
// O núcleo (m); o cartão tem 4× isto, para o halo.
uniform float tamanho_m = 0.15;
// Nunca mais pequeno do que isto no ecrã (píxeis do render): lê-se no viewport do telemóvel.
uniform float px_minimo = 3.0;
// Ao longe apaga-se devagar (m da câmara).
uniform float longe_m = 70.0;

varying float v_luz;

float vag_dobrar(float x, float faixa) {
	float p = mod(x, 2.0 * faixa);
	return p <= faixa ? p : 2.0 * faixa - p;
}

void vertex() {
	PesosClima p = clima_pesos(INSTANCE_CUSTOM);
	vec3 base = MODEL_MATRIX[3].xyz;
	float ang = p.r / 64.0 * 6.2831853;
	vec2 rot = vec2(cos(ang), sin(ang));
	vec3 lw = p.l / 8.0;
	vec2 h = vag_a[0] * lw.x + vag_a[1] * lw.y + vag_a[2] * lw.z;
	h = vec2(h.x * rot.x - h.y * rot.y, h.x * rot.y + h.y * rot.x);
	float y = mix(altura_min, altura_max, base.y) + vag_b.x * lw.y + vag_b.y * lw.z + vag_b.z * lw.x;
	y = altura_min + vag_dobrar(y - altura_min, altura_max - altura_min);
	vec2 xz = caixa_min.xz + base.xz * caixa_tam.xz + h;
	vec2 uv = clamp((xz - caixa_min.xz) / caixa_tam.xz, vec2(0.0), vec2(1.0));
	float chao_y = chao_min + textureLod(chao, uv, 0.0).r * chao_alcance;
	vec3 mundo = vec3(xz.x, chao_y + y, xz.y);
	vec4 vista = VIEW_MATRIX * vec4(mundo, 1.0);
	float dist = max(-vista.z, 0.001);
	float t = tamanho_m * (0.8 + 0.4 * p.r / 63.0);
	float m_por_px = 2.0 * dist / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	t = max(t, px_minimo * m_por_px);
	VERTEX = vista.xyz + vec3(VERTEX.xy * t * 4.0, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	// O pulsar: duas fases incomensuráveis com multiplicadores inteiros (contínuo mesmo quando a fase dá a volta).
	float m0 = p.k - 9.0;              // 1..7
	float m1 = 1.0 + mod(p.r, 3.0);    // 1..3
	float s = sin(vag_fase.x * m0 + vag_fase.y * m1 + p.r * 0.37);
	float pulso = 0.35 + 0.65 * pow(0.5 + 0.5 * s, 2.0);
	v_luz = pulso * brilho * smoothstep(0.6, 2.0, dist) * (1.0 - smoothstep(longe_m * 0.6, longe_m, dist));
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float d = dot(q, q);
	// núcleo pequeno e quase branco; halo largo e macio da cor do vagalume
	float nucleo = smoothstep(0.07, 0.0, d);
	float halo = exp(-d * 6.0) * (1.0 - smoothstep(0.7, 1.0, d));
	ALBEDO = mix(cor.rgb, vec3(1.0, 1.0, 0.85), nucleo);
	ALPHA = clamp(v_luz * (nucleo * 1.6 + halo * 0.9), 0.0, 1.0);
}
