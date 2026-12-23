class_name ComboSystem
extends RefCounted

const PROP_DATA: Dictionary = {
	"chair": {
		"name": "Kancelárska stolička", "short": "STOLIČKA",
		"speed": 17.2, "accel": 14.0, "jump": 8.4, "durability": 2, "value": 450,
		"action": "LMB: Turbo Drift Dash", "color": Color(1.0, 0.82, 0.08), "sfx": "bonk", "onomatopoeia": "BONK!",
	},
	"extinguisher": {
		"name": "Hasiaci prístroj", "short": "HASIČÁK",
		"speed": 15.2, "accel": 12.0, "jump": 9.2, "durability": 2, "value": 650,
		"action": "LMB (drž): Raketová tryska", "color": Color(0.98, 0.16, 0.18), "sfx": "hiss", "onomatopoeia": "THRUST!",
	},
	"microwave": {
		"name": "Mikrovlnka", "short": "MIKROVLNKA",
		"speed": 13.8, "accel": 16.0, "jump": 7.8, "durability": 2, "value": 1200,
		"action": "LMB: DING! Tlaková vlna", "color": Color(0.18, 0.62, 1.0), "sfx": "ding", "onomatopoeia": "DING!",
	},
	"metal_bin": {
		"name": "Kovový kôš", "short": "KOV",
		"speed": 14.2, "accel": 15.0, "jump": 8.0, "durability": 3, "value": 380,
		"action": "LMB: Ťažký kovový náraz", "color": Color(0.78, 0.84, 0.92), "sfx": "bonk", "onomatopoeia": "CLANG!",
	},
	"toaster": {
		"name": "Hriankovač", "short": "HRIANKOVAČ",
		"speed": 15.2, "accel": 18.0, "jump": 13.0, "durability": 1, "value": 520,
		"action": "LMB: Katapult skok", "color": Color(0.10, 0.92, 0.78), "sfx": "ding", "onomatopoeia": "POP!",
	},
	"water_cooler": {
		"name": "Chladnička / Voda", "short": "VODA",
		"speed": 12.8, "accel": 12.0, "jump": 7.5, "durability": 3, "value": 1600,
		"action": "LMB: Mrazivý náraz", "color": Color(0.24, 0.86, 1.0), "sfx": "bonk", "onomatopoeia": "SPLASH!",
	},
	"tv": {
		"name": "4K Televízor", "short": "TV",
		"speed": 14.2, "accel": 15.0, "jump": 8.2, "durability": 1, "value": 1900,
		"action": "LMB: Skrat obrazovky", "color": Color(0.30, 0.88, 1.0), "sfx": "zap", "onomatopoeia": "STATIC!",
	},
	"laptop": {
		"name": "Firemný Laptop", "short": "LAPTOP",
		"speed": 18.5, "accel": 20.0, "jump": 9.8, "durability": 1, "value": 1450,
		"action": "LMB / F: Bleskový hod", "color": Color(0.65, 0.88, 1.0), "sfx": "whoosh", "onomatopoeia": "SLICE!",
	},
	"sofa": {
		"name": "Kožená pohovka", "short": "POHOVKA",
		"speed": 13.5, "accel": 11.0, "jump": 7.2, "durability": 4, "value": 2800,
		"action": "LMB: Buldozér náraz", "color": Color(0.95, 0.56, 0.22), "sfx": "bonk", "onomatopoeia": "CRUSH!",
	},
	"speaker": {
		"name": "Štúdiový reproduktor", "short": "REPRODUKTOR",
		"speed": 14.5, "accel": 15.0, "jump": 8.2, "durability": 2, "value": 1100,
		"action": "LMB: Sonický bass výbuch", "color": Color(0.75, 0.30, 1.0), "sfx": "explosion", "onomatopoeia": "BASS DROP!",
	},
	"floor_lamp": {
		"name": "Stojaca lampa", "short": "LAMPA",
		"speed": 16.0, "accel": 17.0, "jump": 9.0, "durability": 1, "value": 640,
		"action": "LMB: Flashbang záblesk", "color": Color(1.0, 0.94, 0.42), "sfx": "zap", "onomatopoeia": "FLASH!",
	},
	"ceiling_fan": {
		"name": "Ventilátor", "short": "VENTILÁTOR",
		"speed": 16.5, "accel": 16.0, "jump": 12.2, "durability": 2, "value": 890,
		"action": "LMB: Vznášací turbo impulz", "color": Color(0.45, 0.96, 0.88), "sfx": "whoosh", "onomatopoeia": "WHOOSH!",
	},
	"coffee_machine": {
		"name": "Kávovar", "short": "KÁVOVAR",
		"speed": 15.2, "accel": 16.0, "jump": 8.5, "durability": 2, "value": 920,
		"action": "LMB: Vriaci espresso výstrek", "color": Color(0.92, 0.58, 0.22), "sfx": "hiss", "onomatopoeia": "SCALD!",
	},
	"radio": {
		"name": "Taktické rádio", "short": "RÁDIO",
		"speed": 16.8, "accel": 18.0, "jump": 9.2, "durability": 1, "value": 580,
		"action": "LMB: EMP rušička", "color": Color(0.28, 0.92, 1.0), "sfx": "zap", "onomatopoeia": "EMP!",
	},
	"deep_fryer": {
		"name": "Fritéza (Horúci olej)", "short": "FRITÉZA",
		"speed": 13.5, "accel": 14.0, "jump": 7.8, "durability": 3, "value": 1850,
		"action": "LMB: Rozstrek horúceho oleja", "color": Color(1.0, 0.54, 0.08), "sfx": "hiss", "onomatopoeia": "SIZZLE!",
	},
	"gas_canister": {
		"name": "Plynová bomba", "short": "PLYN",
		"speed": 16.0, "accel": 13.0, "jump": 9.0, "durability": 1, "value": 950,
		"action": "LMB / F: Výbušný náraz", "color": Color(1.0, 0.28, 0.06), "sfx": "explosion", "onomatopoeia": "BOOM!",
	},
	"blender": {
		"name": "Kuchynský mixér", "short": "MIXÉR",
		"speed": 16.5, "accel": 18.0, "jump": 8.8, "durability": 2, "value": 780,
		"action": "LMB: Vírivý rez", "color": Color(0.32, 1.0, 0.55), "sfx": "zap", "onomatopoeia": "SHRED!",
	},
	"washer": {
		"name": "Priemyselná práčka", "short": "PRÁČKA",
		"speed": 12.6, "accel": 11.0, "jump": 7.2, "durability": 4, "value": 2400,
		"action": "LMB: Ťažká odstredivka", "color": Color(0.72, 0.86, 1.0), "sfx": "bonk", "onomatopoeia": "SPIN SLAM!",
	},
	"crate": {
		"name": "Skladová krabica", "short": "KRABICA",
		"speed": 16.2, "accel": 17.0, "jump": 9.0, "durability": 1, "value": 240,
		"action": "LMB: Rýchly náraz", "color": Color(0.86, 0.68, 0.42), "sfx": "bonk", "onomatopoeia": "SMASH!",
	},
}

const FORBIDDEN_COMBOS: Array[Dictionary] = [
	{
		"id": "turbo_drift", "pair": ["chair", "extinguisher"],
		"name": "TURBO ROCKET DRIFT", "desc": "Stolička + Hasičák: Extrémna raketová rýchlosť a prerážanie",
		"color": Color(1.0, 0.48, 0.08), "sfx": "hiss", "onomatopoeia": "TURBO!", "bonus_value": 2500,
	},
	{
		"id": "plasma_microwave", "pair": ["microwave", "metal_bin"],
		"name": "PLAZMOVÁ MIKROVLNKA", "desc": "Kov v mikrovlnke: LMB/F odpáli DING! plazmovú bombu",
		"color": Color(0.78, 0.22, 1.0), "sfx": "explosion", "onomatopoeia": "DING! KABOOM!", "bonus_value": 4200,
	},
	{
		"id": "electro_shock", "pair": ["toaster", "water_cooler"],
		"name": "ELEKTROŠOKOVÝ KÚPEĽ", "desc": "Hriankovač + Voda: LMB zasiahne bleskom okruh 12 m",
		"color": Color(0.15, 0.95, 1.0), "sfx": "zap", "onomatopoeia": "10,000V ZAP!", "bonus_value": 3800,
	},
	{
		"id": "sonic_plasma", "pair": ["speaker", "microwave"],
		"name": "SONICKÁ PLAZMA", "desc": "Reproduktor + Mikrovlnka: Masívna basová tlaková vlna",
		"color": Color(0.72, 0.26, 1.0), "sfx": "explosion", "onomatopoeia": "SONIC BOOM!", "bonus_value": 4400,
	},
	{
		"id": "tv_shortcircuit", "pair": ["tv", "water_cooler"],
		"name": "SKRATOVANÁ OBRAZOVKA", "desc": "4K TV + Voda: Vysokonapäťový výbuch v celej zóne",
		"color": Color(0.18, 0.90, 1.0), "sfx": "zap", "onomatopoeia": "SHORT CIRCUIT!", "bonus_value": 4100,
	},
	{
		"id": "flashbang_smoke", "pair": ["floor_lamp", "extinguisher"],
		"name": "FLASHBANG DYMOVNICA", "desc": "Lampa + Hasičák: Oslepujúci výbuch + raketový únik",
		"color": Color(1.0, 0.92, 0.35), "sfx": "explosion", "onomatopoeia": "FLASHBANG!", "bonus_value": 3400,
	},
	{
		"id": "grease_fireball", "pair": ["deep_fryer", "water_cooler"],
		"name": "TUKOVÁ OHNIVÁ GUĽA", "desc": "Voda do horúceho oleja: Apokalyptická ohnivá explózia",
		"color": Color(1.0, 0.36, 0.05), "sfx": "explosion", "onomatopoeia": "INFERNO!", "bonus_value": 4800,
	},
	{
		"id": "rocket_torpedo", "pair": ["gas_canister", "toaster"],
		"name": "RAKETOVÉ TORPÉDO", "desc": "Plyn + Iskra: Nadzvukové výbušné torpédo",
		"color": Color(1.0, 0.22, 0.14), "sfx": "explosion", "onomatopoeia": "TORPEDO!", "bonus_value": 4500,
	},
	{
		"id": "metal_beyblade", "pair": ["blender", "metal_bin"],
		"name": "KOVOVÝ BEYBLADE", "desc": "Mixér + Kov: Rotujúca oceľová píla ničí všetko v okolí",
		"color": Color(0.28, 1.0, 0.58), "sfx": "zap", "onomatopoeia": "BEYBLADE!", "bonus_value": 4000,
	},
	{
		"id": "centrifuge_cannon", "pair": ["washer", "metal_bin"],
		"name": "ODSTREDIVKOVÝ KANÓN", "desc": "Práčka + Kov: Nezastaviteľné kovové tornádo",
		"color": Color(0.55, 0.85, 1.0), "sfx": "explosion", "onomatopoeia": "CENTRIFUGE!", "bonus_value": 4300,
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
