/// Смешанные скалы сглаживаются вместе, а выкапывание соседа открывает нужную кромку.
/datum/unit_test/redstone_smoothing/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/turf/center = locate(origin.x + 2, origin.y + 2, origin.z)
	var/turf/southwest = locate(center.x - 1, center.y - 1, center.z)
	var/turf/northeast = locate(center.x + 1, center.y + 1, center.z)
	for(var/turf/spot as anything in block(southwest, northeast))
		spot.ChangeTurf(/turf/closed/mineral/asteroid/redstone, /turf/open/floor/plating/asteroid)
	var/turf/closed/mineral/asteroid/porous/east = get_step(center, EAST)
	east = east.ChangeTurf(/turf/closed/mineral/asteroid/porous/redstone, /turf/open/floor/plating/asteroid)
	var/turf/north = get_step(center, NORTH)
	north.ChangeTurf(/turf/closed/wall/rock/redstone, /turf/open/floor/plating/asteroid)

	smooth_icon(center)
	TEST_ASSERT_EQUAL(center.icon_state, "red_rock-255", "Разные redstone-типы не соединились в сплошную скалу")
	TEST_ASSERT_EQUAL(length(center.smooth_corners), 1, "Внутри сплошной скалы остались боковые кромки")
	var/closed_overlay_count = length(center.overlays)
	var/mutable_appearance/wall_mask = center.smooth_corners[1]
	TEST_ASSERT_EQUAL(wall_mask.plane, MUTATE_PLANE(WALL_PLANE, center), "Маска освещения находится на чужом этаже или плоскости")
	TEST_ASSERT(wall_mask.appearance_flags & RESET_TRANSFORM, "Маска освещения наследует смещение большого спрайта")

	// Взрыв/бур без моба ломает и распорки: сосед становится открытым тайлом.
	east.gets_drilled(null)
	smooth_icon(center)
	TEST_ASSERT_EQUAL(center.icon_state, "red_rock-203", "После выкапывания восточного соседа сохранились его стыки")
	TEST_ASSERT_EQUAL(length(center.smooth_corners), 2, "После выкапывания должна появиться ровно одна кромка")
	var/mutable_appearance/edge = center.smooth_corners[2]
	TEST_ASSERT_EQUAL(edge.icon_state, "redrock_side_e", "Открылась кромка с неверной стороны")
	TEST_ASSERT_EQUAL(edge.plane, MUTATE_PLANE(GAME_PLANE, center), "Кромка находится на чужом этаже или плоскости")
	TEST_ASSERT(edge.appearance_flags & RESET_TRANSFORM, "Кромка наследует смещение большого спрайта")

	var/list/open_edge_appearances = center.smooth_corners
	smooth_icon(center)
	TEST_ASSERT(center.smooth_corners == open_edge_appearances, "Повторное сглаживание пересоздаёт неизменные кромки")

	// Посторонние наложения, например руда, не должны исчезать при пересглаживании.
	var/mutable_appearance/marker = mutable_appearance('icons/turf/mining.dmi', "rock")
	center.add_overlay(marker)
	var/turf/east_spot = get_step(center, EAST)
	east_spot.ChangeTurf(/turf/closed/mineral/asteroid/redstone, /turf/open/floor/plating/asteroid)
	smooth_icon(center)
	TEST_ASSERT_EQUAL(center.icon_state, "red_rock-255", "Восстановленный сосед не закрыл стык")
	TEST_ASSERT_EQUAL(length(center.smooth_corners), 1, "После восстановления соседа осталась старая кромка")
	TEST_ASSERT_EQUAL(length(open_edge_appearances), 2, "Пересглаживание изменило общий кэш кромок")
	TEST_ASSERT_EQUAL(length(center.overlays), closed_overlay_count + 1, "Пересглаживание удалило постороннее наложение или оставило старую кромку")
	center.cut_overlay(marker)
	TEST_ASSERT_EQUAL(length(center.overlays), closed_overlay_count, "Постороннее наложение не сохранилось после пересглаживания")
