extends RefCounted
## V2.3.3 — dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "eduardo_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 1320, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const SEXTA := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "eduardo_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "eduardo_tavern", "activity": "socialize"},
	{"minute": 1350, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const SABADO := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 840, "map": "carpentry", "point": "eduardo_visit", "activity": "socialize"},
	{"minute": 1140, "map": "tavern", "point": "eduardo_tavern", "activity": "socialize"},
	{"minute": 1350, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const DOMINGO := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 540, "map": "macedo_house", "point": "eduardo_hobby", "activity": "rest"},
	{"minute": 720, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 840, "map": "lake", "point": "eduardo_fishing", "activity": "fishing"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 1320, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 540, "map": "macedo_house", "point": "eduardo_hobby", "activity": "rest"},
	{"minute": 720, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "eduardo_hobby", "activity": "rest"},
	{"minute": 1140, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 1320, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const RAIN_WEEKDAY := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "eduardo_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 1320, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "eduardo_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 1320, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const RAIN_SEXTA := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "eduardo_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "eduardo_tavern", "activity": "socialize"},
	{"minute": 1350, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const SNOW_SEXTA := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "eduardo_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "eduardo_tavern", "activity": "socialize"},
	{"minute": 1350, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const RAIN_SABADO := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 840, "map": "carpentry", "point": "eduardo_visit", "activity": "socialize"},
	{"minute": 1140, "map": "tavern", "point": "eduardo_tavern", "activity": "socialize"},
	{"minute": 1350, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const SNOW_SABADO := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "blacksmith_counter", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "blacksmith_counter", "activity": "work"},
	{"minute": 720, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 840, "map": "carpentry", "point": "eduardo_visit", "activity": "socialize"},
	{"minute": 1140, "map": "tavern", "point": "eduardo_tavern", "activity": "socialize"},
	{"minute": 1350, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const RAIN_DOMINGO := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 540, "map": "macedo_house", "point": "eduardo_hobby", "activity": "rest"},
	{"minute": 720, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "eduardo_hobby", "activity": "rest"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 1320, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const SNOW_DOMINGO := [
	{"minute": 360, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
	{"minute": 420, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 540, "map": "macedo_house", "point": "eduardo_hobby", "activity": "rest"},
	{"minute": 720, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "eduardo_hobby", "activity": "rest"},
	{"minute": 1080, "map": "macedo_house", "point": "eduardo_home", "activity": "home"},
	{"minute": 1140, "map": "macedo_house", "point": "eduardo_dining", "activity": "meal"},
	{"minute": 1320, "map": "macedo_house", "point": "eduardo_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "eduardo_sexta", "priority": 10, "weekdays": [4], "schedule": SEXTA},
	{"id": "eduardo_sabado", "priority": 10, "weekdays": [5], "schedule": SABADO},
	{"id": "eduardo_domingo", "priority": 10, "weekdays": [6], "schedule": DOMINGO},
	{"id": "eduardo_rain_weekday", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Chuva"], "schedule": RAIN_WEEKDAY},
	{"id": "eduardo_rain_sexta", "priority": 20, "weekdays": [4], "weather": ["Chuva"], "schedule": RAIN_SEXTA},
	{"id": "eduardo_rain_sabado", "priority": 20, "weekdays": [5], "weather": ["Chuva"], "schedule": RAIN_SABADO},
	{"id": "eduardo_rain_domingo", "priority": 20, "weekdays": [6], "weather": ["Chuva"], "schedule": RAIN_DOMINGO},
	{"id": "eduardo_snow_weekday", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "eduardo_snow_sexta", "priority": 20, "weekdays": [4], "weather": ["Neve"], "schedule": SNOW_SEXTA},
	{"id": "eduardo_snow_sabado", "priority": 20, "weekdays": [5], "weather": ["Neve"], "schedule": SNOW_SABADO},
	{"id": "eduardo_snow_domingo", "priority": 20, "weekdays": [6], "weather": ["Neve"], "schedule": SNOW_DOMINGO},
	{"id": "eduardo_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
