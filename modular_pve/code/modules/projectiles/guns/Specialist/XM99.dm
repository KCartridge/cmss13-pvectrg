// XM99A, The quintesential phased plasma rifle in the 40 watt range (misc.dm)

/obj/item/weapon/gun/XM99
	name = "\improper XM99A phased plasma pulse rifle"
	desc = "An experimental directed energy weapon system designed by Armat, the XM99A is a long-range prototype rifle that fires super-heated blasts of plasma which releases tremendous thermal and kinetic energy at the point of impact. Beware of friendly forces near targets. Features a trigger cut-off system to minimize friendly fire incidents."
	icon = 'modular_pve/icons/obj/items/weapons/guns/guns_by_faction/USCM/uscm.dmi'
	icon_state = "xm99a"
	item_state = "xm99a"

 /// FIGURE OUT VERSIONS BY MAP TYPE ///

	muzzleflash_iconstate  = "muzzle_flash_blue"
	muzzle_flash_color = COLOR_PURPLE
	muzzle_flash_lum = 5
	w_class = SIZE_LARGE
	flags_equip_slot = SLOT_BACK|SLOT_SUIT_STORE
	unacidable = TRUE
	map_specific_decoration = TRUE
	indestructible = TRUE
	fire_sound = 'modular_pve/sound/weapons/gun_xm99.ogg'
	reload_sound = 'sound/weapons/handling/nsg23_reload.ogg'
	unload_sound = 'sound/weapons/handling/nsg23_unload.ogg'
	current_mag = /obj/item/ammo_magazine/plasma
	force = 12
	wield_delay = WIELD_DELAY_SLOW
	attachable_allowed = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/magnetic_harness,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/reflex,
		/obj/item/attachable/scope/mini,
		/obj/item/attachable/scope/pve,
	)
	flags_gun_features = GUN_WIELDED_FIRING_ONLY|GUN_AMMO_COUNTER
	flags_item = TWOHANDED

	var/obj/effect/ebeam/plasma_beam_type = /obj/effect/ebeam/laser/plasma
	///world.time value, to prevent a lightshow without actually firing
	var/beam_cooldown = 0
	///Delay before another beam can start again, in tenths of seconds
	var/beam_delay = 20


// Stolen from the rocket-launcher code to prevent the +1 shot in the plasma rifle
/obj/item/weapon/gun/XM99/load_into_chamber(mob/user)
	return ready_in_chamber()

/obj/item/weapon/gun/XM99/reload_into_chamber(mob/user)
	if(current_mag.current_rounds <= 0)
		playsound(src, empty_sound, 25, 1)
	return TRUE

/obj/item/weapon/gun/XM99/delete_bullet(obj/projectile/projectile_to_fire, refund = 0)
	if(!current_mag)
		return
	qdel(projectile_to_fire)
	if(refund)
		current_mag.current_rounds++
	return TRUE

/obj/item/weapon/gun/XM99/proc/make_battery_drum(mob/user, remaining_rounds = 0)
	if(!current_mag)
		return

	var/obj/item/ammo_magazine/plasma/cell = new current_mag.type()
	if(remaining_rounds <= 0)
		cell.current_rounds = 0
		user.put_in_hands(cell)
	else
		cell.current_rounds = remaining_rounds
		user.put_in_hands(cell)
	cell.update_icon()

/obj/item/weapon/gun/XM99/reload(mob/user, obj/item/ammo_magazine/plasma)
	if(!plasma || !istype(plasma) || !istype(src, plasma.gun_type))
		to_chat(user, SPAN_WARNING("That's not going to fit!"))
		return

	if(current_mag)
		to_chat(user, SPAN_WARNING("[src] is already loaded!"))
		return

	if(plasma.current_rounds <= 0)
		to_chat(user, SPAN_WARNING("That battery drum is empty!"))
		return

	else
		to_chat(user, SPAN_NOTICE("You begin reloading [src]. Hold still..."))
		if(do_after(user, 20, INTERRUPT_ALL, BUSY_ICON_FRIENDLY))
			user.drop_inv_item_on_ground(plasma)
			current_mag = plasma
			plasma.forceMove(src)
			replace_ammo(,plasma)
			to_chat(user, SPAN_NOTICE("You load the new battery drum into [src]."))
			playsound(user, reload_sound, 25, 1)
		else
			to_chat(user, SPAN_WARNING("Your reload was interrupted!"))
			return
	update_icon()
	return TRUE

/obj/item/weapon/gun/XM99/unload(mob/user, reload_override = 0)
	if(user && !current_mag)
		to_chat(user, SPAN_WARNING("[src] is already empty!"))
		return
	if(user && (current_mag != null))
		to_chat(user, SPAN_NOTICE("You unload [src]."))
		playsound(user, unload_sound, 25, 1)
		if(current_mag.current_rounds > 0)
			user.visible_message(SPAN_NOTICE("[user] unloads [current_mag] from [src]."),
			SPAN_NOTICE("You unload [current_mag] from [src]."))
			make_battery_drum(user, current_mag.current_rounds)
		if(current_mag.current_rounds <= 0)
			user.visible_message(SPAN_NOTICE("[user] unloads [current_mag] from [src]."),
			SPAN_NOTICE("You unload [current_mag] from [src]."))
			make_battery_drum(user, current_mag.current_rounds)
		current_mag = null
		update_icon()

/obj/item/weapon/gun/XM99/set_gun_attachment_offsets()
	attachable_offset = list("muzzle_x" = 39, "muzzle_y" = 17,"rail_x" = 11, "rail_y" = 21, "under_x" = 19, "under_y" = 14, "stock_x" = 19, "stock_y" = 14, "side_rail_x" = 23, "side_rail_y" = 17)

/obj/item/weapon/gun/XM99/set_gun_config_values()
	..()
	set_fire_delay(FIRE_DELAY_TIER_SNIPER)
	set_burst_amount(BURST_AMOUNT_TIER_1)
	accuracy_mult = BASE_ACCURACY_MULT * 3 //you HAVE to be able to hit
	scatter = SCATTER_AMOUNT_TIER_8
	damage_mult = BASE_BULLET_DAMAGE_MULT
	recoil = RECOIL_AMOUNT_TIER_5

/obj/item/weapon/gun/XM99/set_bullet_traits()
	. = ..()
	LAZYADD(traits_to_give, list(
		BULLET_TRAIT_ENTRY_ID("vehicles", /datum/element/bullet_trait_damage_boost, 75, GLOB.damage_boost_vehicles),
		BULLET_TRAIT_ENTRY(/datum/element/bullet_trait_iff)
	))

	AddComponent(/datum/component/iff_fire_prevention)

/obj/item/weapon/gun/XM99/handle_fire(atom/target, mob/living/user, params, reflex = FALSE, dual_wield, check_for_attachment_fire, akimbo, fired_by_akimbo)

	var/datum/beam/plasma_beam
	if(!current_mag)
		click_empty(user)
		return
	if(current_mag.current_rounds <= 0)
		return
	plasma_beam = target.beam(user, "light_beam", 'icons/effects/beam.dmi', time = 0.7 SECONDS, maxdistance = 30, beam_type = plasma_beam_type, always_turn = TRUE)
	animate(plasma_beam.visuals, alpha = 255, time = 0.7 SECONDS, color = COLOR_PURPLE, luminosity = 3 , easing = SINE_EASING|EASE_OUT)
	. = ..()

// XM99 power/fuel cells (specialist.dm)

/obj/item/ammo_magazine/plasma
	name = "\improper XM99A1 battery drum"
	desc = "A hybrid battery cell and CdTe-pellet magazine designed to fit the XM99A series of phased plasma pulse rifles. Do not puncture or put in a microwave."
	caliber = "40W"
	icon_state = "xm99a_cell"
	w_class = SIZE_MEDIUM
	flags_magazine = NO_FLAGS //It's a battery, can't yank bullets or shells outa this
	max_rounds = 8
	default_ammo = /datum/ammo/energy/plasma
	gun_type = /obj/item/weapon/gun/XM99

// The "round-remover" power/fuel cell for the XM99
/obj/item/ammo_magazine/plasma/gibber
	name = "\improper XM99A1 lithium battery drum"
	desc = "A hybrid battery cell and LiTe-pellet magazine designed to fit the XM99A series of phased plasma pulse rifles. Do not puncture, put in a microwave, submerge in water or look at funny. Highly volatile."
	icon_state = "xm99a_lcell"
	max_rounds = 4
	default_ammo = /datum/ammo/energy/plasma/heavy

// The Guncase (guncases.dm)

/obj/item/storage/box/guncase/heavy/XM99
	name = "\improper XM99A plasma rifle case"
	desc = "A heavy case for storing an XM99A phased plasma pulse rifle, an experimental and deadly energy weapon system."
	icon_state = "xm99case"
	storage_slots = 7
	can_hold = list(/obj/item/weapon/gun/XM99, /obj/item/attachable/scope/pve, /obj/item/ammo_magazine/plasma)

/obj/item/storage/box/guncase/heavy/XM99/fill_preset_inventory()
	new /obj/item/weapon/gun/XM99(src)
	new /obj/item/attachable/scope/pve(src)
	new /obj/item/ammo_magazine/plasma(src)
	new /obj/item/ammo_magazine/plasma(src)
	new /obj/item/ammo_magazine/plasma(src)
	new /obj/item/ammo_magazine/plasma(src)
	new /obj/item/ammo_magazine/plasma(src)

/obj/item/storage/box/guncase/heavy/XM99/update_icon()
	overlays.Cut()
	if(opened)
		overlays += image(icon, "bigcase_lid_open")
	else
		overlays += image(icon, "xm99case_lid")
		return
	if(locate(/obj/item/weapon/gun/XM99) in contents)
		overlays += image(icon, "+xm99")



//Ammunition Effect (energy.dm)

/datum/ammo/energy/plasma
	name = "plasma bolt"
	icon_state = "arcane_barrage"
	flags_ammo_behavior = AMMO_ENERGY|AMMO_HITS_TARGET_TURF|AMMO_ANTISTRUCT
	headshot_state = HEADSHOT_OVERLAY_HEAVY
	damage = 150
	damage_type = BURN
	penetration = ARMOR_PENETRATION_TIER_8 //It's a freaking plasma beam
	accurate_range = 20
	effective_range_max = 11
	max_range = 20
	var/vehicle_slowdown_time = 2 SECONDS
	shell_speed = AMMO_SPEED_TIER_HITSCAN
	scatter = SCATTER_AMOUNT_NONE
	accuracy = HIT_ACCURACY_MULT_TIER_10
	damage_falloff = DAMAGE_FALLOFF_TIER_1
	ammo_glowing = TRUE
	bullet_light_color = COLOR_PURPLE

/datum/ammo/energy/plasma/set_bullet_traits()
	. = ..()
	LAZYADD(traits_to_give, list(
		BULLET_TRAIT_ENTRY(/datum/element/bullet_trait_incendiary, /datum/reagent/napalm/deathsquad),
		BULLET_TRAIT_ENTRY(/datum/element/bullet_trait_penetrating/heavy)
	))

/datum/ammo/energy/plasma/on_hit_mob(mob/M,obj/projectile/P)
	if(M.mob_size >= MOB_SIZE_BIG)
		var/mob/living/L = M
		L.apply_armoured_damage(damage*2.2, ARMOR_ENERGY, BURN, null, penetration)
	burst(get_turf(M),P,damage_type, 1 , 5)
	new /obj/effect/overlay/temp/plasma_impact(M)

/datum/ammo/energy/plasma/on_near_target(turf/T, obj/projectile/P)
	burst(get_turf(T),P,damage_type, 1 , 5)
	return 1

/datum/ammo/energy/plasma/on_hit_obj(obj/O,obj/projectile/P)
	if(istype(O, /obj/vehicle/multitile))
		var/obj/vehicle/multitile/mob = O
		mob.next_move = world.time + vehicle_slowdown_time
		playsound(mob, 'sound/effects/meteorimpact.ogg', 35)
		mob.at_munition_interior_explosion_effect(cause_data = create_cause_data("Plasma Blast"))
		mob.interior_crash_effect()
		mob.ex_act(150, P.dir, P.weapon_cause_data, 100)
		return
	burst(get_turf(P),P,damage_type, 1 , 5)
	new /obj/effect/overlay/temp/plasma_impact(O)

/datum/ammo/energy/plasma/on_hit_turf(turf/T,obj/projectile/P)
	burst(get_turf(T),P,damage_type, 1 , 5)
	new /obj/effect/overlay/temp/plasma_impact(T)

/datum/ammo/energy/plasma/heavy
	name = "heavy plasma bolt"
	damage = 300
	penetration = ARMOR_PENETRATION_TIER_10
	accurate_range = 13
	effective_range_max = 8
	max_range = 13 // As far as a mini-scope will let them see
	vehicle_slowdown_time = 5 SECONDS

/datum/ammo/energy/plasma/heavy/on_hit_mob(mob/M,obj/projectile/P)
	. = ..()
	cell_explosion(get_turf(M), 60, 60, EXPLOSION_FALLOFF_SHAPE_EXPONENTIAL, null, P.weapon_cause_data)
	if(iscarbon(M))
		M.ex_act(280, null, P.weapon_cause_data, 350)

/datum/ammo/energy/plasma/heavy/on_near_target(turf/T, obj/projectile/P)
	. = ..()
	cell_explosion(get_turf(T), 60, 60, EXPLOSION_FALLOFF_SHAPE_EXPONENTIAL, null, P.weapon_cause_data)

/datum/ammo/energy/plasma/heavy/on_hit_obj(obj/O,obj/projectile/P)
	. = ..()
	cell_explosion(get_turf(O), 60, 60, EXPLOSION_FALLOFF_SHAPE_EXPONENTIAL, null, P.weapon_cause_data)

/datum/ammo/energy/plasma/heavy/on_hit_turf(turf/T,obj/projectile/P)
	. = ..()
	cell_explosion(get_turf(T), 60, 60, EXPLOSION_FALLOFF_SHAPE_EXPONENTIAL, null, P.weapon_cause_data)

