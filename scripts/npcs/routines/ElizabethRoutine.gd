extends RefCounted
## V2.3.2 — agenda individual; dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 480, "map": "animal_shop", "point": "animal_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "animal_shop", "point": "animal_shop_counter", "activity": "work"},
	{"minute": 1020, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const QUINTA := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 480, "map": "animal_shop", "point": "animal_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "animal_shop", "point": "animal_shop_counter", "activity": "work"},
	{"minute": 840, "map": "almeida_house", "point": "elizabeth_guest", "activity": "socialize"},
	{"minute": 1080, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const SABADO := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 600, "map": "almeida_house", "point": "elizabeth_guest", "activity": "socialize"},
	{"minute": 720, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "elizabeth_square", "activity": "leisure"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const DOMINGO := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 540, "map": "animal_shop", "point": "animal_shop_counter", "activity": "animal_care"},
	{"minute": 720, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "elizabeth_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 480, "map": "animal_shop", "point": "animal_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "animal_shop", "point": "animal_shop_counter", "activity": "work"},
	{"minute": 1020, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const SNOW_QUINTA := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 480, "map": "animal_shop", "point": "animal_shop_counter", "activity": "commute_work"},
	{"minute": 540, "map": "animal_shop", "point": "animal_shop_counter", "activity": "work"},
	{"minute": 840, "map": "miranda_house", "point": "elizabeth_hobby", "activity": "rest"},
	{"minute": 1080, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const SNOW_SABADO := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 600, "map": "miranda_house", "point": "elizabeth_hobby", "activity": "rest"},
	{"minute": 720, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "elizabeth_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const SNOW_DOMINGO := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 420, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 540, "map": "animal_shop", "point": "animal_shop_counter", "activity": "animal_care"},
	{"minute": 720, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "elizabeth_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "miranda_house", "point": "elizabeth_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "elizabeth_hobby", "activity": "rest"},
	{"minute": 720, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "elizabeth_hobby", "activity": "rest"},
	{"minute": 1140, "map": "miranda_house", "point": "elizabeth_meal", "activity": "meal"},
	{"minute": 1320, "map": "miranda_house", "point": "elizabeth_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "elizabeth_quinta", "priority": 10, "weekdays": [3], "schedule": QUINTA},
	{"id": "elizabeth_sabado", "priority": 10, "weekdays": [5], "schedule": SABADO},
	{"id": "elizabeth_domingo", "priority": 10, "weekdays": [6], "schedule": DOMINGO},
	{"id": "elizabeth_neve_semana", "priority": 20, "weekdays": [0, 1, 2, 4], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "elizabeth_neve_quinta", "priority": 20, "weekdays": [3], "weather": ["Neve"], "schedule": SNOW_QUINTA},
	{"id": "elizabeth_neve_sabado", "priority": 20, "weekdays": [5], "weather": ["Neve"], "schedule": SNOW_SABADO},
	{"id": "elizabeth_neve_domingo", "priority": 20, "weekdays": [6], "weather": ["Neve"], "schedule": SNOW_DOMINGO},
	{"id": "elizabeth_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
