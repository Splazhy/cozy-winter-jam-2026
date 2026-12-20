@tool
class_name MugSprite extends Sprite2D

enum MugDecal {
	NONE,
	BAD_COFFEE,
	BLACK_CAT,
	BRICK_WALL,
	CODE,
	DDPAT,
	BEST_DAD,
	GIRAFFE,
	HATSUNE_MIKU,
	HEART,
	I_LOVE_COFFEE,
	POLKADOT_GREEN,
	POLKADOT_PINK,
	POLKADOT_RAINBOW,
	POLKADOT_YELLOW,
	TOMATO_VINES,
}

const MUG_DECAL_TO_REGION_POS: Dictionary[MugDecal, Vector2] = {
	MugDecal.HEART: Vector2i(0, 0),
	MugDecal.CODE: Vector2i(1, 0),
	MugDecal.POLKADOT_RAINBOW: Vector2i(2, 0),
	MugDecal.POLKADOT_PINK: Vector2i(3, 0),
	MugDecal.POLKADOT_GREEN: Vector2i(0, 1),
	MugDecal.POLKADOT_YELLOW: Vector2i(1, 1),
	MugDecal.BLACK_CAT: Vector2i(2, 1),
	MugDecal.TOMATO_VINES: Vector2i(3, 1),
	MugDecal.BEST_DAD: Vector2i(0, 2),
	MugDecal.DDPAT: Vector2i(1, 2),
	MugDecal.GIRAFFE: Vector2i(2, 2),
	MugDecal.BAD_COFFEE: Vector2i(3, 2),
	MugDecal.I_LOVE_COFFEE: Vector2i(0, 3),
	MugDecal.HATSUNE_MIKU: Vector2i(1, 3),
	MugDecal.BRICK_WALL: Vector2i(2, 3),
	MugDecal.NONE: Vector2i(3, 3),
}

const MUG_SPRITE_SIZE = Vector2(76, 66)

@export var decal := MugDecal.NONE:
	set(value):
		if value == decal:
			return
		decal = value
		self.region_enabled = true
		self.region_rect.position = MUG_SPRITE_SIZE * MUG_DECAL_TO_REGION_POS[decal]

enum LiquidType {
	WATER,
	MILK,
	TEA,
	COCOA,
	COFFEE,
}

const LIQUID_TYPE_TO_REGION_POS: Dictionary[LiquidType, Vector2] = {
	LiquidType.WATER: Vector2(0, 0),
	LiquidType.MILK: Vector2(0, 1),
	LiquidType.TEA: Vector2(0, 2),
	LiquidType.COCOA: Vector2(0, 3),
	LiquidType.COFFEE: Vector2(0, 4),
}

const LIQUID_SPRITE_SIZE = Vector2(54, 8)

@export var liquid := LiquidType.WATER:
	set(value):
		if value == liquid:
			return
		liquid = value
		# We need call_deferred here because the setter might get called before _ready()
		(func():
			$Liquid.region_rect.position = LIQUID_SPRITE_SIZE * LIQUID_TYPE_TO_REGION_POS[liquid]
		).call_deferred()

@export var liquid_fill := 0.0:
	set(value):
		if value == liquid_fill:
			return
		liquid_fill = clamp(value, 0, 1)
		(func():
			$Liquid.offset.y = lerp(50, 0, liquid_fill)
		).call_deferred()


func adjust_z_order(fake_depth: bool):
	$Liquid.z_as_relative = fake_depth
	$Back.z_as_relative = fake_depth
	if fake_depth:
		self.z_index = 0
		$Liquid.z_index = -2
		$Back.z_index = -3
	else:
		self.z_index = 5
		$Liquid.z_index = 4
		$Back.z_index = 3

func clear():
	liquid = MugSprite.LiquidType.WATER
	liquid_fill = 0.0