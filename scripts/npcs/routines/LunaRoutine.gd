extends RefCounted
## V2.3.3 — dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 390, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "luna_work", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "luna_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 1020, "map": "village", "point": "luna_training", "activity": "training"},
	{"minute": 1110, "map": "village", "point": "luna_square", "activity": "leisure"},
	{"minute": 1200, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const SEXTA := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 390, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "luna_work", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "luna_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 1020, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "luna_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const SABADO := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 420, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 480, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 540, "map": "forest", "point": "luna_exploration", "activity": "explore"},
	{"minute": 720, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "luna_training", "activity": "training"},
	{"minute": 1020, "map": "village", "point": "luna_square", "activity": "leisure"},
	{"minute": 1140, "map": "tavern", "point": "luna_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const DOMINGO := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 480, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 540, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 720, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 840, "map": "lake", "point": "luna_lake", "activity": "explore"},
	{"minute": 1080, "map": "village", "point": "luna_square", "activity": "leisure"},
	{"minute": 1140, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 1350, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 390, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 540, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 720, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1140, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const RAIN_WEEKDAY := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 390, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "luna_work", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "luna_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 1020, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1110, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1200, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 390, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "luna_work", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "luna_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 1020, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1110, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1200, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const RAIN_SEXTA := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 390, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "luna_work", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "luna_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 1020, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "luna_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const SNOW_SEXTA := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 390, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 420, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 480, "map": "blacksmith", "point": "luna_work", "activity": "commute_work"},
	{"minute": 540, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 720, "map": "blacksmith", "point": "luna_lunch", "activity": "meal"},
	{"minute": 780, "map": "blacksmith", "point": "luna_work", "activity": "work"},
	{"minute": 1020, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 1140, "map": "tavern", "point": "luna_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const RAIN_SABADO := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 420, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 480, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 540, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 720, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1020, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1140, "map": "tavern", "point": "luna_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const SNOW_SABADO := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 420, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 480, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 540, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 720, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1020, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1140, "map": "tavern", "point": "luna_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const RAIN_DOMINGO := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 480, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 540, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 720, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1080, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1140, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 1350, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const SNOW_DOMINGO := [
	{"minute": 360, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
	{"minute": 480, "map": "macedo_house", "point": "luna_home", "activity": "home"},
	{"minute": 540, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 720, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 840, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1080, "map": "macedo_house", "point": "luna_hobby", "activity": "craft_accessories"},
	{"minute": 1140, "map": "macedo_house", "point": "luna_dining", "activity": "meal"},
	{"minute": 1350, "map": "macedo_house", "point": "luna_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "luna_sexta", "priority": 10, "weekdays": [4], "schedule": SEXTA},
	{"id": "luna_sabado", "priority": 10, "weekdays": [5], "schedule": SABADO},
	{"id": "luna_domingo", "priority": 10, "weekdays": [6], "schedule": DOMINGO},
	{"id": "luna_rain_weekday", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Chuva"], "schedule": RAIN_WEEKDAY},
	{"id": "luna_rain_sexta", "priority": 20, "weekdays": [4], "weather": ["Chuva"], "schedule": RAIN_SEXTA},
	{"id": "luna_rain_sabado", "priority": 20, "weekdays": [5], "weather": ["Chuva"], "schedule": RAIN_SABADO},
	{"id": "luna_rain_domingo", "priority": 20, "weekdays": [6], "weather": ["Chuva"], "schedule": RAIN_DOMINGO},
	{"id": "luna_snow_weekday", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "luna_snow_sexta", "priority": 20, "weekdays": [4], "weather": ["Neve"], "schedule": SNOW_SEXTA},
	{"id": "luna_snow_sabado", "priority": 20, "weekdays": [5], "weather": ["Neve"], "schedule": SNOW_SABADO},
	{"id": "luna_snow_domingo", "priority": 20, "weekdays": [6], "weather": ["Neve"], "schedule": SNOW_DOMINGO},
	{"id": "luna_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
