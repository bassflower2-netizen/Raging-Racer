extends RefCounted
## Canonical identities from docs/VEHICLES_AND_WORLDS.md.
## Qualitative fit is provisional, never a physics multiplier or a route permission.
const VEHICLES: Array = [
 {
  "id": "V01",
  "name": "Dune-Viper MK-IV",
  "home": "P01",
  "drive_mode": "paddle_wheels",
  "construction": "Extrem flacher keilförmiger Buggy, vier große sandabweisende Paddel-Turbinenräder, tiefer Schwerpunkt, offener Heckmotor.",
  "appearance": "Matte Ocker-/Rostrot-Tarnung, verchromte Hitzeschilde, verspiegeltes sandgestrahltes Visier.",
  "offense": {
   "kind": "homing_energy_missiles",
   "description": "Zwei ausklappbare zielsuchende Mikro-Raketenwerfer in vorderen Kotflügeln unter Panzerklappen."
  },
  "defense": {
   "kind": "heat_diffuser"
  },
  "rear": {
   "kind": "spike_hazard"
  },
  "defense_and_rear": "Rotierender Heck-Hitzeschild-Diffusor und Krähenfuß-/Nagelwerfer mit glühenden Titan-Stacheln.",
  "home_fit": "Sandtraktion, Hitzebeständigkeit und Stabilität in Dünen.",
  "strengths": [
   "sand_heat",
   "volcanic_heat",
   "gravel_jumps"
  ],
  "weaknesses": [
   "ice",
   "water",
   "high_gravity"
  ]
 },
 {
  "id": "V02",
  "name": "Cryo-Fang X7",
  "home": "P02",
  "drive_mode": "spikes_and_skids",
  "construction": "Halbketten-Gleiter mit beheizten Titan-Spikereifen vorne und zwei magnetischen Gleitkufen hinten.",
  "appearance": "Eisblau/weißes Verbundglas-Chassis, orange Heizdrähte, Schneepflug, Nebelscheinwerfer.",
  "offense": {
   "kind": "twin_laser",
   "description": "Dachmontierte kryogen gekühlte Zwillings-Laserkanone mit schnellen präzisen Impulsen."
  },
  "defense": {
   "kind": "reactive_armor"
  },
  "rear": {
   "kind": "freeze_mines"
  },
  "defense_and_rear": "Schräge schwere Reaktiv-Panzerplatten und Heck-Flüssigstickstoff-/Minenwerfer.",
  "home_fit": "Eistraktion und Schneefahrbarkeit.",
  "strengths": [
   "ice"
  ],
  "weaknesses": [
   "sand_heat",
   "volcanic_heat",
   "water"
  ]
 },
 {
  "id": "V03",
  "name": "Mire-Crusher 8x8",
  "home": "P03",
  "drive_mode": "balloon_8x8",
  "construction": "Acht unabhängig gefederte Ballonreifen mit tiefem Schaufelprofil und hochgelegter Schnorchel-Antrieb.",
  "appearance": "Olivgrün/schwarz, schlammverkrusteter Überrollkäfig, Frontseilwinden und Korrosionsschutz.",
  "offense": {
   "kind": "plasma_orbs",
   "description": "Zwei schwere seitliche Plasmakanonen mit überhitzten Energiebällen."
  },
  "defense": {
   "kind": "mud_deflector"
  },
  "rear": {
   "kind": "tar_oil"
  },
  "defense_and_rear": "Schlamm-/Splitterabweiser an Radkästen, Heck-Teer-/Öl-Sprüher.",
  "home_fit": "Traktion und Tragfähigkeit auf weichem Untergrund.",
  "strengths": [
   "mud",
   "gravel_jumps"
  ],
  "weaknesses": [
   "crosswind",
   "wet_urban"
  ]
 },
 {
  "id": "V04",
  "name": "Magma-Breaker V12",
  "home": "P04",
  "drive_mode": "tracks",
  "construction": "Schwer gepanzerter Ketten-Racer, hitzeresistente Keramik-Laufrollen, breites pflugartiges Frontschild.",
  "appearance": "Obsidian-Schwarz, rot glühende Kühlrippen, sichtbares Plasma-Kühlsystem.",
  "offense": {
   "kind": "area_salvo",
   "description": "Schwerer Dach-Mehrfach-Raketenwerfer mit ungelenkten Flächensalven."
  },
  "defense": {
   "kind": "thermal_armor"
  },
  "rear": {
   "kind": "proximity_mines"
  },
  "defense_and_rear": "Thermokeramik-Schottpanzerung am Cockpit und magnetische Annäherungsminen aus Heckdispenser.",
  "home_fit": "Hitze-/Ascheresistenz und robuste Traktion.",
  "strengths": [
   "volcanic_heat",
   "high_gravity"
  ],
  "weaknesses": [
   "water",
   "crosswind",
   "wet_urban"
  ]
 },
 {
  "id": "V05",
  "name": "Hydro-Dart S9",
  "home": "P05",
  "drive_mode": "amphibious_hydrofoil",
  "construction": "Amphibischer Tragflügel-Katamaran, einziehbare Räder für Korallenriffe, zwei Wasserstrahl-Turbinen.",
  "appearance": "Carbon-Chassis Tiefsee-Türkis/Neon-Gelb, wasserabweisende Nano-Beschichtung, hoher stabilisierender Heckspoiler.",
  "offense": {
   "kind": "pulse_laser",
   "description": "Zwei Bug-Impuls-Laser für Regen und Gischt."
  },
  "defense": {
   "kind": "water_screen"
  },
  "rear": {
   "kind": "emp_mines"
  },
  "defense_and_rear": "Wasserwand-Generator als Sichtbarriere und EMP-Minenwerfer unter Heckspoiler.",
  "home_fit": "Wasserfahrt und Regenverträglichkeit.",
  "strengths": [
   "water"
  ],
  "weaknesses": [
   "high_gravity",
   "gravel_jumps"
  ]
 },
 {
  "id": "V06",
  "name": "Gale-Phantom GT",
  "home": "P06",
  "drive_mode": "antigravity",
  "construction": "Antigravitations-Gleiter mit vier schwenkbaren Schubdüsen an Auslegern gegen Seitenwind.",
  "appearance": "Ultraleichtes skelettiertes Titan, transparente Energie-Leitflächen, mattsilberne Lackierung, blaue Ionen-Triebwerke.",
  "offense": {
   "kind": "rapid_plasma",
   "description": "Unter dem Rumpf hängende Rotations-Plasmakanone mit hoher Feuerrate."
  },
  "defense": {
   "kind": "energy_shield"
  },
  "rear": {
   "kind": "kinetic_hazard"
  },
  "defense_and_rear": "Flügelspitzen-Energieschild-Emitter, Heck-Kinetik-Nagelwerfer.",
  "home_fit": "Windstabilität und Antigravitations-Traversierung.",
  "strengths": [
   "crosswind"
  ],
  "weaknesses": [
   "high_gravity",
   "vegetation"
  ]
 },
 {
  "id": "V07",
  "name": "Acid-Runner K2",
  "home": "P07",
  "drive_mode": "polymer_6x6",
  "construction": "Hochbeiniger Sechsrad-Crawler, luftlose säurebeständige Polymer-Wabenreifen, hermetische Kabine.",
  "appearance": "Warn-Gelb/Anthrazit, äußere Filterrohre, grüne Seitendrucktanks, verstärktes Panzerglas.",
  "offense": {
   "kind": "corrosive_plasma",
   "description": "Zwei seitliche Säure-Plasma-Werfer mit Panzerungs- und Kurzschlusseffekt im Spiel."
  },
  "defense": {
   "kind": "sacrificial_armor"
  },
  "rear": {
   "kind": "corrosive_trail"
  },
  "defense_and_rear": "Opfer-Verbundpanzerung mit austauschbaren Platten und Heck-Ätzölspur.",
  "home_fit": "Säure-/Korrosionsresistenz und Traktion.",
  "strengths": [
   "corrosion",
   "mud"
  ],
  "weaknesses": [
   "volcanic_heat",
   "low_gravity"
  ]
 },
 {
  "id": "V08",
  "name": "Gravity-Titan",
  "home": "P08",
  "drive_mode": "heavy_tracks",
  "construction": "Massiver flacher Racer auf sechs breiten Schwerlast-Raupenketten, kompakter fiktiver Fusionsantrieb.",
  "appearance": "Kantiges Grau/Kupfer, große Stoßdämpfer, massive Front-Rammschutzbügel.",
  "offense": {
   "kind": "heavy_homing",
   "description": "Zwei schwere Lenkraketen-Pods an Chassis-Schultern."
  },
  "defense": {
   "kind": "reactive_bulkhead"
  },
  "rear": {
   "kind": "gravity_mines"
  },
  "defense_and_rear": "Schott-Panzerung mit reaktiven Sprengkacheln an Front/Seiten, Heck-Schwerkraftminen.",
  "home_fit": "Hochgravitationstauglichkeit und Gerölltraktion.",
  "strengths": [
   "high_gravity"
  ],
  "weaknesses": [
   "water",
   "crosswind",
   "wet_urban"
  ]
 },
 {
  "id": "V09",
  "name": "Spore-Stalker",
  "home": "P09",
  "drive_mode": "articulated_buggy",
  "construction": "Wendiger gelenkiger Buggy, lange Federwege, Sägeblätter an vorderen Querlenkern zum Durchtrennen von Ranken.",
  "appearance": "Organisch geschwungen, Dunkelviolett/Biolumineszenz-Grün, umlaufender Stahlgeflecht-Käfig.",
  "offense": {
   "kind": "cutting_laser",
   "description": "Präziser Hochenergie-Schnittlaser auf beweglichem Turm."
  },
  "defense": {
   "kind": "vegetation_cage"
  },
  "rear": {
   "kind": "spore_oil"
  },
  "defense_and_rear": "Splitter-/Astabweiser-Käfig, Haftöl-/Sporendispenser mit Sicht- und Sensorikeffekt.",
  "home_fit": "Agilität in Bewuchs und Hindernissen.",
  "strengths": [
   "vegetation",
   "gravel_jumps"
  ],
  "weaknesses": [
   "volcanic_heat",
   "high_gravity"
  ]
 },
 {
  "id": "V10",
  "name": "Canyon-Wraith",
  "home": "P10",
  "drive_mode": "trophy_truck",
  "construction": "Breiter Trophy-Truck, große Federwege, verstärkte Querlenker, grobstollige Kevlar-Reifen für harte Sprunglandungen.",
  "appearance": "Terrakotta/Mattschwarz, offener Heckrohrrahmen, zwei Ersatzräder als Heckschutz, staubgeschützte Turbineneinlässe.",
  "offense": {
   "kind": "rapid_rockets",
   "description": "Vier versteckte Schnellfeuer-Raketenrohre unter Kühlergrill."
  },
  "defense": {
   "kind": "impact_frame"
  },
  "rear": {
   "kind": "drift_hazard"
  },
  "defense_and_rear": "Überrollbügel und Seitenaufprall-Träger, Schrapnell-Nagelwerfer beim Drift.",
  "home_fit": "Schottertraktion, Federweg und Landestabilität.",
  "strengths": [
   "gravel_jumps",
   "sand_heat"
  ],
  "weaknesses": [
   "ice",
   "water"
  ]
 },
 {
  "id": "V11",
  "name": "Zero-G Striker",
  "home": "P11",
  "drive_mode": "magnetic_wheels_rcs",
  "construction": "Drahtgitter-Reifen mit magnetischer Haftung, zwölf kleine RCS-Steuerdüsen oben zur Bodenrückführung bei Sprüngen.",
  "appearance": "Goldfolien-Isolierung als allgemeine Raumfahrtästhetik, weiße Keramikpanzerung, sichtbare Tanks und schwarze Solar-Kühlflügel; keine fremden Logos.",
  "offense": {
   "kind": "vacuum_plasma",
   "description": "Zwillingsläufiger Vakuum-Plasmablaster auf Motorhaube."
  },
  "defense": {
   "kind": "micrometeorite_armor"
  },
  "rear": {
   "kind": "magnetic_mines"
  },
  "defense_and_rear": "Mikrometeoriten-Schildplatten an exponierten Kanten, an metallischen Gegnern haftende Magnetminen.",
  "home_fit": "Bodenhaftung und Kontrolle bei geringer Gravitation.",
  "strengths": [
   "low_gravity"
  ],
  "weaknesses": [
   "mud",
   "high_gravity"
  ]
 },
 {
  "id": "V12",
  "name": "Neon-Bastion",
  "home": "P12",
  "drive_mode": "all_wheel_steering",
  "construction": "Tiefer schwerer Straßen-Interceptor, Allradlenkung, breite Slicks mit aktivem Profil, Wolfram-Front-Rammbock.",
  "appearance": "Mattes Dunkelblau, magentafarbene Neon-Konturen, gepanzerte Hecklamellen, große Diffusoren.",
  "offense": {
   "kind": "side_pulse_laser",
   "description": "Zwei aus Seitentüren ausfahrende Impuls-Laserbatterien."
  },
  "defense": {
   "kind": "side_ram_plates"
  },
  "rear": {
   "kind": "oil_fire_mines"
  },
  "defense_and_rear": "Ausfahrbare Seiten-Rammplatten und kombinierter Heck-Öl-/Brandminen-Werfer.",
  "home_fit": "Straßenhandling und Kontrolle in engen Häuserschluchten.",
  "strengths": [
   "wet_urban"
  ],
  "weaknesses": [
   "sand_heat",
   "mud",
   "gravel_jumps"
  ]
 }
]
const WORLDS: Array = [
 {
  "id": "P01",
  "name": "DESERT-01",
  "environment": "Endlose Sanddünen und Hitze.",
  "challenge": "sand_heat",
  "gravity_factor": null
 },
 {
  "id": "P02",
  "name": "Glacies",
  "environment": "Ewiges Eis und Blizzards.",
  "challenge": "ice",
  "gravity_factor": null
 },
 {
  "id": "P03",
  "name": "Bog-Prime",
  "environment": "Tiefer Sumpf und Treibsand.",
  "challenge": "mud",
  "gravity_factor": null
 },
 {
  "id": "P04",
  "name": "Vulcanis",
  "environment": "Vulkanasche und Lavaströme.",
  "challenge": "volcanic_heat",
  "gravity_factor": null
 },
 {
  "id": "P05",
  "name": "Pelagia",
  "environment": "Seichte Ozeane und Monsunregen.",
  "challenge": "water",
  "gravity_factor": null
 },
 {
  "id": "P06",
  "name": "Aeolus",
  "environment": "Schwebende Felsinseln und Orkanwinde.",
  "challenge": "crosswind",
  "gravity_factor": null
 },
 {
  "id": "P07",
  "name": "Corrosia",
  "environment": "Säureseen und giftige Dämpfe.",
  "challenge": "corrosion",
  "gravity_factor": null
 },
 {
  "id": "P08",
  "name": "Baryon",
  "environment": "Dreifache Schwerkraft und Geröllwüsten.",
  "challenge": "high_gravity",
  "gravity_factor": 3
 },
 {
  "id": "P09",
  "name": "Mycelia",
  "environment": "Bioreaktiver Dschungel und Riesenpilze.",
  "challenge": "vegetation",
  "gravity_factor": null
 },
 {
  "id": "P10",
  "name": "Rubicon",
  "environment": "Trockene Canyons und Schotterpisten.",
  "challenge": "gravel_jumps",
  "gravity_factor": null
 },
 {
  "id": "P11",
  "name": "Selene-V",
  "environment": "Luftleerer Mond mit geringer Schwerkraft.",
  "challenge": "low_gravity",
  "gravity_factor": null
 },
 {
  "id": "P12",
  "name": "Aethelgard",
  "environment": "Verlassene regennasse Megacity-Ruinen.",
  "challenge": "wet_urban",
  "gravity_factor": null
 }
]

static func vehicles() -> Array:
	return VEHICLES.duplicate(true)

static func worlds() -> Array:
	return WORLDS.duplicate(true)

static func vehicle(id: String) -> Dictionary:
	for item: Dictionary in VEHICLES:
		if item["id"] == id:
			return item.duplicate(true)
	return {}

static func world(id: String) -> Dictionary:
	for item: Dictionary in WORLDS:
		if item["id"] == id:
			return item.duplicate(true)
	return {}

static func assess(vehicle_id: String, world_id: String) -> Dictionary:
	var v := vehicle(vehicle_id)
	var w := world(world_id)
	if v.is_empty() or w.is_empty():
		return {}
	var challenge: String = w["challenge"]
	var fit := "unassessed"
	if challenge in v["strengths"]:
		fit = "advantage"
	elif challenge in v["weaknesses"]:
		fit = "disadvantage"
	return {"vehicle": vehicle_id, "world": world_id, "challenge": challenge, "fit": fit, "home": v["home"] == world_id, "provisional": true}

static func all_pairs() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for v: Dictionary in VEHICLES:
		for w: Dictionary in WORLDS:
			result.append(assess(v["id"], w["id"]))
	return result
