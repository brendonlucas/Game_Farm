extends RefCounted
## V2.3.2 — agenda individual; dias 0=segunda ... 6=domingo.

const WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
	{"minute": 420, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 600, "map": "forest", "point": "julia_investigation", "activity": "investigate"},
	{"minute": 720, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "julia_investigation", "activity": "investigate"},
	{"minute": 1020, "map": "village", "point": "julia_square", "activity": "leisure"},
	{"minute": 1140, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 1380, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
]

const SEXTA := [
	{"minute": 360, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
	{"minute": 420, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 600, "map": "forest", "point": "julia_investigation", "activity": "investigate"},
	{"minute": 720, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "julia_investigation", "activity": "investigate"},
	{"minute": 1020, "map": "village", "point": "julia_square", "activity": "leisure"},
	{"minute": 1140, "map": "tavern", "point": "julia_tavern", "activity": "socialize"},
	{"minute": 1290, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 1380, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
]

const FIM_DE_SEMANA := [
	{"minute": 360, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
	{"minute": 420, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 600, "map": "village", "point": "julia_square", "activity": "leisure"},
	{"minute": 720, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 840, "map": "village", "point": "julia_square", "activity": "socialize"},
	{"minute": 1020, "map": "tavern", "point": "julia_tavern", "activity": "socialize"},
	{"minute": 1140, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 1380, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
	{"minute": 420, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 600, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 720, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 1020, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 1140, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 1380, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
]

const SNOW_SEXTA := [
	{"minute": 360, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
	{"minute": 420, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 600, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 720, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 1020, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 1140, "map": "tavern", "point": "julia_tavern", "activity": "socialize"},
	{"minute": 1290, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 1380, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
]

const SNOW_FIM_DE_SEMANA := [
	{"minute": 360, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
	{"minute": 420, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 450, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 600, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 720, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 1020, "map": "tavern", "point": "julia_tavern", "activity": "socialize"},
	{"minute": 1140, "map": "miranda_house", "point": "julia_home", "activity": "home"},
	{"minute": 1380, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
	{"minute": 450, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 540, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 720, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 840, "map": "miranda_house", "point": "julia_hobby", "activity": "reading"},
	{"minute": 1140, "map": "miranda_house", "point": "julia_meal", "activity": "meal"},
	{"minute": 1380, "map": "miranda_house", "point": "julia_bed", "activity": "sleep"},
]

const RULES := [
	{"id": "julia_sexta", "priority": 10, "weekdays": [4], "schedule": SEXTA},
	{"id": "julia_fim_de_semana", "priority": 10, "weekdays": [5, 6], "schedule": FIM_DE_SEMANA},
	{"id": "julia_neve_semana", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "julia_neve_sexta", "priority": 20, "weekdays": [4], "weather": ["Neve"], "schedule": SNOW_SEXTA},
	{"id": "julia_neve_fim_de_semana", "priority": 20, "weekdays": [5, 6], "weather": ["Neve"], "schedule": SNOW_FIM_DE_SEMANA},
	{"id": "julia_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM},
]
