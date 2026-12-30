//This file contains the components of the facility functions that you can fix.

//Warning very W.I.P. code probs nothing of this is final since this is for texting.

/obj/machinery/enkrush_func
	density = TRUE
	anchored = TRUE
	var/department
	var/repaired = FALSE
	var/repair_state = 0
	var/fixed_state = "exonet_node"
	var/fix_announcement
	var/fix_hint = "The panel is closed shut with a few screws"

//Unless we make a more complex way to fix them, I suggest adding a required item to fix, atleast for now. Maybe we can implement something like that later?
//	var/required_item

/obj/machinery/enkrush_func/examine(mob/user)
	. = ..()
	to_chat(user, span_red("[fix_hint]"))

//Checks if a certain department was fixed. If it was, return FALSE, if not. Return TRUE.
/proc/func_check(department)
	if(SSmaptype.maptype == "enkephalin_rush" && SSlobotomy_corp.fixed_departments[department] == FALSE)
		return TRUE
	else
		return FALSE

/obj/machinery/enkrush_func/proc/fix_department(user, fix_announcement)
	icon_state = fixed_state
	repaired = TRUE
	balloon_alert(user, "You fix the [src].")
	SSlobotomy_corp.fixed_departments[department] = TRUE
	priority_announce("The [src] has been repaired, Systems related to it will begin to function shortly.", "Facility Announcement")

/obj/machinery/enkrush_func/attackby(obj/item/P, mob/user, params)
	switch(repair_state)
		if(0)
			if(P.tool_behaviour == TOOL_SCREWDRIVER)
				to_chat(user, span_notice("You start to disconnect the display..."))
				if(P.use_tool(src, user, 20, volume=50))
					to_chat(user, span_notice("The shattered display scatters around your feet..."))
					++repair_state
					fix_hint = "The circuitry has been destroyed and needs to be prepared for replacement."
				return
		if(1)
			if(P.tool_behaviour == TOOL_WIRECUTTER)
				P.play_tool_sound(src)
				to_chat(user, span_notice("You remove the crushed and twisted cables."))
				++repair_state
				fix_hint = "It is missing wires."
				return
		if(2)
			if(istype(P, /obj/item/stack/cable_coil))
				if(!P.tool_start_check(user, amount=5))
					return
				to_chat(user, span_notice("You begin to reconnect the wiring..."))
				if(P.use_tool(src, user, 20, volume=50, amount=5))
					if(repair_state != 2)
						return
					to_chat(user, span_notice("You've successfully repaired the internals of the [src]."))
					++repair_state
					fix_hint = "The front panel is unscrewed."
		if(3)
			if(P.tool_behaviour == TOOL_SCREWDRIVER)
				to_chat(user, span_notice("You start to reconnect the display..."))
				if(P.use_tool(src, user, 20, volume=50))
					fix_department(user, fix_announcement)

/obj/machinery/enkrush_func/info
	name = "Information Processing Console"
	icon_state = "exonet_node_off"
	fixed_state = "exonet_node"
	department = "Information"

/obj/machinery/enkrush_func/safety
	name = "Central Regenerator Unit"
	icon_state = "exonet_node_off"
	department = "Safety"

/obj/machinery/enkrush_func/training
	name = "Agent Training Optimization Algorithm Server"
	icon_state = "exonet_node_off"
	department = "Training"

/obj/machinery/enkrush_func/control
	name = "Primary Qlipoth Deterrence Control Node"
	icon_state = "exonet_node_off"
	department = "Control"

/obj/machinery/enkrush_func/control/fix_department()
	..()
	for(var/client/C in GLOB.clients)
		if(istype(C.mob, /mob/living/carbon))
			C.mob:attributes["Fortitude"].level_buff -= ENKRUSH_DEBUFF
			C.mob:attributes["Prudence"].level_buff -= ENKRUSH_DEBUFF

/obj/machinery/enkrush_func/training/fix_department()
	..()
	for(var/client/C in GLOB.clients)
		if(istype(C.mob, /mob/living/carbon))
			C.mob:attributes["Temperance"].level_buff -= ENKRUSH_DEBUFF

/obj/machinery/door/poddoor/ert/enkrush
	desc = "A heavy duty blast door. It seems that it won't open until all the departments are fixed."
	id = "enkrush1"

/obj/machinery/door/poddoor/ert/enkrush/all
	id = "enkrush2"

/obj/machinery/button/door/indestructible/enkrush
	id = "enkrush1"
	//If all five deps are needed.
	var/five_departments = FALSE

/obj/machinery/button/door/indestructible/enkrush/all
	id = "enkrush2"
	five_departments = TRUE

/obj/machinery/button/door/indestructible/enkrush/attack_hand()
	var/fixed_departments_total = 0
	var/i
	say("Part 1 works.")
	for(i=0, i<5, i++)
		say("      Part      2      works.")
		if(SSlobotomy_corp.fixed_departments[i])
			fixed_departments_total ++
		say(fixed_departments_total)
	if(fixed_departments_total >= 4 && !five_departments)
		..()
	if(fixed_departments_total >= 5 && five_departments)
		..()
		return
	say("UNAUTHORIZED ACCESS: SITE LOCKDOWN IN PROGRESS")
