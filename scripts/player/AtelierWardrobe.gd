extends RefCounted
## Guarda apenas a cor e desbloqueios; não altera SpriteFrames, gênero, escala ou equipamento.
const SHADER = preload("res://scripts/player/AtelierDye.gdshader")
const SHOP = preload("res://scripts/economy/ShopDatabase.gd")
const KEY := "atelier_wardrobe"
const ORIGINAL := "original"
# [nome, cor, preço, amizade]. Desbloqueio permanente; troca posterior gratuita.
const COLORS := {
	"original": ["Original", Color("#496d8a"), 0, 0],
	"terracotta": ["Terracota", Color("#a35a44"), 90, 0],
	"olive": ["Verde oliva", Color("#708443"), 90, 0],
	"plum": ["Ameixa", Color("#86608d"), 140, 4],
	"charcoal": ["Grafite", Color("#595a63"), 160, 6]
}
const SUPPORTED := [
	"res://assets/sprites/player/player_masc/player_idle.png",
	"res://assets/sprites/player/player_masc/player_moves.png",
	"res://assets/sprites/player/player_masc/player_axe.png",
	"res://assets/sprites/player/player_masc/player_regador.png"
]

static func state() -> Dictionary:
	var raw: Variant = Saves.current.get(KEY, {})
	var owned: Array[String] = [ORIGINAL]
	var equipped := ORIGINAL
	if raw is Dictionary:
		var values: Variant = raw.get("owned", [])
		if values is Array:
			for value in values:
				if value is String and COLORS.has(value) and value not in owned: owned.append(value)
		var choice := str(raw.get("equipped", ORIGINAL))
		if choice in owned: equipped = choice
	return {"owned": owned, "equipped": equipped}

static func hearts() -> int:
	var record := NPCManager.state("patricia")
	return clampi(floori(float(record.get("friendship", 0)) / 250.0), 0, 10) if bool(record.get("met", false)) else 0

static func supported_texture(texture: Texture2D) -> bool:
	if texture == null: return false
	var source: Texture2D = (texture as AtlasTexture).atlas if texture is AtlasTexture else texture
	return source != null and source.resource_path in SUPPORTED

static func supports(sprite: AnimatedSprite2D) -> bool:
	if not is_instance_valid(sprite) or sprite.sprite_frames == null: return false
	var current_material := sprite.material as ShaderMaterial
	if sprite.material != null and (current_material == null or current_material.shader != SHADER): return false
	for direction in ["down", "up", "left", "right"]:
		for prefix in ["idle_", "walk_"]:
			var animation := StringName(prefix + direction)
			if not sprite.sprite_frames.has_animation(animation) or sprite.sprite_frames.get_frame_count(animation) <= 0: return false
			for index in range(sprite.sprite_frames.get_frame_count(animation)):
				if not supported_texture(sprite.sprite_frames.get_frame_texture(animation, index)): return false
	return true

static func material_for(id: String, enabled: bool = true) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("fabric_color", COLORS.get(id, COLORS[ORIGINAL])[1])
	material.set_shader_parameter("dye_enabled", enabled and id != ORIGINAL)
	return material

static func quote(id: String, compatible: bool) -> Dictionary:
	var data := state()
	var result := {"fee": 0, "owned": id in data["owned"], "error": ""}
	if not COLORS.has(id):
		result["error"] = "Cor desconhecida."
		return result
	if id == data["equipped"]:
		result["error"] = "Cor já equipada."
		return result
	if id == ORIGINAL: return result
	if not compatible:
		result["error"] = "As sprites atuais não são compatíveis com o tingimento."
		return result
	if result["owned"]: return result
	var rule: Array = COLORS[id]
	var friendship := hearts()
	result["fee"] = roundi(float(rule[2]) * (100 - SHOP.discount(friendship)) / 100.0)
	if friendship < int(rule[3]): result["error"] = "Requer %d corações com Patrícia." % int(rule[3])
	elif not Economy.can_pay(int(result["fee"])): result["error"] = "Ouro insuficiente."
	return result

static func equip(id: String, expected_fee: int, world_id: String, sprite: AnimatedSprite2D, access: Callable) -> String:
	if world_id.is_empty() or world_id != str(Saves.current.get("id", "")) or not access.is_valid() or not bool(access.call()): return "Atendimento indisponível."
	var q := quote(id, supports(sprite))
	if not str(q["error"]).is_empty(): return str(q["error"])
	if expected_fee != int(q["fee"]): return "O preço mudou. Confira novamente."
	if expected_fee > 0 and not Economy.debit(expected_fee, "Outros"): return "Não foi possível pagar."
	var data := state()
	if id not in data["owned"]: data["owned"].append(id)
	data["equipped"] = id
	Saves.current[KEY] = data
	return ""

static func apply(sprite: AnimatedSprite2D) -> void:
	if not is_instance_valid(sprite): return
	var id := str(state()["equipped"])
	var material := sprite.material as ShaderMaterial
	var ours := material != null and material.shader == SHADER
	if id == ORIGINAL or not supports(sprite):
		if ours: sprite.material = null
		return
	if not ours:
		material = material_for(id)
		sprite.material = material
	else: material.set_shader_parameter("fabric_color", COLORS[id][1])
	refresh_frame(sprite)

static func refresh_frame(sprite: AnimatedSprite2D) -> void:
	if not is_instance_valid(sprite) or sprite.sprite_frames == null: return
	var material := sprite.material as ShaderMaterial
	if material == null or material.shader != SHADER: return
	var animation := sprite.animation
	var frames := sprite.sprite_frames
	var valid := frames.has_animation(animation) and sprite.frame >= 0 and sprite.frame < frames.get_frame_count(animation)
	var enabled := valid and supported_texture(frames.get_frame_texture(animation, sprite.frame))
	if material.get_shader_parameter("dye_enabled") != enabled: material.set_shader_parameter("dye_enabled", enabled)
