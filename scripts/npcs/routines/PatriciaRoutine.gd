extends RefCounted
## V2.3.4 — dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "atelier_counter", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "patricia_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const QUINTA := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "atelier_counter", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "patricia_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_guest", "activity": "socialize"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const SABADO := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "almeida_house", "point": "patricia_garden", "activity": "gardening"},
	{"minute": 600, "map": "almeida_house", "point": "patricia_guest", "activity": "socialize"},
	{"minute": 720, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "patricia_square", "activity": "leisure"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const DOMINGO := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 720, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "patricia_square", "activity": "leisure"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const RAIN_WEEKDAY := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "atelier_counter", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "patricia_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "atelier_counter", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "patricia_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const RAIN_QUINTA := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "atelier_counter", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "patricia_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_guest", "activity": "socialize"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const SNOW_QUINTA := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "atelier", "point": "atelier_counter", "activity": "commute_work"},
	{"minute": 540, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 720, "map": "atelier", "point": "patricia_lunch", "activity": "meal"},
	{"minute": 780, "map": "atelier", "point": "atelier_counter", "activity": "work"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const RAIN_SABADO := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 600, "map": "almeida_house", "point": "patricia_guest", "activity": "socialize"},
	{"minute": 720, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const SNOW_SABADO := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 480, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 600, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 720, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const RAIN_DOMINGO := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 720, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const SNOW_DOMINGO := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 720, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "almeida_house", "point": "patricia_home", "activity": "home"},
	{"minute": 450, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 540, "map": "almeida_house", "point": "patricia_reading", "activity": "embroidery"},
	{"minute": 720, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 840, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1080, "map": "almeida_house", "point": "patricia_cooking", "activity": "cooking"},
	{"minute": 1140, "map": "almeida_house", "point": "patricia_meal", "activity": "meal"},
	{"minute": 1200, "map": "almeida_house", "point": "patricia_reading", "activity": "reading"},
	{"minute": 1320, "map": "almeida_house", "point": "patricia_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "patricia_quinta", "priority": 10, "weekdays": [3], "schedule": QUINTA},
	{"id": "patricia_sabado", "priority": 10, "weekdays": [5], "schedule": SABADO},
	{"id": "patricia_domingo", "priority": 10, "weekdays": [6], "schedule": DOMINGO},
	{"id": "patricia_rain_weekday", "priority": 20, "weekdays": [0, 1, 2, 4], "weather": ["Chuva"], "schedule": RAIN_WEEKDAY},
	{"id": "patricia_snow_weekday", "priority": 20, "weekdays": [0, 1, 2, 4], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "patricia_rain_quinta", "priority": 20, "weekdays": [3], "weather": ["Chuva"], "schedule": RAIN_QUINTA},
	{"id": "patricia_snow_quinta", "priority": 20, "weekdays": [3], "weather": ["Neve"], "schedule": SNOW_QUINTA},
	{"id": "patricia_rain_sabado", "priority": 20, "weekdays": [5], "weather": ["Chuva"], "schedule": RAIN_SABADO},
	{"id": "patricia_snow_sabado", "priority": 20, "weekdays": [5], "weather": ["Neve"], "schedule": SNOW_SABADO},
	{"id": "patricia_rain_domingo", "priority": 20, "weekdays": [6], "weather": ["Chuva"], "schedule": RAIN_DOMINGO},
	{"id": "patricia_snow_domingo", "priority": 20, "weekdays": [6], "weather": ["Neve"], "schedule": SNOW_DOMINGO},
	{"id": "patricia_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
