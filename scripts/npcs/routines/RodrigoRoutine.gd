extends RefCounted
## V2.3.2 — agenda individual; dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 420, "map": "beach", "point": "rodrigo_fishing", "activity": "fishing"},
	{"minute": 520, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "work"},
	{"minute": 1020, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "rodrigo_bed", "activity": "sleep"},
]

const SABADO := [
	{"minute": 360, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 420, "map": "beach", "point": "rodrigo_fishing", "activity": "fishing"},
	{"minute": 520, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "work"},
	{"minute": 720, "map": "beach", "point": "rodrigo_fishing", "activity": "fishing"},
	{"minute": 1080, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "rodrigo_bed", "activity": "sleep"},
]

const DOMINGO := [
	{"minute": 360, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 540, "map": "beach", "point": "rodrigo_fishing", "activity": "fishing"},
	{"minute": 720, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "rodrigo_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 520, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "work"},
	{"minute": 1020, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "rodrigo_bed", "activity": "sleep"},
]

const SNOW_SABADO := [
	{"minute": 360, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 520, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "fishing_shop", "point": "fishing_shop_counter", "activity": "work"},
	{"minute": 720, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 1080, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "rodrigo_bed", "activity": "sleep"},
]

const SNOW_DOMINGO := [
	{"minute": 360, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 720, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "rodrigo_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "miranda_house", "point": "rodrigo_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 720, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "rodrigo_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "rodrigo_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "rodrigo_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "rodrigo_sabado", "priority": 10, "weekdays": [5], "schedule": SABADO},
	{"id": "rodrigo_domingo", "priority": 10, "weekdays": [6], "schedule": DOMINGO},
	{"id": "rodrigo_neve_semana", "priority": 20, "weekdays": [0, 1, 2, 3, 4], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "rodrigo_neve_sabado", "priority": 20, "weekdays": [5], "weather": ["Neve"], "schedule": SNOW_SABADO},
	{"id": "rodrigo_neve_domingo", "priority": 20, "weekdays": [6], "weather": ["Neve"], "schedule": SNOW_DOMINGO},
	{"id": "rodrigo_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
