extends RefCounted
## V2.3.1: agenda individual da Cece. Minutos do relógio do jogo.
## Os pontos são IDs existentes, independentes das coordenadas.

const WEEKDAY := [
	{"minute": 360, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 420, "map": "cece_house", "point": "cece_house_flowers", "activity": "water_flowers"},
	{"minute": 480, "map": "general_store", "point": "cece_work", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "cece_work", "activity": "work"},
	{"minute": 1020, "map": "village", "point": "town_square", "activity": "commute_leisure"},
	{"minute": 1050, "map": "village", "point": "town_square", "activity": "leisure"},
	{"minute": 1140, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 1320, "map": "cece_house", "point": "cece_bedside", "activity": "sleep"},
]

const FRIDAY := [
	{"minute": 360, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 420, "map": "cece_house", "point": "cece_house_flowers", "activity": "water_flowers"},
	{"minute": 480, "map": "general_store", "point": "cece_work", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "cece_work", "activity": "work"},
	{"minute": 1020, "map": "lake", "point": "cece_flowers", "activity": "commute_leisure"},
	{"minute": 1050, "map": "lake", "point": "cece_flowers", "activity": "water_flowers"},
	{"minute": 1140, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 1320, "map": "cece_house", "point": "cece_bedside", "activity": "sleep"},
]

const WEEKEND := [
	{"minute": 360, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 480, "map": "cece_house", "point": "cece_house_flowers", "activity": "water_flowers"},
	{"minute": 600, "map": "village", "point": "town_square", "activity": "leisure"},
	{"minute": 720, "map": "cece_house", "point": "cece_home", "activity": "meal"},
	{"minute": 840, "map": "lake", "point": "cece_flowers", "activity": "water_flowers"},
	{"minute": 1020, "map": "village", "point": "town_square", "activity": "leisure"},
	{"minute": 1140, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 1320, "map": "cece_house", "point": "cece_bedside", "activity": "sleep"},
]

const SNOW_WEEKDAY := [
	{"minute": 360, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 420, "map": "cece_house", "point": "cece_house_flowers", "activity": "water_flowers"},
	{"minute": 480, "map": "general_store", "point": "cece_work", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "cece_work", "activity": "work"},
	{"minute": 1020, "map": "village", "point": "town_square", "activity": "commute_leisure"},
	{"minute": 1050, "map": "village", "point": "town_square", "activity": "leisure"},
	{"minute": 1080, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 1320, "map": "cece_house", "point": "cece_bedside", "activity": "sleep"},
]

const SNOW_FRIDAY := [
	{"minute": 360, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 420, "map": "cece_house", "point": "cece_house_flowers", "activity": "water_flowers"},
	{"minute": 480, "map": "general_store", "point": "cece_work", "activity": "commute_work"},
	{"minute": 540, "map": "general_store", "point": "cece_work", "activity": "work"},
	{"minute": 1020, "map": "lake", "point": "cece_flowers", "activity": "commute_leisure"},
	{"minute": 1050, "map": "lake", "point": "cece_flowers", "activity": "water_flowers"},
	{"minute": 1080, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 1320, "map": "cece_house", "point": "cece_bedside", "activity": "sleep"},
]

const SNOW_WEEKEND := [
	{"minute": 360, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 480, "map": "cece_house", "point": "cece_house_flowers", "activity": "water_flowers"},
	{"minute": 600, "map": "village", "point": "town_square", "activity": "leisure"},
	{"minute": 630, "map": "cece_house", "point": "cece_reading", "activity": "reading"},
	{"minute": 720, "map": "cece_house", "point": "cece_home", "activity": "meal"},
	{"minute": 840, "map": "lake", "point": "cece_flowers", "activity": "water_flowers"},
	{"minute": 900, "map": "cece_house", "point": "cece_reading", "activity": "reading"},
	{"minute": 1140, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 1320, "map": "cece_house", "point": "cece_bedside", "activity": "sleep"},
]

const STORM := [
	{"minute": 360, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 480, "map": "cece_house", "point": "cece_house_flowers", "activity": "water_flowers"},
	{"minute": 600, "map": "cece_house", "point": "cece_reading", "activity": "reading"},
	{"minute": 720, "map": "cece_house", "point": "cece_home", "activity": "meal"},
	{"minute": 840, "map": "cece_house", "point": "cece_reading", "activity": "reading"},
	{"minute": 1140, "map": "cece_house", "point": "cece_home", "activity": "home"},
	{"minute": 1320, "map": "cece_house", "point": "cece_bedside", "activity": "sleep"},
]

# Prioridade do clima acima da semana; chuva conserva a agenda do dia.
const RULES := [
	{"id": "cece_sexta", "priority": 10, "weekdays": [4], "schedule": FRIDAY},
	{"id": "cece_fim_de_semana", "priority": 10, "weekdays": [5, 6], "schedule": WEEKEND},
	{"id": "cece_neve_semana", "priority": 20, "weekdays": [0, 1, 2, 3], "weather": ["Neve"], "schedule": SNOW_WEEKDAY},
	{"id": "cece_neve_sexta", "priority": 20, "weekdays": [4], "weather": ["Neve"], "schedule": SNOW_FRIDAY},
	{"id": "cece_neve_fim_de_semana", "priority": 20, "weekdays": [5, 6], "weather": ["Neve"], "schedule": SNOW_WEEKEND},
	{"id": "cece_tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": STORM}
]
