class_name Order extends RefCounted

var id: int = 1
# "cocoa" | "tea" | "coffee" | "milk" | "water"
var drink: StringName = "cocoa"
# 0 | 1 | 2
var sugar: int = 1
var milk_splash: bool = false

static var rng = RandomNumberGenerator.new()
static var valid_drinks = [&"cocoa", &"tea", &"coffee", &"milk", &"water"]
static var valid_drinks_weights = PackedFloat32Array([1, 1, 1, 0.2, 0.2])

static func new_random() -> Order:
    var order = Order.new()

    order.drink = valid_drinks[rng.rand_weighted(valid_drinks_weights)]
    if order.drink == "water":
        order.sugar = 0
        order.milk_splash = false
    elif order.drink == "milk":
        order.sugar = rng.rand_weighted(PackedFloat32Array([3, 1, 1]))
        order.milk_splash = false
    else:
        order.sugar = rng.rand_weighted(PackedFloat32Array([1, 3, 1]))
        order.milk_splash = 0.5 < rng.randf()
    
    return order
