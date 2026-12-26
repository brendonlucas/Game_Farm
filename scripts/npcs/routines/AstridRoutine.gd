extends RefCounted
## V2.3.4 — dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1140, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const MIRANTE := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "mountain", "point": "astrid_lookout", "activity": "stargazing"},
	{"minute": 1290, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const SEXTA := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1080, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1140, "map": "tavern", "point": "astrid_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const SABADO := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 720, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1020, "map": "mountain", "point": "astrid_lookout", "activity": "stargazing"},
	{"minute": 1290, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const DOMINGO := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 720, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "astrid_square", "activity": "leisure"},
	{"minute": 1080, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1140, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const RAIN_WEEKDAY := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1140, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1140, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const RAIN_MIRANTE := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1290, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const SNOW_MIRANTE := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1290, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const RAIN_SEXTA := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1080, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1140, "map": "tavern", "point": "astrid_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const SNOW_SEXTA := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "astrid_work", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "astrid_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "astrid_work", "activity": "work"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1080, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1140, "map": "tavern", "point": "astrid_tavern", "activity": "socialize"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const RAIN_SABADO := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 720, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1290, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const SNOW_SABADO := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 720, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1020, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1290, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const RAIN_DOMINGO := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 720, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1080, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1140, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const SNOW_DOMINGO := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 720, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1080, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1140, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
	{"minute": 420, "map": "almeida_house", "point": "astrid_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 720, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "astrid_music", "activity": "music"},
	{"minute": 1140, "map": "almeida_house", "point": "astrid_meal", "activity": "meal"},
	{"minute": 1380, "map": "almeida_house", "point": "astrid_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "astrid_mirante", "priority": 10, "weekdays": [1, 3], "schedule": MIRANTE},
	{"id": "astrid_sexta", "priority": 10, "weekdays": [4], "schedule": SEXTA},
	{"id": "astrid_sabado", "priority": 10, "weekdays": [5], "schedule": SABADO},
	{"id": "astrid_domingo", "priority": 10, "weekdays": [6], "schedule": DOMINGO},
	{"id": "astrid_rain_weekday", "priority": 20, "weekdays": [0, 2], "weather": ["Chuva"], "schedule": RAIN_WEEKDAY},
	{"id": "astrid_snow_weekday", "priority": 20, "weekdays": [0, 2], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "astrid_rain_mirante", "priority": 20, "weekdays": [1, 3], "weather": ["Chuva"], "schedule": RAIN_MIRANTE},
	{"id": "astrid_snow_mirante", "priority": 20, "weekdays": [1, 3], "weather": ["Neve"], "schedule": SNOW_MIRANTE},
	{"id": "astrid_rain_sexta", "priority": 20, "weekdays": [4], "weather": ["Chuva"], "schedule": RAIN_SEXTA},
	{"id": "astrid_snow_sexta", "priority": 20, "weekdays": [4], "weather": ["Neve"], "schedule": SNOW_SEXTA},
	{"id": "astrid_rain_sabado", "priority": 20, "weekdays": [5], "weather": ["Chuva"], "schedule": RAIN_SABADO},
	{"id": "astrid_snow_sabado", "priority": 20, "weekdays": [5], "weather": ["Neve"], "schedule": SNOW_SABADO},
	{"id": "astrid_rain_domingo", "priority": 20, "weekdays": [6], "weather": ["Chuva"], "schedule": RAIN_DOMINGO},
	{"id": "astrid_snow_domingo", "priority": 20, "weekdays": [6], "weather": ["Neve"], "schedule": SNOW_DOMINGO},
	{"id": "astrid_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
