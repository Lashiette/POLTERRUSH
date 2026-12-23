class_name ComboSystem
extends RefCounted

const PROP_DATA: Dictionary = {
	"chair": {
		"name": "Kancelárska stolička",
		"short": "STOLIČKA",
		"speed": 17.0,
		"accel": 14.0,
		"jump": 8.4,
		"durability": 2,
		"value": 450,
		"action": "LMB: Turbo Drift Dash",
		"color": Color(1.0, 0.82, 0.08),
		"sfx": "bonk",
		"onomatopoeia": "BONK!",
	},
	"extinguisher": {
		"name": "Hasiaci prístroj",
		"short": "HASIČÁK",
		"speed": 15.0,
		"accel": 12.0,
		"jump": 9.2,
		"durability": 2,
		"value": 650,
		"action": "LMB (drž): Raketová tryska",
		"color": Color(0.98, 0.16, 0.18),
		"sfx": "hiss",
		"onomatopoeia": "FSSSSSH!",
	},
	"microwave": {
		"name": "Mikrovlnka",
		"short": "MIKROVLNKA",
		"speed": 13.5,
		"accel": 16.0,
		"jump": 7.8,
		"durability": 2,
		"value": 1200,
		"action": "LMB: DING! Tlaková vlna",
		"color": Color(0.18, 0.62, 1.0),
		"sfx": "ding",
		"onomatopoeia": "DING!",
	},
	"metal_bin": {
		"name": "Kovový kôš / Hrniec",
		"short": "KOV",
		"speed": 14.0,
		"accel": 15.0,
		"jump": 8.0,
		"durability": 3,
		"value": 380,
		"action": "LMB: Ťažký kovový náraz",
		"color": Color(0.78, 0.84, 0.92),
		"sfx": "bonk",
		"onomatopoeia": "CLANG!",
	},
	"toaster": {
		"name": "Hriankovač",
		"short": "HRIANKOVAČ",
		"speed": 15.0,
		"accel": 18.0,
		"jump": 13.0,
		"durability": 1,
		"value": 520,
		"action": "LMB: Katapult skok!",
		"color": Color(0.10, 0.92, 0.78),
		"sfx": "ding",
		"onomatopoeia": "POP!",
	},
	"water_cooler": {
		"name": "Chladnička / Voda",
		"short": "VODA",
		"speed": 12.8,
		"accel": 12.0,
		"jump": 7.5,
		"durability": 3,
		"value": 1600,
		"action": "LMB: Ťažký mrazivý náraz",
		"color": Color(0.24, 0.86, 1.0),
		"sfx": "bonk",
		"onomatopoeia": "SPLASH!",
	},
	# === SECTOR 2: RESTAURANT KITCHEN PROPS ===
	"deep_fryer": {
		"name": "Fritéza (Horúci olej)",
		"short": "FRITÉZA",
		"speed": 13.5,
		"accel": 14.0,
		"jump": 7.8,
		"durability": 3,
		"value": 1850,
		"action": "LMB: Rozstrek horúceho oleja",
		"color": Color(1.0, 0.54, 0.08),
		"sfx": "hiss",
		"onomatopoeia": "SIZZLE!",
	},
	"gas_canister": {
		"name": "Plynová bomba",
		"short": "PLYN",
		"speed": 16.0,
		"accel": 13.0,
		"jump": 9.0,
		"durability": 1,
		"value": 950,
		"action": "LMB / F: Výbušný náraz!",
		"color": Color(1.0, 0.28, 0.06),
		"sfx": "explosion",
		"onomatopoeia": "BOOM!",
	},
	"blender": {
		"name": "Kuchynský mixér",
		"short": "MIXÉR",
		"speed": 16.5,
		"accel": 18.0,
		"jump": 8.8,
		"durability": 2,
		"value": 780,
		"action": "LMB: Vírivý rez!",
		"color": Color(0.32, 1.0, 0.55),
		"sfx": "zap",
		"onomatopoeia": "BZZZZT!",
	},
}

const FORBIDDEN_COMBOS: Array[Dictionary] = [
	{
		"id": "turbo_drift",
		"pair": ["chair", "extinguisher"],
		"name": "TURBO ROCKET DRIFT",
		"desc": "Stolička + Hasičák = Šialená raketová rýchlosť a prerážanie štítov!",
		"color": Color(1.0, 0.48, 0.08),
		"sfx": "hiss",
		"onomatopoeia": "TURBO BONK!",
		"bonus_value": 2500,
	},
	{
		"id": "plasma_microwave",
		"pair": ["microwave", "metal_bin"],
		"name": "PLAZMOVÁ MIKROVLNKA",
		"desc": "Kov v mikrovlnke! LMB/F odpáli masívny DING! plazmový výbuch!",
		"color": Color(0.78, 0.22, 1.0),
		"sfx": "explosion",
		"onomatopoeia": "DING! KABOOM!",
		"bonus_value": 4200,
	},
	{
		"id": "electro_shock",
		"pair": ["toaster", "water_cooler"],
		"name": "ELEKTROŠOKOVÝ KÚPEĽ",
		"desc": "Hriankovač + Voda! LMB zasiahne všetkých bleskom v okruhu 12 m!",
		"color": Color(0.15, 0.95, 1.0),
		"sfx": "zap",
		"onomatopoeia": "ZAP! 10,000V!",
		"bonus_value": 3800,
	},
	{
		"id": "grease_fireball",
		"pair": ["deep_fryer", "water_cooler"],
		"name": "TUKOVÁ OHNIVÁ GUĽA",
		"desc": "Voda do horúceho oleja! LMB/F spustí apokalyptickú ohnivú explóziu!",
		"color": Color(1.0, 0.36, 0.05),
		"sfx": "explosion",
		"onomatopoeia": "INFERNO! 🔥",
		"bonus_value": 4800,
	},
	{
		"id": "rocket_torpedo",
		"pair": ["gas_canister", "toaster"],
		"name": "RAKETOVÉ TORPÉDO",
		"desc": "Plynová bomba + Iskra! LMB vystrelí super-rýchle ničivé torpédo!",
		"color": Color(1.0, 0.22, 0.14),
		"sfx": "explosion",
		"onomatopoeia": "TORPÉDO! 💣",
		"bonus_value": 4500,
	},
	{
		"id": "metal_beyblade",
		"pair": ["blender", "metal_bin"],
		"name": "KOVOVÝ BEYBLADE",
		"desc": "Mixér + Kov! LMB ťa roztočí ako smrteľnú pílu, ktorá rozseká všetko okolo!",
		"color": Color(0.28, 1.0, 0.58),
		"sfx": "zap",
		"onomatopoeia": "SHRED! 🌪️",
		"bonus_value": 4000,
	},
]


static func get_prop(prop_type: String) -> Dictionary:
	if PROP_DATA.has(prop_type):
		return PROP_DATA[prop_type]
	return PROP_DATA["chair"]


static func check_forbidden_combo(type_a: String, type_b: String) -> Dictionary:
	if type_a.is_empty() or type_b.is_empty():
		return {}
	for combo in FORBIDDEN_COMBOS:
		var pair: Array = combo["pair"]
		if (type_a == pair[0] and type_b == pair[1]) or (type_a == pair[1] and type_b == pair[0]):
			return combo
	return {}
