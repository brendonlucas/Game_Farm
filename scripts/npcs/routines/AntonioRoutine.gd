extends RefCounted
## V2.3.6 — dias 0=segunda ... 6=domingo; após meia-noite, minutos >= 1440.

const WEEKDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 420, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 480, "map": "town_hall", "point": "antonio_office", "activity": "commute_work"},
	{"minute": 540, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 720, "map": "town_hall", "point": "antonio_hall_meal", "activity": "meal"},
	{"minute": 780, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 1080, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1200, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 1320, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const TUESDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 420, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 480, "map": "town_hall", "point": "antonio_office", "activity": "commute_work"},
	{"minute": 540, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 720, "map": "town_hall", "point": "antonio_hall_meal", "activity": "meal"},
	{"minute": 780, "map": "village", "point": "antonio_store_visit", "activity": "inspect_commerce"},
	{"minute": 840, "map": "village", "point": "antonio_smith_visit", "activity": "inspect_commerce"},
	{"minute": 900, "map": "village", "point": "antonio_build_visit", "activity": "inspect_commerce"},
	{"minute": 960, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 1080, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1200, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 1320, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const WEDNESDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 420, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 480, "map": "town_hall", "point": "antonio_office", "activity": "commute_work"},
	{"minute": 540, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 720, "map": "town_hall", "point": "antonio_hall_meal", "activity": "meal"},
	{"minute": 780, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 1020, "map": "village", "point": "antonio_square", "activity": "socialize"},
	{"minute": 1080, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1200, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 1320, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const THURSDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 420, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 480, "map": "town_hall", "point": "antonio_office", "activity": "commute_work"},
	{"minute": 540, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 720, "map": "town_hall", "point": "antonio_hall_meal", "activity": "meal"},
	{"minute": 780, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 1080, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1200, "map": "antonio_house", "point": "antonio_private_office", "activity": "administration"},
	{"minute": 1320, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const FRIDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 420, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 480, "map": "town_hall", "point": "antonio_office", "activity": "commute_work"},
	{"minute": 540, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 720, "map": "town_hall", "point": "antonio_hall_meal", "activity": "meal"},
	{"minute": 780, "map": "town_hall", "point": "antonio_office", "activity": "administration"},
	{"minute": 1080, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1200, "map": "tavern", "point": "antonio_tavern", "activity": "socialize"},
	{"minute": 1440, "map": "matilda_house", "point": "antonio_lounge", "activity": "rest"},
	{"minute": 1510, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const SATURDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 420, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 540, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 720, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "antonio_square", "activity": "leisure"},
	{"minute": 1080, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1200, "map": "tavern", "point": "antonio_tavern", "activity": "socialize"},
	{"minute": 1440, "map": "matilda_house", "point": "antonio_lounge", "activity": "rest"},
	{"minute": 1510, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const SUNDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
	{"minute": 480, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 540, "map": "village", "point": "antonio_garden", "activity": "gardening"},
	{"minute": 720, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 840, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1320, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const INDOOR_SATURDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 420, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 540, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 720, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 840, "map": "antonio_house", "point": "antonio_private_office", "activity": "reading"},
	{"minute": 1080, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1200, "map": "tavern", "point": "antonio_tavern", "activity": "socialize"},
	{"minute": 1440, "map": "matilda_house", "point": "antonio_lounge", "activity": "rest"},
	{"minute": 1510, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const INDOOR_SUNDAY := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
	{"minute": 480, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 540, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 720, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 840, "map": "antonio_house", "point": "antonio_private_office", "activity": "reading"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1320, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
	{"minute": 480, "map": "antonio_house", "point": "antonio_home", "activity": "home"},
	{"minute": 540, "map": "antonio_house", "point": "antonio_reading", "activity": "reading"},
	{"minute": 720, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 840, "map": "antonio_house", "point": "antonio_private_office", "activity": "reading"},
	{"minute": 1140, "map": "antonio_house", "point": "antonio_meal", "activity": "meal"},
	{"minute": 1320, "map": "antonio_house", "point": "antonio_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "antonio_terca", "priority": 10, "weekdays": [1], "schedule": TUESDAY},
	{"id": "antonio_quarta", "priority": 10, "weekdays": [2], "schedule": WEDNESDAY},
	{"id": "antonio_quinta", "priority": 10, "weekdays": [3], "schedule": THURSDAY},
	{"id": "antonio_sexta", "priority": 10, "weekdays": [4], "schedule": FRIDAY},
	{"id": "antonio_sabado", "priority": 10, "weekdays": [5], "schedule": SATURDAY},
	{"id": "antonio_domingo", "priority": 10, "weekdays": [6], "schedule": SUNDAY},
	{"id": "antonio_chuva_neve_util", "priority": 20, "weekdays": [1, 2], "weather": ["Chuva", "Neve"], "schedule": WEEKDAY},
	{"id": "antonio_sabado_interno", "priority": 20, "weekdays": [5], "weather": ["Chuva", "Neve"], "schedule": INDOOR_SATURDAY},
	{"id": "antonio_domingo_interno", "priority": 20, "weekdays": [6], "weather": ["Chuva", "Neve"], "schedule": INDOOR_SUNDAY},
	{"id": "antonio_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
