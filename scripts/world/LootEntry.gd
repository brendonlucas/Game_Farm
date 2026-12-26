extends Resource
@export var item_id: String = "pedra"
@export_range(0, 999) var min_amount: int = 1
@export_range(0, 999) var max_amount: int = 3
@export_range(0.0, 100.0, 0.1) var chance_percent: float = 100.0
