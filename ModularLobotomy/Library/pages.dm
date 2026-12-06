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
	cooldown = 0
	cost = -50

/obj/item/abnoattack/matchflame/attack_self(mob/living/carbon/human/user)
	if(user.sanityhealth <= cost + 5)
		to_chat(user, span_warning("You do not have enough sanity to use this page!"))
		return FALSE
	if(cooldown > world.time)
		to_chat(user, span_warning("This page is on cooldown for [cooldown - world.time] seconds."))
		return FALSE
	user.adjustSanityLoss(cost)
	user.say(pick(activation_lines))
	cooldown = world.time + 120 SECONDS
	user.Immobilize(15)
	var/dir_to_target = user.dir
	var/turf/source_turf = get_step(get_turf(user), dir_to_target)
	var/turf/area_of_effect = list()
	var/turf/middle_line = list()
	var/upline = NORTH
	var/downline = SOUTH
	var/smash_length = 2
	var/smash_width = 2
	var/slash_damage = 70
	playsound(get_turf(user), 'sound/weapons/bladeslice.ogg', 50, 0, 5)
	middle_line = getline(source_turf, get_ranged_target_turf(source_turf, dir_to_target, smash_length))
	if(dir_to_target == NORTH || dir_to_target == SOUTH)
		upline = EAST
		downline = WEST
	for(var/turf/T in middle_line)
		if(T.density)
			break
		for(var/turf/Y in getline(T, get_ranged_target_turf(T, upline, smash_width)))
			if (Y.density)
				break
			if (Y in area_of_effect)
				continue
			area_of_effect += Y
		for(var/turf/U in getline(T, get_ranged_target_turf(T, downline, smash_width)))
			if (U.density)
				break
			if (U in area_of_effect)
				continue
			area_of_effect += U
	if(!dir_to_target)
		for(var/turf/TT in view(1, user))
			if (TT.density)
				break
			if (TT in area_of_effect)
				continue
			area_of_effect |= TT
	if (!LAZYLEN(area_of_effect))
		return
	user.dir = dir_to_target
	for(var/turf/T in area_of_effect)
		new /obj/effect/matchwarning(T)
	sleep(10)
	var/t1 = get_step(get_turf(user), dir_to_target)
	var/t2 = get_step(t1, upline)
	var/t3 = get_step(t2, upline)
	for(var/turf/slashturf in t3)
		new /obj/effect/matchslash
	for(var/turf/T in area_of_effect)
		for(var/mob/living/L in T)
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
	var/lifetime = 1 SECONDS
	layer = POINT_LAYER

/obj/effect/matchwarning/Initialize()
	..()
	addtimer(CALLBACK(src, PROC_REF(fadeaway)), lifetime)

/obj/effect/matchwarning/proc/fadeaway()
	qdel(src)

/obj/effect/matchslash
	name = "Fourth Match Flame"
	desc = "This light is my only hope..."
	icon = 'icons/effects/160x160.dmi'
	icon_state = "matchflame"
	move_force = INFINITY
	pull_force = INFINITY
	generic_canpass = FALSE
	movement_type = PHASING | FLYING
	var/lifetime = 1.2 SECONDS
	layer = POINT_LAYER

/obj/effect/matchslash/Initialize()
	..()
	addtimer(CALLBACK(src, PROC_REF(fadeaway)), lifetime)

/obj/effect/matchslash/proc/fadeaway()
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
	if(In_use == TRUE)
		In_use = FALSE
	else
		In_use = TRUE
