extends Marker2D
## Posicione o marcador no chão livre ao lado da cama (ponto dos pés).
@export_range(16.0, 128.0, 1.0) var interaction_radius: float = 48.0
@export var home_bed: bool = true

func _ready() -> void:
	add_to_group("sleep_beds")
