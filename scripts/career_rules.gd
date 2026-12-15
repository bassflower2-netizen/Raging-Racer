extends RefCounted
## Provisional three-world vertical slice; no final campaign order or prices.
const Catalog = preload("res://scripts/content_catalog.gd")
const Drivers = preload("res://scripts/driver_catalog.gd")
const Progress = preload("res://scripts/career_progress.gd")
const START_WORLD: String = "P01"
const START_VEHICLE: String = "V01"
const NEXT_WORLD: String = "P02"
# Explicit test progression; not inferred from catalog order.
const TEST_WORLD_CHAIN: Array[String] = ["P01", "P02", "P03"]

static func next_world(world: String) -> String:
	var index := TEST_WORLD_CHAIN.find(world)
	if index < 0 or index + 1 >= TEST_WORLD_CHAIN.size():
		return ""
	return TEST_WORLD_CHAIN[index + 1]

static func unlocked_worlds(progress: Progress) -> Array[String]:
	var result: Array[String] = [START_WORLD]
	if progress == null:
		return result
	for i in range(1, TEST_WORLD_CHAIN.size()):
		if not progress.is_qualified(TEST_WORLD_CHAIN[i - 1]):
			break
		result.append(TEST_WORLD_CHAIN[i])
	return result

static func can_start(progress: Progress, driver: String, vehicle: String, world: String) -> bool:
	return progress != null and not Drivers.driver(driver).is_empty() and progress.owns_vehicle(vehicle) and world in unlocked_worlds(progress) and not Catalog.assess(vehicle, world).is_empty()

# Provisional test offer; price is not final balance.
const TEST_V02_PRICE: int = 100
const TEST_DEALER: Dictionary = {"V02": {"world": "P02", "price": TEST_V02_PRICE}, "V03": {"world": "P03", "price": 150}}

static func dealer_offers(progress: Progress) -> Array[String]:
	var offers: Array[String] = []
	for id in TEST_DEALER:
		if dealer_price(progress, id) > 0:
			offers.append(id)
	return offers

static func dealer_price(progress: Progress, vehicle: String) -> int:
	if progress == null or progress.owns_vehicle(vehicle):
		return 0
	var offer: Dictionary = TEST_DEALER.get(vehicle, {})
	if not offer.is_empty() and offer["world"] in unlocked_worlds(progress):
		return int(offer["price"])
	return 0

static func buy_vehicle(progress: Progress, vehicle: String) -> bool:
	var price := dealer_price(progress, vehicle)
	return price > 0 and progress.purchase_vehicle(vehicle, price)

# Test offers only for chassis in the current vertical slice.
const TEST_UPGRADE_PRICES: Dictionary = {"engine": 40, "traction": 30, "offense": 50, "defense": 45}

static func upgrade_price(progress: Progress, vehicle: String, category: String) -> int:
	if progress == null or not progress.owns_vehicle(vehicle) or vehicle not in ["V01", "V02", "V03"]:
		return 0
	if progress.upgrade_level(vehicle, category) != 0:
		return 0
	return int(TEST_UPGRADE_PRICES.get(category, 0))

static func buy_upgrade(progress: Progress, vehicle: String, category: String) -> bool:
	var price := upgrade_price(progress, vehicle, category)
	return price > 0 and progress.purchase_upgrade(vehicle, category, price)
