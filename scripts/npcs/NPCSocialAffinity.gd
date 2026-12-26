extends RefCounted
## V2.4.3: afinidades sociais públicas, independentes do jogador e do save.
## Relações não especificadas ficam neutras. Vínculos privados não são expostos.
const NPC_IDS := ["cece", "julia", "luna", "astrid", "eduardo", "patricia", "luiz", "elizabeth", "matilda", "antonio", "rodrigo", "matheus", "liza"]
const RELATIONS := {
	"antonio/elizabeth": "professional",
	"antonio/liza": "professional",
	"antonio/matheus": "professional",
	"astrid/julia": "close",
	"astrid/patricia": "family",
	"cece/julia": "close",
	"cece/luiz": "professional",
	"cece/luna": "close",
	"eduardo/luiz": "professional",
	"eduardo/luna": "family",
	"eduardo/matheus": "professional",
	"eduardo/patricia": "friend",
	"elizabeth/julia": "family",
	"elizabeth/luiz": "family",
	"elizabeth/patricia": "close",
	"elizabeth/rodrigo": "family",
	"julia/liza": "close",
	"julia/luiz": "family",
	"julia/luna": "close",
	"julia/rodrigo": "family",
	"liza/luna": "close",
	"liza/matheus": "family",
	"liza/patricia": "close",
	"liza/rodrigo": "close",
	"luiz/matilda": "friend",
	"luiz/rodrigo": "family",
	"luna/matheus": "close",
	"luna/rodrigo": "close",
	"matheus/matilda": "friend",
	"matheus/rodrigo": "close",
	"matilda/patricia": "friend"
}
# Valores de balanceamento, não níveis narrativos de amizade.
const POLICIES := {
	"family": {"chance": 0.38, "casual": 0.75, "cooldown": 50.0, "label": "Família / casal"},
	"close": {"chance": 0.34, "casual": 0.70, "cooldown": 55.0, "label": "Amizade próxima"},
	"friend": {"chance": 0.27, "casual": 0.55, "cooldown": 65.0, "label": "Amizade"},
	"professional": {"chance": 0.16, "casual": 0.35, "cooldown": 80.0, "label": "Convivência profissional"},
	"acquaintance": {"chance": 0.09, "casual": 0.20, "cooldown": 100.0, "label": "Conhecido"}
}

static func pair_key(a: String, b: String) -> String:
	return a + "/" + b if a < b else b + "/" + a

static func tier(a: String, b: String) -> String:
	if a == b or not a in NPC_IDS or not b in NPC_IDS: return ""
	return str(RELATIONS.get(pair_key(a, b), "acquaintance"))

static func encounter_chance(a: String, b: String) -> float:
	var policy: Dictionary = POLICIES.get(tier(a, b), {})
	return float(policy.get("chance", 0.0))

static func casual_chance(a: String, b: String) -> float:
	var policy: Dictionary = POLICIES.get(tier(a, b), {})
	return float(policy.get("casual", 0.0))

static func pair_cooldown(a: String, b: String) -> float:
	var policy: Dictionary = POLICIES.get(tier(a, b), {})
	return float(policy.get("cooldown", 100.0))

static func label(a: String, b: String) -> String:
	var policy: Dictionary = POLICIES.get(tier(a, b), {})
	return str(policy.get("label", "—"))
