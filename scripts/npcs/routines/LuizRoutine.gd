extends RefCounted
## V2.3.2 — agenda individual; dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 480, "map": "general_store", "point": "general_store_counter", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "general_store_counter", "activity": "work"},
	{"minute": 1080, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const SEXTA := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 480, "map": "general_store", "point": "general_store_counter", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "general_store_counter", "activity": "work"},
	{"minute": 1080, "map": "tavern", "point": "luiz_tavern", "activity": "socialize"},
	{"minute": 1200, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const SABADO := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 480, "map": "general_store", "point": "general_store_counter", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "general_store_counter", "activity": "work"},
	{"minute": 720, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "luiz_square", "activity": "leisure"},
	{"minute": 1140, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const DOMINGO := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 540, "map": "beach", "point": "luiz_fishing", "activity": "fishing"},
	{"minute": 720, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "luiz_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 480, "map": "general_store", "point": "general_store_counter", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "general_store_counter", "activity": "work"},
	{"minute": 1080, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const SNOW_SEXTA := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 480, "map": "general_store", "point": "general_store_counter", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "general_store_counter", "activity": "work"},
	{"minute": 1080, "map": "tavern", "point": "luiz_tavern", "activity": "socialize"},
	{"minute": 1200, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const SNOW_SABADO := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 480, "map": "general_store", "point": "general_store_counter", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "general_store_counter", "activity": "work"},
	{"minute": 720, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "luiz_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const SNOW_DOMINGO := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "luiz_hobby", "activity": "rest"},
	{"minute": 720, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "luiz_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "miranda_house", "point": "luiz_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "luiz_hobby", "activity": "rest"},
	{"minute": 720, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "luiz_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "luiz_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "luiz_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "luiz_sexta", "priority": 10, "weekdays": [4], "schedule": SEXTA},
	{"id": "luiz_sabado", "priority": 10, "weekdays": [5], "schedule": SABADO},
	{"id": "luiz_domingo", "priority": 10, "weekdays": [6], "schedule": DOMINGO},
	{"id": "luiz_neve_semana", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "luiz_neve_sexta", "priority": 20, "weekdays": [4], "weather": ["Neve"], "schedule": SNOW_SEXTA},
	{"id": "luiz_neve_sabado", "priority": 20, "weekdays": [5], "weather": ["Neve"], "schedule": SNOW_SABADO},
	{"id": "luiz_neve_domingo", "priority": 20, "weekdays": [6], "weather": ["Neve"], "schedule": SNOW_DOMINGO},
	{"id": "luiz_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
