// Внешность NovaSector, поведение наследуется от исходного камня BlueMoon.
// Источник и лицензия спрайтов: modular_bluemoon/icons/turf/redstone/ATTRIBUTION.md.
#define REDSTONE_ICON 'modular_bluemoon/icons/turf/redstone/red_rock.dmi'
#define REDSTONE_SIDES_ICON 'modular_bluemoon/icons/turf/redstone/red_rock_sides.dmi'
#define REDSTONE_ICON_OFFSET -8
#define REDSTONE_SIDE_LAYER (EDGED_TURF_LAYER + 0.01)
#define REDSTONE_NORTH 1
#define REDSTONE_SOUTH 2
#define REDSTONE_EAST 4
#define REDSTONE_WEST 8
#define REDSTONE_NORTHEAST 16
#define REDSTONE_SOUTHEAST 32
#define REDSTONE_SOUTHWEST 64
#define REDSTONE_NORTHWEST 128

/turf/closed/mineral/random/stationside/asteroid/porus/redstone
	icon = REDSTONE_ICON
	smooth_icon = REDSTONE_ICON
	icon_state = "red_rock-0"
	base_icon_state = "red_rock"
	smooth = SMOOTH_MORE | SMOOTH_BORDER | SMOOTH_DIAGONAL
	canSmoothWith = null

/turf/closed/mineral/random/stationside/asteroid/porus/redstone/Initialize(mapload)
	. = ..()
	initialize_redstone_appearance(src)

/turf/closed/mineral/random/stationside/asteroid/porus/redstone/diagonal_smooth(adjacencies)
	smooth_redstone_icon(src, adjacencies)

/turf/closed/mineral/random/stationside/asteroid/redstone
	icon = REDSTONE_ICON
	smooth_icon = REDSTONE_ICON
	icon_state = "red_rock-0"
	base_icon_state = "red_rock"
	smooth = SMOOTH_MORE | SMOOTH_BORDER | SMOOTH_DIAGONAL
	canSmoothWith = null

/turf/closed/mineral/random/stationside/asteroid/redstone/Initialize(mapload)
	. = ..()
	initialize_redstone_appearance(src)

/turf/closed/mineral/random/stationside/asteroid/redstone/diagonal_smooth(adjacencies)
	smooth_redstone_icon(src, adjacencies)

/turf/closed/mineral/asteroid/redstone
	icon = REDSTONE_ICON
	smooth_icon = REDSTONE_ICON
	icon_state = "red_rock-0"
	base_icon_state = "red_rock"
	smooth = SMOOTH_MORE | SMOOTH_BORDER | SMOOTH_DIAGONAL
	canSmoothWith = null

/turf/closed/mineral/asteroid/redstone/Initialize(mapload)
	. = ..()
	initialize_redstone_appearance(src)

/turf/closed/mineral/asteroid/redstone/diagonal_smooth(adjacencies)
	smooth_redstone_icon(src, adjacencies)

/turf/closed/mineral/asteroid/porous/redstone
	icon = REDSTONE_ICON
	smooth_icon = REDSTONE_ICON
	icon_state = "red_rock-0"
	base_icon_state = "red_rock"
	smooth = SMOOTH_MORE | SMOOTH_BORDER | SMOOTH_DIAGONAL
	canSmoothWith = null

/turf/closed/mineral/asteroid/porous/redstone/Initialize(mapload)
	. = ..()
	initialize_redstone_appearance(src)

/turf/closed/mineral/asteroid/porous/redstone/diagonal_smooth(adjacencies)
	smooth_redstone_icon(src, adjacencies)

/turf/closed/wall/rock/redstone
	icon = REDSTONE_ICON
	icon_state = "red_rock-0"
	base_icon_state = "red_rock"
	smooth = SMOOTH_MORE | SMOOTH_BORDER | SMOOTH_DIAGONAL
	canSmoothWith = null

/turf/closed/wall/rock/redstone/Initialize(mapload)
	. = ..()
	initialize_redstone_appearance(src)

/turf/closed/wall/rock/redstone/diagonal_smooth(adjacencies)
	smooth_redstone_icon(src, adjacencies)

/proc/initialize_redstone_appearance(turf/closed/rock)
	var/static/list/smooth_targets = list(/turf/closed/mineral/asteroid/redstone, /turf/closed/mineral/asteroid/porous/redstone, /turf/closed/mineral/random/stationside/asteroid/redstone, /turf/closed/mineral/random/stationside/asteroid/porus/redstone, /turf/closed/wall/rock/redstone)
	rock.canSmoothWith = smooth_targets
	var/matrix/offset = matrix()
	offset.Translate(REDSTONE_ICON_OFFSET, REDSTONE_ICON_OFFSET)
	rock.transform = offset
	SET_PLANE_IMPLICIT(rock, GAME_PLANE)
	rock.layer = EDGED_TURF_LAYER
	queue_smooth(rock)

/// Перевод углового сглаживания BlueMoon в 47 состояний Nova без изменения общего сглаживателя.
/proc/smooth_redstone_icon(turf/closed/rock, adjacencies)
	var/junction = 0
	if(adjacencies & N_NORTH)
		junction |= REDSTONE_NORTH
	if(adjacencies & N_SOUTH)
		junction |= REDSTONE_SOUTH
	if(adjacencies & N_EAST)
		junction |= REDSTONE_EAST
	if(adjacencies & N_WEST)
		junction |= REDSTONE_WEST
	if(adjacencies & N_NORTHEAST)
		junction |= REDSTONE_NORTHEAST
	if(adjacencies & N_SOUTHEAST)
		junction |= REDSTONE_SOUTHEAST
	if(adjacencies & N_SOUTHWEST)
		junction |= REDSTONE_SOUTHWEST
	if(adjacencies & N_NORTHWEST)
		junction |= REDSTONE_NORTHWEST
	rock.icon_state = "red_rock-[junction]"

	// Одна общая маска/кромки на сочетание соседей и плоскость этажа.
	var/static/list/appearance_cache = list()
	var/cache_key = "[junction & (REDSTONE_NORTH | REDSTONE_SOUTH | REDSTONE_EAST | REDSTONE_WEST)]-[GET_Z_PLANE_OFFSET(rock.z)]"
	var/list/appearances = appearance_cache[cache_key]
	if(!appearances)
		// Полный тайл на WALL_PLANE сохраняет маску освещения большой скалы на GAME_PLANE.
		appearances = list(mutable_appearance(REDSTONE_SIDES_ICON, "red_rock", plane = MUTATE_PLANE(WALL_PLANE, rock), appearance_flags = RESET_TRANSFORM))
		var/static/list/side_states = list("[REDSTONE_NORTH]" = "redrock_side_n", "[REDSTONE_SOUTH]" = "redrock_side_s", "[REDSTONE_EAST]" = "redrock_side_e", "[REDSTONE_WEST]" = "redrock_side_w")
		for(var/side in side_states)
			if(junction & text2num(side))
				continue
			appearances += mutable_appearance(REDSTONE_SIDES_ICON, side_states[side], layer = REDSTONE_SIDE_LAYER, plane = MUTATE_PLANE(GAME_PLANE, rock), appearance_flags = RESET_TRANSFORM)
		appearance_cache[cache_key] = appearances
	if(rock.smooth_corners == appearances)
		return
	rock.clear_smooth_overlays()
	rock.smooth_corners = appearances
	rock.add_overlay(appearances)

#undef REDSTONE_ICON
#undef REDSTONE_SIDES_ICON
#undef REDSTONE_ICON_OFFSET
#undef REDSTONE_SIDE_LAYER
#undef REDSTONE_NORTH
#undef REDSTONE_SOUTH
#undef REDSTONE_EAST
#undef REDSTONE_WEST
#undef REDSTONE_NORTHEAST
#undef REDSTONE_SOUTHEAST
#undef REDSTONE_SOUTHWEST
#undef REDSTONE_NORTHWEST
