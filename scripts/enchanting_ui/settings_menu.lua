local I = require('openmw.interfaces')

I.Settings.registerGroup {
    key = 'Settings_enchanting_ui',
    page = 'enchanting_ui_page',
    l10n = 'enchanting_ui',
    name = 'General Options',
    description = '',
    permanentStorage = true,
    order = 1,
    settings = {
        {
            key = 'enable_enchanting_ui',
            renderer = 'checkbox',
            name = 'Enable Enchanting Remastered',
            description = 'CHANGING THIS VALUE REQUIRES A RELOAD TO WORK',
            default = true,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'skyrim_like_enchanting',
            renderer = 'checkbox',
            name = 'Skyrim/Oblivion Like Enchanting',
            description = "When enabled, all new enchantments will always suceed but their potency will be reduced by a fraction of the player's skill.",
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'allow_negative_effects',
            renderer = 'checkbox',
            name = 'Allow Negative Effects on Self Enchantments',
            description = "When enabled, 'Harmful' effects will negatively contribute to enchantments, allowing even more powerful enchants with drawbacks! Only works on On-Self effects and contributes negatively half as much, ie -'Effect Cost'/2. Can also decrease the value of the item. The harmful effects ignore their position in the list, ie ignore compounding effect index, and instead are automatically sorted to the bottom.",
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'enchant_fail_gives_xp',
            renderer = 'checkbox',
            name = 'Enchanting Failure gives XP',
            description = "When enabled, failed enchantments will give some experience (the same experience as recharging an enchanted item).",
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'enchant_cap_multiplier',
            renderer = 'number',
            name = 'Enchantment Capacity Multiplier',
            description = 'Determines the selected Item Enchantment Capacity. A default of 1 means no change to Capacity, 2 means double, and 0.5 means half.',
            default = 1,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },
        {
            key = 'projectiles_enchant_multiplier',
            renderer = 'number',
            name = 'Projectiles Enchant Multiplier',
            description = 'Similar to Vanilla OpenMW, sets how many projectiles can be enchanted with one Soul Gem. When set to 0, only a maximum of one item can be enchanted. At 1, Soul Charge / Enchantment Points can be enchanted at once. Follows: Max Count of projectiles = Minimum of either ((Soul Charge / Enchantment Points) * Projectiles Enchant Multiplier) OR Projectile Count.',
            default = 1,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },
        {
            key = 'allow_enchant_multiple_books',
            renderer = 'checkbox',
            name = 'Enchant Multiple Books/Scrolls at once',
            description = "When enabled, will allow multiples of the same books or scrolls to be enchanted by one Soul Gem. This functions the same as Projectile Enchanting, and uses 'Projectiles Enchant Multiplier'. However, it is instead limited to 'Cast Once' Enchantment types.",
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'enchanted_item_price_scale',
            renderer = 'number',
            name = 'Enchanted Item Price Scale',
            description = "Determines how much an Enchantment will increase the item's value, ONLy based on how many Enchantment Points are used. It is simply calculated by: item cost + (Enchantment points used * Enchanted Item Price Scale). An Item's value can only increase, larger values for this setting will make any added Enchantments more valuable.",
            default = 5,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },
   	},
}

I.Settings.registerGroup {
    key = 'Settings_enchantment_points_enchanting_ui',
    page = 'enchanting_ui_page',
    l10n = 'enchanting_ui',
    name = 'Enchantment Points Options',
    description = "Options relevant to an Item's Enchantment points",
    permanentStorage = true,
    order = 2,
    settings = {
        {
            key = 'soul_charge_scales_item_enchant_cap',
            renderer = 'checkbox',
            name = 'Soul Charge Scales Item Enchantment Capacity',
            description = "When enabled, all new enchantments will have their item's enchantment capacity scaled depending on the selected Soul gem. This scales via equation: sqrt(soul charge / 'Soul Charge to Enchantment Capacity factor'). Where constant effects can be less than 1, but other types are a minimum of 1. For only constant effect items to be affected, see 'Soul Charge Scales Item Enchantment Capacity - Constant Effects Only' ",
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'soul_charge_scales_item_enchant_cap_constant_effect_only',
            renderer = 'checkbox',
            name = 'Soul Charge Scales Item Enchantment Capacity - Constant Effects Only',
            description = "If 'Soul Charge Scales Item Enchantment Capacity' is enabled, this is enabled. When enabled, all new enchantments can create a constant effect from ANY Soul value. However, the value of the soul affects the item's enchantment capacity. This scales via equation: sqrt(selected soul charge / 'Soul Charge to Enchantment Capacity factor') .",
            
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'soul_charge_to_enchant_cap_factor',
            renderer = 'number',
            name = 'Soul Charge to Enchantment Capacity factor',
            description = "This determines how an item's enchantment points scale in relation to the selected soul gem's value. Larger values mean larger souls are needed to increase enchantment capacity",
            default = 400,
			argument = {
                disabled = false,
                integer = true,
                min = 1,
                max = 1000,
            }
        },
   	},
}

I.Settings.registerGroup {
    key = 'Settings_effects_enchanting_ui',
    page = 'enchanting_ui_page',
    l10n = 'enchanting_ui',
    name = 'Effect Cost Options',
    description = "Options relevant to Magic Effects Cost",
    permanentStorage = true,
    order = 3,
    settings = {
        {
            key = 'remove_compound_effect_cost',
            renderer = 'checkbox',
            name = 'Remove compounding cost of multiple effects',
            description = 'When enabled, makes added effects past the first one have the same cost instead of the Vanilla implementation (Vanilla uses compounding effects costs after the first effect)',
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'make_fortify_skill_interactions_costlier',
            renderer = 'checkbox',
            name = 'Make Fortify Skill Interactions Costlier',
            description = 'When enabled, forces interaction based fortify skill effects to have a significantly higher enchanting cost, 100x the base cost. IE alchemy, speechcraft, mercantile, enchant, and armorer. This is to discourage the creation of "Fortify Speechcraft 100 points for 1 second" type effects.',
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'allow_duplicate_effects',
            renderer = 'checkbox',
            name = 'Allow Duplicate Effects',
            description = 'When enabled, effects can be added multiple times to the same enchantment',
            default = false,
			argument = {
                disabled = false,
            }
        },
   	},
}

I.Settings.registerGroup {
    key = 'Settings_constant_enchanting_ui',
    page = 'enchanting_ui_page',
    l10n = 'enchanting_ui',
    name = 'Constant Effect Options',
    description = 'Constant Effect - Vanilla Plus',
    permanentStorage = true,
    order = 4,
    settings = {
        {
            key = 'constant_effect_threshold',
            renderer = 'number',
            name = 'Constant Effect Threshold',
            description = 'Sets the threshold a Soul needs to have to allow constant effects.',
            default = 400,
			argument = {
                disabled = false,
                integer = true,
                min = 1,
                max = 1000,
            }
        },
        {
            key = 'constant_effect_constant_magnitude',
            renderer = 'checkbox',
            name = 'Force Constant Effect to have Equal Magnitudes',
            description = 'When enabled, new Constant Effect Enchantments will force equal Magnitudes. Max and min become equal, and are represented by a single slider. This is to discourage enchanting items with wide ranges and re-equiping them until the max is reached.',
            default = false,
			argument = {
                disabled = false,
            }
        },

   	},
}

I.Settings.registerGroup {
    key = 'Settings_vendor_enchanting_ui',
    page = 'enchanting_ui_page',
    l10n = 'enchanting_ui',
    name = 'Vendor Specific Options',
    description = 'Options only relevant to Enchanting through an NPC Vendor',
    permanentStorage = true,
    order = 5,
    settings = {
        {
            key = 'cast_once_cost_multiplier',
            renderer = 'number',
            name = 'Cast Once - Cost Multiplier',
            description = 'Multiplies Enchantment type. A value of 1 equals no change in cost from Vanilla',
            default = 1,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },
        {
            key = 'cast_on_strike_cost_multiplier',
            renderer = 'number',
            name = 'Cast On Strike - Cost Multiplier',
            description = 'Multiplies Enchantment type. A value of 1 equals no change in cost from Vanilla',
            default = 1,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },
        {
            key = 'cast_on_use_cost_multiplier',
            renderer = 'number',
            name = 'Cast On Use - Cost Multiplier',
            description = 'Multiplies Enchantment type. A value of 1 equals no change in cost from Vanilla',
            default = 1,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },
        {
            key = 'constant_effect_cost_multiplier',
            renderer = 'number',
            name = 'Constant Effect - Cost Multiplier',
            description = 'Multiplies Enchantment type. A value of 1 equals no change in cost from Vanilla',
            default = 1,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },
        {
            key = 'projectile_cost_multiplier',
            renderer = 'number',
            name = 'Projectile - Cost Multiplier',
            description = 'Scales the cost for enchanting projectiles and multiple of them. A value of 1 equals no change in cost from Vanilla. WARNING: will multiply with the Cast On Strike - Cost Multiplier above.',
            default = 0.1,
			argument = {
                disabled = false,
                integer = false,
                min = 0,
                max = 100,
            }
        },

   	},
}

I.Settings.registerGroup {
    key = 'Settings_cheats_enchanting_ui',
    page = 'enchanting_ui_page',
    l10n = 'enchanting_ui',
    name = 'Cheats',
    description = 'Cheats, over-powered, and fun options',
    permanentStorage = true,
    order = 100,
    settings = {
        {
            key = 'remove_enchant_cap_limit',
            renderer = 'checkbox',
            name = 'Remove Enchantment Capacitiy limit',
            description = 'When enabled, allows enchantments to ignore an items enchantment capacity.',
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'remove_soul_charge_limit',
            renderer = 'checkbox',
            name = 'Remove Soul Charge limit',
            description = 'When enabled, allows enchantments to ignore a Souls charge.',
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'always_success',
            renderer = 'checkbox',
            name = 'Sets enchantment creation chance to 100%',
            description = 'When enabled, all player created enchantments will succeed if requirements are meet',
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'dont_consume_item_and_soul',
            renderer = 'checkbox',
            name = 'Do not consume Soul Gem and Item on Enchant',
            description = 'When enabled, attempts and successfull enchantments no longer consume soul gems and items',
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'free_enchantments_from_vendors',
            renderer = 'checkbox',
            name = 'Free Enchantments from Vendors',
            description = 'When enabled, enchantmented items created by Vendors are free and cost 0 gold',
            default = false,
			argument = {
                disabled = false,
            }
        },
        {
            key = 'show_all_magic_effects',
            renderer = 'checkbox',
            name = 'Show all Magic effects',
            description = 'When enabled, the enchanting menu will feature all possible magic effects instead of only player known ones.',
            default = false,
			argument = {
                disabled = false,
            }
        },
   	},
}