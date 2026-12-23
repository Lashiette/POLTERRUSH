class_name ComboSystem
extends RefCounted

const PROP_DATA: Dictionary = {
	"chair": {
		"name": "Kancelárska stolička",
		"short": "STOLIČKA",
		"speed": 17.5,
		"accel": 14.0,
		"jump": 8.2,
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
		"speed": 15.5,
		"accel": 12.0,
		"jump": 9.0,
		"durability": 2,
		"value": 650,
		"action": "LMB: Raketová tryska",
		"color": Color(0.95, 0.14, 0.14),
		"sfx": "hiss",
		"onomatopoeia": "FSSSSSH!",
	},
	"microwave": {
		"name": "Mikrovlnka",
		"short": "MIKROVLNKA",
		"speed": 13.5,
		"accel": 16.0,
		"jump": 7.6,
		"durability": 2,
		"value": 1200,
		"action": "LMB: DING! Tlaková vlna",
		"color": Color(0.18, 0.56, 0.98),
		"sfx": "ding",
		"onomatopoeia": "DING!",
	},
	"metal_bin": {
		"name": "Kovový kôš",
		"short": "KOV",
		"speed": 14.0,
		"accel": 15.0,
		"jump": 7.8,
		"durability": 3,
		"value": 350,
		"action": "LMB: Ťažký kovový náraz",
		"color": Color(0.76, 0.80, 0.86),
		"sfx": "bonk",
		"onomatopoeia": "CLANG!",
	},
	"toaster": {
		"name": "Hriankovač",
		"short": "HRIANKOVAČ",
		"speed": 15.0,
		"accel": 18.0,
		"jump": 12.8,
		"durability": 1,
		"value": 520,
		"action": "LMB: Katapult skok!",
		"color": Color(0.10, 0.85, 0.72),
		"sfx": "ding",
		"onomatopoeia": "POP!",
	},
	"water_cooler": {
		"name": "Automat na vodu",
		"short": "VODA",
		"speed": 12.5,
		"accel": 12.0,
		"jump": 7.2,
		"durability": 3,
		"value": 1600,
		"action": "LMB: Vodný baranidlo náraz",
		"color": Color(0.28, 0.84, 1.0),
		"sfx": "bonk",
		"onomatopoeia": "SPLASH!",
	},
}

const FORBIDDEN_COMBOS: Array[Dictionary] = [
	{
		"id": "turbo_drift",
		"pair": ["chair", "extinguisher"],
		"name": "TURBO ROCKET DRIFT",
		"desc": "Stolička + Hasičák = Šialená raketová rýchlosť a prerážanie!",
		"color": Color(1.0, 0.48, 0.08),
		"sfx": "hiss",
		"onomatopoeia": "TURBO BONK!",
		"bonus_value": 2500,
	},
	{
		"id": "plasma_microwave",
		"pair": ["microwave", "metal_bin"],
		"name": "PLAZMOVÁ MIKROVLNKA",
		"desc": "Kov v mikrovlnke! LMB alebo hod odpáli masívny DING! plazmový výbuch!",
		"color": Color(0.78, 0.22, 1.0),
		"sfx": "explosion",
		"onomatopoeia": "DING! KABOOM!",
		"bonus_value": 4200,
	},
	{
		"id": "electro_shock",
		"pair": ["toaster", "water_cooler"],
		"name": "ELEKTROŠOKOVÝ KÚPEĽ",
		"desc": "Hriankovač + Voda! LMB alebo hod zasiahne všetkých bleskom v okolí 10 m!",
		"color": Color(0.15, 0.95, 1.0),
		"sfx": "zap",
		"onomatopoeia": "ZAP! 10,000V!",
		"bonus_value": 3800,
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
