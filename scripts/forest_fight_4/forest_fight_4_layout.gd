extends RefCounted
## Projected foot positions in the two registered paintings.

const SPAWN := Vector2(652, 459)
const DOOR := Vector2(1185, 183)
const CHAMBER := Vector2(1815, 41)
const PASSAGE_GATE_LEFT := Vector2(2215, -224)
const PASSAGE_GATE_RIGHT := Vector2(2350, -235)
const PASSAGE_REPLAY := Vector2(2251, -184)
const PASSAGE_THRESHOLD := Rect2(2250, -285, 103, 48)
const PASSAGE_SHADOW := Vector2(2302, -262)
const FLOOR := [
	# Walkable earth beside the southwest fence and overhanging canopy.
	Vector2(461, 640), Vector2(445, 611), Vector2(441, 569), Vector2(439, 535), Vector2(455, 465),
	Vector2(475, 399), Vector2(563, 365), Vector2(678, 331), Vector2(753, 264),
	Vector2(847, 222), Vector2(924, 226), Vector2(1030, 202), Vector2(1118, 164),
	# Ground at the foot of the cave's entrance-side ledges.
	Vector2(1182, 130), Vector2(1278, 84), Vector2(1345, 46), Vector2(1420, 10),
	Vector2(1480, -25), Vector2(1530, -49), Vector2(1580, -74), Vector2(1634, -100),
	Vector2(1685, -137), Vector2(1848, -175), Vector2(2030, -195), Vector2(2160, -219),
	Vector2(2317, -233), Vector2(2372, -168), Vector2(2350, -87), Vector2(2414, 12),
	Vector2(2360, 112), Vector2(2276, 184), Vector2(2071, 256), Vector2(1866, 289),
	Vector2(1693, 250), Vector2(1480, 195), Vector2(1330, 229), Vector2(1260, 248),
	Vector2(1199, 235), Vector2(1125, 267), Vector2(1055, 324), Vector2(977, 363),
	# Path side of the east fence and the tall foreground boulder.
	Vector2(929, 382), Vector2(888, 393), Vector2(853, 425), Vector2(829, 462),
	Vector2(786, 479), Vector2(748, 495), Vector2(719, 526), Vector2(703, 560),
	Vector2(710, 579), Vector2(635, 612), Vector2(521, 648),
]
const FOREST_STONE := [
	Vector2(453, 546), Vector2(477, 531), Vector2(515, 524), Vector2(536, 531),
	Vector2(538, 545), Vector2(522, 556), Vector2(484, 565), Vector2(459, 559),
]
const ROCK := [
	Vector2(1955, 143), Vector2(1992, 114), Vector2(2048, 104), Vector2(2124, 123),
	Vector2(2138, 144), Vector2(2102, 167), Vector2(2023, 173), Vector2(1983, 163),
]
const BAT_SPACE := [
	Vector2(1380, 133), Vector2(1570, -42), Vector2(1730, -131), Vector2(2120, -163),
	Vector2(2255, -131), Vector2(2330, 5), Vector2(2220, 178), Vector2(1880, 245),
	Vector2(1540, 161),
]


static func floor_with_passage() -> Array:
	var opening := FLOOR.find(Vector2(2317, -233))
	var pocket := [PASSAGE_GATE_LEFT, Vector2(2258, -279), Vector2(2334, -292),
		PASSAGE_GATE_RIGHT]
	return FLOOR.slice(0, opening) + pocket + FLOOR.slice(opening + 1)


static func flight_position(target: Vector2) -> Vector2:
	if Geometry2D.is_point_in_polygon(target, PackedVector2Array(BAT_SPACE)):
		return target
	var closest := BAT_SPACE[0] as Vector2
	for i in BAT_SPACE.size():
		var point := Geometry2D.get_closest_point_to_segment(target, BAT_SPACE[i], BAT_SPACE[(i + 1) % BAT_SPACE.size()])
		if target.distance_squared_to(point) < target.distance_squared_to(closest):
			closest = point
	return closest
