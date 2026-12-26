extends RefCounted
## Propriedade histórica animal_quality mantida para compatibilidade com saves.
const GRADES := ["Normal", "Superior", "Excelente"]
const FRUITS := ["maca", "laranja", "pera", "banana", "carambola", "manga", "coco"]
const ANIMAL_PRODUCTS := ["ovo", "leite", "maionese", "queijo"]

static func supports(id: String) -> bool:
	return id in ANIMAL_PRODUCTS or id in FRUITS or (id.begins_with("geleia_") and id.trim_prefix("geleia_") in FRUITS)

static func grade(stack: Dictionary) -> String:
	var value := str(stack.get("animal_quality", "Normal"))
	return value if supports(str(stack.get("id", ""))) and value in GRADES else "Normal"

static func stack(id: String, amount: int, quality: String) -> Dictionary:
	var result := {"id": id, "quantity": amount}
	if supports(id) and quality in GRADES and quality != "Normal":
		result["animal_quality"] = quality
	return result
