extends RefCounted
## V2.3.5 — dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 480, "map": "carpentry", "point": "matheus_workbench", "activity": "commute_work"},
	{"minute": 540, "map": "carpentry", "point": "matheus_workbench", "activity": "work"},
	{"minute": 720, "map": "carpentry", "point": "matheus_lunch", "activity": "meal"},
	{"minute": 780, "map": "village", "point": "matheus_construction", "activity": "construction"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1200, "map": "carvalho_house", "point": "matheus_hobby", "activity": "woodcarving"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const WEDNESDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 480, "map": "carpentry", "point": "matheus_workbench", "activity": "commute_work"},
	{"minute": 540, "map": "carpentry", "point": "matheus_workbench", "activity": "work"},
	{"minute": 720, "map": "carpentry", "point": "matheus_lunch", "activity": "meal"},
	{"minute": 780, "map": "village", "point": "matheus_construction", "activity": "construction"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1200, "map": "carvalho_house", "point": "matheus_hobby", "activity": "woodcarving"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const FRIDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 480, "map": "carpentry", "point": "matheus_workbench", "activity": "commute_work"},
	{"minute": 540, "map": "carpentry", "point": "matheus_workbench", "activity": "work"},
	{"minute": 720, "map": "carpentry", "point": "matheus_lunch", "activity": "meal"},
	{"minute": 780, "map": "village", "point": "matheus_construction", "activity": "construction"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "matheus_tavern", "activity": "cards"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const SATURDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 540, "map": "carpentry", "point": "matheus_workbench", "activity": "woodcarving"},
	{"minute": 720, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 840, "map": "carpentry", "point": "matheus_workbench", "activity": "woodcarving"},
	{"minute": 1080, "map": "village", "point": "matheus_couple_walk", "activity": "leisure"},
	{"minute": 1200, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const SUNDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 540, "map": "village", "point": "matheus_couple_walk", "activity": "leisure"},
	{"minute": 720, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "matheus_couple_walk", "activity": "leisure"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const FISH_SUNDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 480, "map": "beach", "point": "matheus_fishing", "activity": "commute_leisure"},
	{"minute": 540, "map": "beach", "point": "matheus_fishing", "activity": "fishing"},
	{"minute": 720, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "matheus_couple_walk", "activity": "leisure"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const INDOOR_WEEKDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 480, "map": "carpentry", "point": "matheus_workbench", "activity": "commute_work"},
	{"minute": 540, "map": "carpentry", "point": "matheus_workbench", "activity": "work"},
	{"minute": 720, "map": "carpentry", "point": "matheus_lunch", "activity": "meal"},
	{"minute": 780, "map": "carpentry", "point": "matheus_workbench", "activity": "work"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1200, "map": "carvalho_house", "point": "matheus_hobby", "activity": "woodcarving"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const INDOOR_FRIDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 480, "map": "carpentry", "point": "matheus_workbench", "activity": "commute_work"},
	{"minute": 540, "map": "carpentry", "point": "matheus_workbench", "activity": "work"},
	{"minute": 720, "map": "carpentry", "point": "matheus_lunch", "activity": "meal"},
	{"minute": 780, "map": "carpentry", "point": "matheus_workbench", "activity": "work"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "matheus_tavern", "activity": "cards"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const INDOOR_SATURDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 540, "map": "carpentry", "point": "matheus_workbench", "activity": "woodcarving"},
	{"minute": 720, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 840, "map": "carpentry", "point": "matheus_workbench", "activity": "woodcarving"},
	{"minute": 1080, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const INDOOR_SUNDAY := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 540, "map": "carvalho_house", "point": "matheus_hobby", "activity": "woodcarving"},
	{"minute": 720, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 840, "map": "carvalho_house", "point": "matheus_home", "activity": "rest"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "carvalho_house", "point": "matheus_home", "activity": "home"},
	{"minute": 420, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 540, "map": "carvalho_house", "point": "matheus_hobby", "activity": "woodcarving"},
	{"minute": 720, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 840, "map": "carvalho_house", "point": "matheus_home", "activity": "rest"},
	{"minute": 1140, "map": "carvalho_house", "point": "matheus_meal", "activity": "meal"},
	{"minute": 1350, "map": "carvalho_house", "point": "matheus_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "matheus_quarta", "priority": 10, "weekdays": [2], "schedule": WEDNESDAY},
	{"id": "matheus_sexta", "priority": 10, "weekdays": [4], "schedule": FRIDAY},
	{"id": "matheus_sabado", "priority": 10, "weekdays": [5], "schedule": SATURDAY},
	{"id": "matheus_domingo", "priority": 10, "weekdays": [6], "schedule": SUNDAY},
	{"id": "matheus_domingo_pesca", "priority": 11, "weekdays": [6], "weather": ["Ensolarado"], "week_parity": 0, "schedule": FISH_SUNDAY},
	{"id": "matheus_mau_tempo_util", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Chuva", "Neve"], "schedule": INDOOR_WEEKDAY},
	{"id": "matheus_mau_tempo_sexta", "priority": 20, "weekdays": [4], "weather": ["Chuva", "Neve"], "schedule": INDOOR_FRIDAY},
	{"id": "matheus_mau_tempo_sabado", "priority": 20, "weekdays": [5], "weather": ["Chuva", "Neve"], "schedule": INDOOR_SATURDAY},
	{"id": "matheus_mau_tempo_domingo", "priority": 20, "weekdays": [6], "weather": ["Chuva", "Neve"], "schedule": INDOOR_SUNDAY},
	{"id": "matheus_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
