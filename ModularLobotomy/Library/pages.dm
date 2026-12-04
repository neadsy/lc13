// Neadsy, Library pages for the libarians to use during fights. essentially scrolls from ncorp.dm
/obj/item/abnopage
	name = "Blank Abnormality Page"
	desc = "Notify a dev, Thanks!"
	slot_flags = ITEM_SLOT_POCKETS
	w_class = WEIGHT_CLASS_BULKY
	icon = 'ModularLobotomy/_lobotomyicons/library_books.dmi'
	icon_state = "book_base"
	var/cooldown
	var/in_use = FALSE
	var/cost
	var/list/activation_lines = list("Notify a dev, Thanks!")
	var/activation_time

/obj/item/abnopage/examine(mob/user)
	. = ..()
	if(cooldown > world.time)
		. +=span_notice("This page is on cooldown for [cooldown - world.time] seconds.")
	. += span_notice("Bulky, but fits in your pocket!")

/obj/item/abnopage/attack_self(mob/living/carbon/human/user)
	user.say(pick(activation_lines))

/obj/item/abnoattack
	name = "Blank Abnormality Attack Page"
	desc = "Notify a dev, Thanks!"
	slot_flags = ITEM_SLOT_POCKETS
	w_class = WEIGHT_CLASS_BULKY
	icon = 'ModularLobotomy/_lobotomyicons/library_books.dmi'
	icon_state = "book_base"
	inhand_icon_state = "book_base"
	var/cooldown
	var/in_use = FALSE
	var/cost
	var/list/activation_lines = list("Notify a dev, Thanks!")
	var/activation_time

/obj/item/abnoattack/examine(mob/user)
	. = ..()
	if(cooldown > world.time)
		. +=span_notice("This page is on cooldown for [cooldown - world.time] seconds.")
	. += span_notice("Bulky, but fits in your pocket!")
	. += span_notice("This page costs [cost] sanity to use.")

/obj/item/abnoattack/attack_self(mob/living/carbon/human/user)
	if(user.sanityhealth > cost + 10)
		user.say(pick(activation_lines))
		user.adjustSanityLoss(cost)
	else
		to_chat(user, span_warning("You do not have enough sanity to use this page!"))
		return FALSE


/obj/item/abnoattack/matchflame
	name = "Fourth Match Flame"
	desc = "On activation, this page will perform a large AOE attack infront of the user."
	activation_lines = list("Step-by-Step, burn into pitch black char...", "You'll leave me when the last match goes out, wont you?", "This light is my only hope...")
	cooldown = 120 SECONDS
	cost = 50

/obj/item/abnoattack/matchflame/attack_self(mob/living/carbon/human/user)
	..()
	var/dir_to_target = user.dir
	if(dir_to_target == NORTHWEST || dir_to_target == NORTHEAST)
		dir_to_target = 1
	if(dir_to_target == SOUTHWEST || dir_to_target == SOUTHEAST)
		dir_to_target = 2
	var/turf/source_turf = get_turf(user)
	var/turf/area_of_effect = list()
	var/turf/middle_line = list()
	var/slash_width = 4
	var/slash_length = 4
	if(dir_to_target == 4)
		middle_line = getline(get_step(user, EAST), get_ranged_target_turf(source_turf, EAST, slash_length))
		for(var/turf/T in middle_line)
			if(T.density)
				break
			for(var/turf/Y in getline(T, get_ranged_target_turf(T, NORTH, slash_width)))
				if (Y.density)
					break
				if (Y in area_of_effect)
					continue
				area_of_effect += Y
			for(var/turf/U in getline(T, get_ranged_target_turf(T, SOUTH, slash_width)))
				if (U.density)
					break
				if (U in area_of_effect)
					continue
				area_of_effect += U
	if(dir_to_target == 8)
		middle_line = getline(get_step(user, WEST), get_ranged_target_turf(source_turf, WEST, slash_length))
		for(var/turf/T in middle_line)
			if(T.density)
				break
			for(var/turf/Y in getline(T, get_ranged_target_turf(T, NORTH, slash_width)))
				if (Y.density)
					break
				if(Y in area_of_effect)
					continue
				area_of_effect += Y
			for(var/turf/U in getline(T, get_ranged_target_turf(T, SOUTH, slash_width)))
				if (U.density)
					break
				if (U in area_of_effect)
					continue
				area_of_effect += U
	if(dir_to_target == 2)
		middle_line = getline(get_step(user, NORTH), get_ranged_target_turf(source_turf, NORTH, slash_length))
		for(var/turf/T in middle_line)
			if(T.density)
				break
			for(var/turf/Y in getline(T, get_ranged_target_turf(T, EAST, slash_width)))
				if (Y.density)
					break
				if (Y in area_of_effect)
					continue
				area_of_effect += Y
			for(var/turf/U in getline(T, get_ranged_target_turf(T, WEST, slash_width)))
				if (U.density)
					break
				if (U in area_of_effect)
					continue
				area_of_effect += U
	if(dir_to_target == 1)
		middle_line = getline(get_step(user, NORTH), get_ranged_target_turf(source_turf, NORTH, slash_length))
		for(var/turf/T in middle_line)
			if(T.density)
				break
			for(var/turf/Y in getline(T, get_ranged_target_turf(T, EAST, slash_width)))
				if (Y.density)
					break
				if (Y in area_of_effect)
					continue
				area_of_effect += Y
			for(var/turf/U in getline(T, get_ranged_target_turf(T, WEST, slash_width)))
				if (U.density)
					break
				if (U in area_of_effect)
					continue
				area_of_effect += U
	else
		return FALSE
	if (!LAZYLEN(area_of_effect))
		return
	user.Immobilize(15)
	dir = dir_to_target
	playsound(get_turf(user), 'sound/weapons/fixer/generic/sheath2.ogg', 75, 0, 5)
	for(var/turf/T in area_of_effect)
		new /obj/effect/matchwarning(T)
	var/slash_damage = 80
	sleep(8)
	playsound(get_turf(user), 'sound/weapons/fixer/generic/blade3.ogg', 100, 0, 5)
	for(var/turf/T in area_of_effect)
		new /obj/effect/temp_visual/smash_effect(T)
		for(var/mob/living/L in T)
			if(L != user)
				continue
			L.deal_damage(slash_damage, RED_DAMAGE, source = user, attack_type = (ATTACK_TYPE_MELEE))

/obj/effect/matchwarning
	name = "Fourth Match Flame Warning"
	desc = "A target warning you of the ingulfing flame"
	icon = 'icons/effects/effects.dmi'
	icon_state = "matchwarn"
	move_force = INFINITY
	pull_force = INFINITY
	generic_canpass = FALSE
	movement_type = PHASING | FLYING
	var/lifetime = 0.9 SECONDS
	layer = POINT_LAYER

/obj/effect/matchwarning/Initialize()
	addtimer(CALLBACK(src, PROC_REF(fadeaway)), lifetime)

/obj/effect/matchwarning/proc/fadeaway()
	qdel(src)

/obj/item/abnosync
	name = "Blank Abnormality Sync Page"
	desc = "Notify a dev, Thanks!"
	slot_flags = ITEM_SLOT_POCKETS
	w_class = WEIGHT_CLASS_BULKY
	icon = 'ModularLobotomy/_lobotomyicons/library_books.dmi'
	icon_state = "book_base"
	inhand_icon_state = "book_base"
	var/cooldown
	var/in_use = FALSE
	var/cost
	var/tickcost
	var/list/activation_lines = list("Notify a dev, Thanks!")
	var/activation_time

/obj/item/abnosync/examine(mob/user)
	. = ..()
	if(cooldown > world.time)
		. +=span_notice("This page is on cooldown for [cooldown - world.time] seconds.")
	. += span_notice("Bulky, but fits in your pocket!")

/obj/item/abnosync/attack_self(mob/living/carbon/human/user)
	user.say(pick(activation_lines))
