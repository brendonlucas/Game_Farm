extends RefCounted
## V2.3.6 — dias 0=segunda ... 6=domingo; após meia-noite, minutos >= 1440.

const WEEKDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "matilda_house", "point": "matilda_music", "activity": "music_listen"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1020, "map": "tavern", "point": "tavern_counter", "activity": "work"},
	{"minute": 1440, "map": "tavern", "point": "matilda_prep", "activity": "closing"},
	{"minute": 1470, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const MONDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "village", "point": "matilda_shopping", "activity": "shopping"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1080, "map": "matilda_house", "point": "matilda_music", "activity": "music_listen"},
	{"minute": 1380, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const WEDNESDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "village", "point": "matilda_square", "activity": "leisure"},
	{"minute": 660, "map": "village", "point": "matilda_shopping", "activity": "shopping"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1020, "map": "tavern", "point": "tavern_counter", "activity": "work"},
	{"minute": 1440, "map": "tavern", "point": "matilda_prep", "activity": "closing"},
	{"minute": 1470, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const THURSDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "matilda_house", "point": "matilda_home", "activity": "rest"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1020, "map": "tavern", "point": "tavern_counter", "activity": "work"},
	{"minute": 1440, "map": "tavern", "point": "matilda_prep", "activity": "closing"},
	{"minute": 1470, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const FRIDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1020, "map": "tavern", "point": "tavern_counter", "activity": "work"},
	{"minute": 1440, "map": "tavern", "point": "matilda_prep", "activity": "closing"},
	{"minute": 1460, "map": "matilda_house", "point": "matilda_lounge", "activity": "rest"},
	{"minute": 1520, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const SATURDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "tavern", "point": "matilda_prep", "activity": "prepare_event"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1020, "map": "tavern", "point": "tavern_counter", "activity": "work"},
	{"minute": 1440, "map": "tavern", "point": "matilda_prep", "activity": "closing"},
	{"minute": 1460, "map": "matilda_house", "point": "matilda_lounge", "activity": "rest"},
	{"minute": 1520, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const SUNDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "village", "point": "matilda_square", "activity": "leisure"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1020, "map": "tavern", "point": "tavern_counter", "activity": "work"},
	{"minute": 1440, "map": "tavern", "point": "matilda_prep", "activity": "closing"},
	{"minute": 1470, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const INDOOR := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "matilda_house", "point": "matilda_music", "activity": "music_listen"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1020, "map": "tavern", "point": "tavern_counter", "activity": "work"},
	{"minute": 1440, "map": "tavern", "point": "matilda_prep", "activity": "closing"},
	{"minute": 1470, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const INDOOR_MONDAY := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "matilda_house", "point": "matilda_music", "activity": "music_listen"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "tavern", "point": "matilda_prep", "activity": "prepare_drinks"},
	{"minute": 1080, "map": "matilda_house", "point": "matilda_home", "activity": "rest"},
	{"minute": 1380, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
	{"minute": 540, "map": "matilda_house", "point": "matilda_home", "activity": "home"},
	{"minute": 600, "map": "matilda_house", "point": "matilda_music", "activity": "music_listen"},
	{"minute": 720, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 840, "map": "matilda_house", "point": "matilda_home", "activity": "rest"},
	{"minute": 1140, "map": "matilda_house", "point": "matilda_meal", "activity": "meal"},
	{"minute": 1380, "map": "matilda_house", "point": "matilda_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "matilda_segunda", "priority": 10, "weekdays": [0], "schedule": MONDAY},
	{"id": "matilda_quarta", "priority": 10, "weekdays": [2], "schedule": WEDNESDAY},
	{"id": "matilda_quinta", "priority": 10, "weekdays": [3], "schedule": THURSDAY},
	{"id": "matilda_sexta", "priority": 10, "weekdays": [4], "schedule": FRIDAY},
	{"id": "matilda_sabado", "priority": 10, "weekdays": [5], "schedule": SATURDAY},
	{"id": "matilda_domingo", "priority": 10, "weekdays": [6], "schedule": SUNDAY},
	{"id": "matilda_chuva_neve", "priority": 20, "weekdays": [1, 2, 3, 6], "weather": ["Chuva", "Neve"], "schedule": INDOOR},
	{"id": "matilda_segunda_interna", "priority": 20, "weekdays": [0], "weather": ["Chuva", "Neve"], "schedule": INDOOR_MONDAY},
	{"id": "matilda_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
