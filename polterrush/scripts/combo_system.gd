class_name ComboSystem
extends RefCounted

const PROP_DATA: Dictionary = {
	"chair": {
		"name": "Kancelárska stolička", "short": "STOLIČKA",
		"speed": 17.4, "accel": 14.0, "jump": 8.4, "durability": 2, "value": 450,
		"ability_tag": "TURBO RAM", "action": "Rýchly náraz dopredu (rozbíja sklo)",
		"color": Color(1.0, 0.82, 0.08), "sfx": "whoosh", "onomatopoeia": "BONK!",
	},
	"extinguisher": {
		"name": "Hasiaci prístroj", "short": "HASIČÁK",
		"speed": 15.2, "accel": 12.0, "jump": 9.2, "durability": 2, "value": 650,
		"ability_tag": "ROCKET JET (DRŽ)", "action": "Drž LMB pre raketový pohon",
		"color": Color(0.98, 0.16, 0.18), "sfx": "hiss", "onomatopoeia": "THRUST!",
	},
	"microwave": {
		"name": "Mikrovlnka", "short": "MIKROVLNKA",
		"speed": 13.8, "accel": 16.0, "jump": 7.8, "durability": 2, "value": 1200,
		"ability_tag": "DING! IMPLÓZIA", "action": "Pritiahne a odhodí robotov okolo",
		"color": Color(0.18, 0.62, 1.0), "sfx": "ding", "onomatopoeia": "DING!",
	},
	"metal_bin": {
		"name": "Kovový kôš", "short": "KOV",
		"speed": 14.2, "accel": 15.0, "jump": 8.0, "durability": 3, "value": 380,
		"ability_tag": "HEAVY SLAM", "action": "Odolný štít + tvrdý kovový náraz",
		"color": Color(0.78, 0.84, 0.92), "sfx": "bonk", "onomatopoeia": "CLANG!",
	},
	"toaster": {
		"name": "Hriankovač", "short": "HRIANKOVAČ",
		"speed": 15.4, "accel": 18.0, "jump": 13.2, "durability": 1, "value": 520,
		"ability_tag": "SKY CATAPULT", "action": "Vystrelí ťa o celé poschodie vyššie",
		"color": Color(0.10, 0.92, 0.78), "sfx": "ding", "onomatopoeia": "POP!",
	},
	"water_cooler": {
		"name": "Chladnička / Voda", "short": "VODA",
		"speed": 12.8, "accel": 12.0, "jump": 7.5, "durability": 3, "value": 1600,
		"ability_tag": "CRYO WAVE", "action": "Mrazivá vlna spomalí a omráči robotov",
		"color": Color(0.24, 0.86, 1.0), "sfx": "bonk", "onomatopoeia": "FREEZE!",
	},
	"tv": {
		"name": "4K Televízor", "short": "4K TV",
		"speed": 14.2, "accel": 15.0, "jump": 8.2, "durability": 1, "value": 1900,
		"ability_tag": "EMP STUN", "action": "11m EMP vlna vyradí robotov na 3,5s",
		"color": Color(0.30, 0.88, 1.0), "sfx": "zap", "onomatopoeia": "EMP STUN!",
	},
	"laptop": {
		"name": "Firemný Laptop", "short": "LAPTOP",
		"speed": 18.6, "accel": 20.0, "jump": 9.8, "durability": 1, "value": 1450,
		"ability_tag": "RAZOR THROW", "action": "Bleskový presný hod do robota/skla",
		"color": Color(0.65, 0.88, 1.0), "sfx": "whoosh", "onomatopoeia": "SLICE!",
	},
	"sofa": {
		"name": "Kožená pohovka", "short": "POHOVKA",
		"speed": 13.6, "accel": 11.0, "jump": 7.2, "durability": 4, "value": 2800,
		"ability_tag": "BULLDOZER (4 HP)", "action": "Ťažký tankový náraz cez všetko",
		"color": Color(0.95, 0.56, 0.22), "sfx": "bonk", "onomatopoeia": "CRUSH!",
	},
	"speaker": {
		"name": "Štúdiový reproduktor", "short": "REPRODUKTOR",
		"speed": 14.5, "accel": 15.0, "jump": 8.2, "durability": 2, "value": 1100,
		"ability_tag": "BASS YEET", "action": "Basová vlna odhodí robotov do skiel",
		"color": Color(0.75, 0.30, 1.0), "sfx": "explosion", "onomatopoeia": "BASS DROP!",
	},
	"floor_lamp": {
		"name": "Stojaca lampa", "short": "LAMPA",
		"speed": 16.0, "accel": 17.0, "jump": 9.0, "durability": 1, "value": 640,
		"ability_tag": "FLASHBANG", "action": "Oslepí robotov (4s stun) + únik vzad",
		"color": Color(1.0, 0.94, 0.42), "sfx": "zap", "onomatopoeia": "FLASHBANG!",
	},
	"ceiling_fan": {
		"name": "Ventilátor", "short": "VENTILÁTOR",
		"speed": 16.5, "accel": 16.0, "jump": 12.2, "durability": 2, "value": 890,
		"ability_tag": "HELI LIFT (DRŽ)", "action": "Drž LMB pre vertikálne vznášanie",
		"color": Color(0.45, 0.96, 0.88), "sfx": "whoosh", "onomatopoeia": "LIFT!",
	},
	"coffee_machine": {
		"name": "Kávovar", "short": "KÁVOVAR",
		"speed": 15.2, "accel": 16.0, "jump": 8.5, "durability": 2, "value": 920,
		"ability_tag": "ESPRESSO SPRAY", "action": "Vriaci prúd pred tebou zničí ciele",
		"color": Color(0.92, 0.58, 0.22), "sfx": "hiss", "onomatopoeia": "SCALD!",
	},
	"radio": {
		"name": "Taktické rádio", "short": "RÁDIO",
		"speed": 16.8, "accel": 18.0, "jump": 9.2, "durability": 1, "value": 580,
		"ability_tag": "EMP JAMMER", "action": "Vyradí robotov a lasery v okolí 12m",
		"color": Color(0.28, 0.92, 1.0), "sfx": "zap", "onomatopoeia": "JAMMED!",
	},
	"deep_fryer": {
		"name": "Fritéza (Horúci olej)", "short": "FRITÉZA",
		"speed": 13.5, "accel": 14.0, "jump": 7.8, "durability": 3, "value": 1850,
		"ability_tag": "OIL SPLASH", "action": "Horúci kužeľ oleja spáli ciele pred tebou",
		"color": Color(1.0, 0.54, 0.08), "sfx": "hiss", "onomatopoeia": "SIZZLE!",
	},
	"gas_canister": {
		"name": "Plynová bomba", "short": "PLYN",
		"speed": 16.0, "accel": 13.0, "jump": 9.0, "durability": 1, "value": 950,
		"ability_tag": "THROW BOMB", "action": "Hodí výbušnú bombu (9m detonácia)",
		"color": Color(1.0, 0.28, 0.06), "sfx": "explosion", "onomatopoeia": "BOOM!",
	},
	"blender": {
		"name": "Kuchynský mixér", "short": "MIXÉR",
		"speed": 16.5, "accel": 18.0, "jump": 8.8, "durability": 2, "value": 780,
		"ability_tag": "SHRED DASH", "action": "Rotujúci sečný výpad vpred (1,2s)",
		"color": Color(0.32, 1.0, 0.55), "sfx": "zap", "onomatopoeia": "SHRED!",
	},
	"washer": {
		"name": "Priemyselná práčka", "short": "PRÁČKA",
		"speed": 12.6, "accel": 11.0, "jump": 7.2, "durability": 4, "value": 2400,
		"ability_tag": "SPIN TANK (4 HP)", "action": "Ťažký buldozér náraz (4 HP štít)",
		"color": Color(0.72, 0.86, 1.0), "sfx": "bonk", "onomatopoeia": "SPIN SLAM!",
	},
	"crate": {
		"name": "Skladová krabica", "short": "KRABICA",
		"speed": 16.2, "accel": 17.0, "jump": 9.0, "durability": 1, "value": 240,
		"ability_tag": "FAST THROW", "action": "Rýchly hod krabice na nepriateľa",
		"color": Color(0.86, 0.68, 0.42), "sfx": "bonk", "onomatopoeia": "SMASH!",
	},
}

const FORBIDDEN_COMBOS: Array[Dictionary] = [
	{
		"id": "turbo_drift", "pair": ["chair", "extinguisher"],
		"name": "TURBO ROCKET DRIFT", "action_tag": "ROCKET CHARGE",
		"reticle_tag": "[LMB] DRŽ: ROCKET BOOST",
		"hud_hint": "DRŽ [LMB]: Raketový pohon 130 km/h — prerážaj sklá aj robotov!",
		"desc": "Stolička + Hasičák: Extrémna raketová rýchlosť a prerážanie",
		"color": Color(1.0, 0.48, 0.08), "sfx": "hiss", "onomatopoeia": "TURBO!", "bonus_value": 2500,
	},
	{
		"id": "plasma_microwave", "pair": ["microwave", "metal_bin"],
		"name": "PLAZMOVÁ MIKROVLNKA", "action_tag": "FIRE PLASMA BOMB",
		"reticle_tag": "[LMB] 11m PLASMA NUKE",
		"hud_hint": "STLAČ [LMB]: Vystrelí plazmovú bombu (11m explózia, 2× DMG do Bossa)!",
		"desc": "Kov v mikrovlnke: LMB odpáli DING! plazmovú bombu",
		"color": Color(0.84, 0.34, 1.0), "sfx": "explosion", "onomatopoeia": "DING! KABOOM!", "bonus_value": 4200,
	},
	{
		"id": "electro_shock", "pair": ["toaster", "water_cooler"],
		"name": "ELEKTROŠOKOVÝ KÚPEĽ", "action_tag": "10,000V NOVA",
		"reticle_tag": "[LMB] 12m 10,000V ZAP",
		"hud_hint": "STLAČ [LMB]: Elektrická vlna 12m okolo teba + skok do vzduchu!",
		"desc": "Hriankovač + Voda: LMB zasiahne bleskom okruh 12 m",
		"color": Color(0.15, 0.95, 1.0), "sfx": "zap", "onomatopoeia": "10,000V ZAP!", "bonus_value": 3800,
	},
	{
		"id": "sonic_plasma", "pair": ["speaker", "microwave"],
		"name": "SONICKÁ PLAZMA", "action_tag": "FIRE SONIC BOMB",
		"reticle_tag": "[LMB] 12m SONIC BOMB",
		"hud_hint": "STLAČ [LMB]: Odpalí basovú plazmovú bombu — rozbije všetky sklá v okruhu!",
		"desc": "Reproduktor + Mikrovlnka: Masívna basová tlaková vlna",
		"color": Color(0.76, 0.36, 1.0), "sfx": "explosion", "onomatopoeia": "SONIC BOOM!", "bonus_value": 4400,
	},
	{
		"id": "tv_shortcircuit", "pair": ["tv", "water_cooler"],
		"name": "SKRATOVANÁ OBRAZOVKA", "action_tag": "FIRE ARC BOMB",
		"reticle_tag": "[LMB] 11m ARC EXPLOSION",
		"hud_hint": "STLAČ [LMB]: Hodí skratovanú 4K TV — vysokonapäťový výbuch + EMP!",
		"desc": "4K TV + Voda: Vysokonapäťový výbuch v celej zóne",
		"color": Color(0.18, 0.94, 1.0), "sfx": "zap", "onomatopoeia": "SHORT CIRCUIT!", "bonus_value": 4100,
	},
	{
		"id": "flashbang_smoke", "pair": ["floor_lamp", "extinguisher"],
		"name": "FLASHBANG DYMOVNICA", "action_tag": "LAUNCH FLASHBOMB",
		"reticle_tag": "[LMB] FLASHBOMB + JUMP",
		"hud_hint": "STLAČ [LMB]: Vystrelí oslepujúcu nálož + raketovo ťa katapultuje!",
		"desc": "Lampa + Hasičák: Oslepujúci výbuch + raketový únik",
		"color": Color(1.0, 0.92, 0.35), "sfx": "explosion", "onomatopoeia": "FLASHBANG!", "bonus_value": 3400,
	},
	{
		"id": "grease_fireball", "pair": ["deep_fryer", "water_cooler"],
		"name": "TUKOVÁ OHNIVÁ GUĽA", "action_tag": "FIRE INFERNO",
		"reticle_tag": "[LMB] 13m FIRE INFERNO",
		"hud_hint": "STLAČ [LMB]: Apokalyptická ohnivá guľa — zničí skupinu aj štít Bossa!",
		"desc": "Voda do horúceho oleja: Apokalyptická ohnivá explózia",
		"color": Color(1.0, 0.40, 0.08), "sfx": "explosion", "onomatopoeia": "INFERNO!", "bonus_value": 4800,
	},
	{
		"id": "rocket_torpedo", "pair": ["gas_canister", "toaster"],
		"name": "RAKETOVÉ TORPÉDO", "action_tag": "LAUNCH TORPEDO",
		"reticle_tag": "[LMB] SUPERSONIC TORPEDO",
		"hud_hint": "STLAČ [LMB]: Nadzvukové výbušné torpédo — 2× DMG a preráža UV štít!",
		"desc": "Plyn + Iskra: Nadzvukové výbušné torpédo",
		"color": Color(1.0, 0.26, 0.14), "sfx": "explosion", "onomatopoeia": "TORPEDO!", "bonus_value": 4500,
	},
	{
		"id": "metal_beyblade", "pair": ["blender", "metal_bin"],
		"name": "KOVOVÝ BEYBLADE", "action_tag": "SPIN SAWBLADE",
		"reticle_tag": "[LMB] 3.6s SAWBLADE SPIN",
		"hud_hint": "STLAČ [LMB]: Zmení ťa na nezničiteľnú pílu (3.6s) — rozsekaj robotov!",
		"desc": "Mixér + Kov: Rotujúca oceľová píla ničí všetko v okolí",
		"color": Color(0.28, 1.0, 0.58), "sfx": "zap", "onomatopoeia": "BEYBLADE!", "bonus_value": 4000,
	},
	{
		"id": "centrifuge_cannon", "pair": ["washer", "metal_bin"],
		"name": "ODSTREDIVKOVÝ KANÓN", "action_tag": "SPIN TORNADO",
		"reticle_tag": "[LMB] 3.6s METAL TORNADO",
		"hud_hint": "STLAČ [LMB]: Roztočí ťa ako oceľové tornádo — zmetie celú miestnosť!",
		"desc": "Práčka + Kov: Nezastaviteľné kovové tornádo",
		"color": Color(0.55, 0.88, 1.0), "sfx": "explosion", "onomatopoeia": "CENTRIFUGE!", "bonus_value": 4300,
	},
]


static func get_prop(prop_type: String) -> Dictionary:
	if PROP_DATA.has(prop_type):
		return PROP_DATA[prop_type]
	return PROP_DATA["chair"]


static func check_forbidden_combo(type_a: String, type_b: String) -> Dictionary:
	if type_a.is_empty() or type_b.is_empty() or type_a == type_b:
		return {}
	for combo in FORBIDDEN_COMBOS:
		var pair: Array = combo["pair"]
		if (pair[0] == type_a and pair[1] == type_b) or (pair[0] == type_b and pair[1] == type_a):
			return combo
	return {}


static func get_combo_partners_for(prop_type: String) -> Array[Dictionary]:
	# Returns every compatible partner prop & resulting combo so HUD & world highlights guide the player clearly!
	var out: Array[Dictionary] = []
	if prop_type.is_empty():
		return out
	for combo in FORBIDDEN_COMBOS:
		var pair: Array = combo["pair"]
		if pair[0] == prop_type:
			out.append({"partner": String(pair[1]), "partner_short": String(get_prop(String(pair[1]))["short"]), "combo": combo})
		elif pair[1] == prop_type:
			out.append({"partner": String(pair[0]), "partner_short": String(get_prop(String(pair[0]))["short"]), "combo": combo})
	return out
