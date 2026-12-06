---@omw-context player

local UI = require('openmw.ui')
local I = require('openmw.interfaces')
local Util = require('openmw.util')
local v2 = Util.vector2
local ui = require("openmw.ui")
local ambient = require('openmw.ambient')
local core = require('openmw.core')
local storage = require('openmw.storage')

local templates = require("scripts.enchanting_ui.components.templates")
local enchanter = require("scripts.enchanting_ui.enchanter")
local effects = require("scripts.enchanting_ui.components.effects")

local customize_effect_ui = {}

local debug = false

local rowHeight = 25
local window_size = {400, 600}
local effect_icon_size = v2(20,20)

local MAX_MAG =  1000
local function mag_slider_value_to_position(value)
    return (value-1)*2
end
local function mag_slider_position_to_value(position)
    return math.floor(position/2) + 1
end

local MAX_DUR =   2000
local function dur_slider_value_to_position(value)
    return value
end
local function dur_slider_position_to_value(position)
    return position
end

local MAX_AREA = 100
local function area_slider_value_to_position(value)
    return value*2
end
local function area_slider_position_to_value(position)
    return math.floor(position/2)
end

local function generate_slider(name, value_element, scrollBar_element)
    local theme = I.UIToolkit.getTheme()
    local text_width = 129

    local text_element = {
        type = UI.TYPE.Text,
        template = I.MWUI.templates.textNormal,
        props = {
            text = name,
            textSize = theme.Sizes.textNormal,
            size = v2(text_width, theme.Sizes.textNormal),
            autoSize = false
        }
    }
    return templates.flex({text_element, value_element, scrollBar_element}, name.."_slider", true, UI.ALIGNMENT.Center, UI.ALIGNMENT.End, 5, 5)
end

local function generate_select(name, dropdown_element)
    local theme = I.UIToolkit.getTheme()
    local text_width = 165

    local text_element = {
        type = UI.TYPE.Text,
        template = I.MWUI.templates.textNormal,
        props = {
            text = name,
            textSize = theme.Sizes.textNormal,
            size = v2(text_width, theme.Sizes.textNormal),
            autoSize = false
        }
    }
    return templates.flex({text_element, dropdown_element}, name.."_dropdown", true, UI.ALIGNMENT.Center, UI.ALIGNMENT.End, 5, 5)
end

---@param wnd EnchantingHandler
function customize_effect_ui.show_customize_effect_ui(wnd, effect_id, modify_effect, index_to_modify)
    templates.print(debug, "customize_effect_ui", "show_customize_effect_ui")

    -- First reset this guy
    enchanter.reset_effect_to_add()
    enchanter.effect_to_modify = modify_effect
    if enchanter.effect_to_modify then
        if index_to_modify > #enchanter.effects_with_params then
            templates.print(debug, "customize_effect_ui", "CRITICAL ERROR: attempting to modify effect outside of existing ones")
            return
        end
        enchanter.effect_to_add = templates.deepCopy(enchanter.effects_with_params[index_to_modify])
    end
    enchanter.effect_to_add.id = effect_id
    enchanter.effect_to_add.index = index_to_modify

    local titleHeight = math.floor(1.5 * rowHeight)
    local theme = I.UIToolkit.getTheme()

    local effect_icon_element = {
        name = "effect_icon",
        type = UI.TYPE.Flex,
        props = {
            horizontal = true,
            arrange = UI.ALIGNMENT.Start,
            align = UI.ALIGNMENT.Start,
        },
        content = UI.content {
            templates.padding(10, rowHeight),
            {
                name = "icon",
                type = UI.TYPE.Image,
                template = I.MWUI.templates.borders,
                props = {
                    resource = UI.texture({
                        path = core.magic.effects.records[effect_id].icon
                    }),
                    alpha = 1,
                    size = effect_icon_size,
                },
            },
            templates.padding(10, rowHeight),
            {
                name = "name",
                type = UI.TYPE.Text,
                template = I.MWUI.templates.textNormal,
                props = {
                    text = tostring(core.magic.effects.records[effect_id].name),
                    textSize = theme.Sizes.textNormal,
                }
            },
            
        }
    }

    local effect_cost = I.UIToolkit.Components.textButton { text = "Effect Cost: 0", canClick = false, style = 'thin', thickness = 0, background = 0}
    effect_cost:updateProps({position = v2(250, 10)})

    local function update_effect_to_add_cost()
        local cost = tonumber(string.format("%.1f", effects.get_effect_cost(enchanter.effect_to_add, enchanter.enchantment.type)))
        enchanter.effect_to_add.cost = cost
        effect_cost:setText("Effect Cost: " .. string.format("%.1f", cost))
    end

    local okay_btn = I.UIToolkit.Components.textButton { text = "Okay", background = 0, onClick = function() 
        
        for index, effect in ipairs(enchanter.effects_with_params) do
            -- Attribute and skill effects allow multiple/duplicates on one enchantment
            local allow_duplicate_effects = core.magic.effects.records[effect.id].hasAttribute or core.magic.effects.records[effect.id].hasSkill or storage.globalSection("Settings_effects_enchanting_ui"):get("allow_duplicate_effects")
            if effect.id == enchanter.effect_to_add.id then
                if enchanter.effect_to_modify==false and not allow_duplicate_effects then
                    UI.showMessage("This magic effect has already been added")
                    return
                end
            end
        end

        if not enchanter.check_can_use_effect(enchanter.effect_to_add) then
            enchanter.show_cant_use_effect_low_skill(enchanter.effect_to_add)
            return
        end

        if enchanter.effect_to_modify then
            wnd:modify_effect(enchanter.effect_to_add.index)
        else
            wnd:add_effect()
        end
        
        wnd:updateUI()

        customize_effect_ui.closePopup()

    end}
    okay_btn:updateProps({})
    local cancel_btn = I.UIToolkit.Components.textButton { text = "Cancel", background = 0, onClick = function() customize_effect_ui.closePopup() end}
    cancel_btn:updateProps({})
    local delete_btn = I.UIToolkit.Components.textButton { text = "Delete", background = 0, onClick = function()
        
        if enchanter.effect_to_add.index > #enchanter.effects_with_params then
            templates.print(debug, "customize_effect_ui", "ERROR: tried to delete effect outside of eith_params")
            return
        end
        
        -- Remove from UI effects 
        wnd:remove_effect(enchanter.effect_to_add.index)
        
        wnd:updateUI()

        customize_effect_ui.closePopup()
    end}
    delete_btn:updateProps({})

    local buttons = templates.flex({okay_btn.element, cancel_btn.element, delete_btn.element}, "customize_effect_btns", true, UI.ALIGNMENT.End, UI.ALIGNMENT.End, 5, 5, v2(window_size[1], titleHeight), v2(1,1), v2(1, 1))
    
    if not modify_effect then
        delete_btn:setDisabled(true)
    end

    local valid_ranges = {}
    local area_scrollbar = {}
    local is_constant_effect = enchanter.enchantment.type == core.magic.ENCHANTMENT_TYPE.ConstantEffect
    if core.magic.effects.records[enchanter.effect_to_add.id].onSelf then
        table.insert(valid_ranges, { id = core.magic.RANGE.Self,       text = "Self" })
    end
    if core.magic.effects.records[enchanter.effect_to_add.id].onTarget and not is_constant_effect then
        table.insert(valid_ranges, { id = core.magic.RANGE.Target,     text = "Target" })
    end
    if core.magic.effects.records[enchanter.effect_to_add.id].onTouch and not is_constant_effect then
        table.insert(valid_ranges, { id = core.magic.RANGE.Touch,      text = "Touch" })
    end

    if not enchanter.effect_to_modify then
        enchanter.effect_to_add.range = valid_ranges[1].id
    end

    local range_input = I.UIToolkit.Components.dropbox { -- Default is this guys is disabled
        items = valid_ranges,
        width = 150,
        maxVisibleItems = 3,
        onItemSelected = function(item, index)
            enchanter.effect_to_add.range = item.id

            update_effect_to_add_cost()
            
            if enchanter.effect_to_add.range == core.magic.RANGE.Self then
                area_scrollbar:setDisabled(true)
            else
                area_scrollbar:setDisabled(false)
            end
        end,
    }
    local range_text_element = {
        type = UI.TYPE.Text,
        template = I.MWUI.templates.textNormal,
        props = {
            text = " Range: ",
            textSize = theme.Sizes.textNormal,
            size = v2(170, theme.Sizes.textNormal),
            autoSize = false,
        }
    }
    local range = templates.flex({range_text_element, range_input.element}, "range", true, UI.ALIGNMENT.Start, UI.ALIGNMENT.Start, 5, 5)

    local valid_sliders = {}
    local force_no_area = false

    -- If constant effect only self is allowed
    if enchanter.enchantment.type == core.magic.ENCHANTMENT_TYPE.ConstantEffect then
        force_no_area = true
    end
    if #valid_ranges == 1 and valid_ranges[1].id == core.magic.RANGE.Self then
        force_no_area = true
    end

    local attributes = {}
    for _, record in ipairs(core.stats.Attribute.records) do
        table.insert(attributes, { id = record.id, text = record.name })
    end
    local attribute_select = I.UIToolkit.Components.dropbox {
        items = attributes,
        width = 150,
        maxVisibleItems = 8,
        onItemSelected = function(item, index)
            enchanter.effect_to_add.affectedAttribute = item
        end,
    }
    if core.magic.effects.records[enchanter.effect_to_add.id].hasAttribute then
        if not modify_effect then
            enchanter.effect_to_add.affectedAttribute = attributes[1]
        end
        table.insert(valid_sliders, generate_select("Attribute: ", attribute_select.element))
    end
    
    local skills = {}
    for _, record in ipairs(core.stats.Skill.records) do
            table.insert(skills, { id = record.id, text = record.name })
    end
    -- Sort Skills alphabetically
    table.sort(skills, function(a, b)
        return a.text < b.text
    end)
    
    local skill_select = I.UIToolkit.Components.dropbox {
        items = skills,
        width = 150,
        maxVisibleItems = 8,
        onItemSelected = function(item, index)
            enchanter.effect_to_add.affectedSkill = item
        end,
    }
    if core.magic.effects.records[enchanter.effect_to_add.id].hasSkill then
        if not modify_effect then
            enchanter.effect_to_add.affectedSkill = skills[1]
        end
        table.insert(valid_sliders, generate_select("Skill: ", skill_select.element))
    end


    local function on_effect_mag_slider_clicked(other_slider, other_value, position, value, is_max_slider)
        if is_max_slider and position < other_slider:getPosition() then
            other_slider:setPosition(position)
            other_value:setValue(value)
        elseif not is_max_slider and other_slider:getPosition() < position then
            other_slider:setPosition(position)
            other_value:setValue(value)
        end
    end

    local magnitudeMax_value = {}
    local magnitudeMax_scrollbar = {}
    local magnitudeMin_scrollbar = {}

    local magnitudeMin_value = I.UIToolkit.Components.textEdit {
        default = 1,
        width = 35,
        textAlignH = ui.ALIGNMENT.End,
        validate = function(text)
            if text == '' then return true, '' end
            local number = tonumber(text)
            if not number then
                return false, nil
            else
                return true, Util.clamp(number, 1, MAX_MAG)
            end
        end,
        onValueChanged = function(value)
            if value == '' then return end -- Do not update values and/or sliders in this case
            enchanter.effect_to_add.magnitudeMin = value
            magnitudeMin_scrollbar:setPosition(mag_slider_value_to_position(value), true)
            on_effect_mag_slider_clicked(magnitudeMax_scrollbar, magnitudeMax_value, mag_slider_value_to_position(value), value, false)
        end
    }
    magnitudeMin_scrollbar = I.UIToolkit.Components.scrollBar{
        horizontal = true,
        length = 250,
        handleSize = 20,
        scrollStep = 2,
        maxScroll = mag_slider_value_to_position(MAX_MAG),
        onScroll = function(position)
            local value = mag_slider_position_to_value(position)

            enchanter.effect_to_add.magnitudeMin = value
            magnitudeMin_value:setValue(value)

            on_effect_mag_slider_clicked(magnitudeMax_scrollbar, magnitudeMax_value, position, value, false)

            update_effect_to_add_cost()
        end,
    }
    local magnitudeMin = generate_slider(
        "Magnitude Min:",
        magnitudeMin_value.element,
        magnitudeMin_scrollbar.element
    )

    magnitudeMax_value = I.UIToolkit.Components.textEdit {
        default = 1,
        width = 35,
        textAlignH = ui.ALIGNMENT.End,
        validate = function(text)
            if text == '' then return true, '' end
            local number = tonumber(text)
            if not number then
                return false, nil
            else
                return true, Util.clamp(number, 1, MAX_MAG)
            end
        end,
        onValueChanged = function(value)
            if value == '' then return end -- Do not update values and/or sliders in this case
            enchanter.effect_to_add.magnitudeMax = value
            magnitudeMax_scrollbar:setPosition(mag_slider_value_to_position(value), true)
            on_effect_mag_slider_clicked(magnitudeMin_scrollbar, magnitudeMin_value, mag_slider_value_to_position(value), value, true)
        end
    }
    magnitudeMax_scrollbar = I.UIToolkit.Components.scrollBar{
        horizontal = true,
        length = 250,
        handleSize = 20,
        scrollStep = 2,
        maxScroll = mag_slider_value_to_position(MAX_MAG),
        onScroll = function(position)
            local value = mag_slider_position_to_value(position)
        
            -- TODO: handle mag specific things
            enchanter.effect_to_add.magnitudeMax = value
            magnitudeMax_value:setValue(value)
            
            on_effect_mag_slider_clicked(magnitudeMin_scrollbar, magnitudeMin_value, position, value, true)

            update_effect_to_add_cost()
        end,
    }
    local magnitudeMax = generate_slider(
        "Magnitude Max:",
        magnitudeMax_value.element,
        magnitudeMax_scrollbar.element
    )

    local magnitude_scrollbar = {}
    local magnitude_value = I.UIToolkit.Components.textEdit {
        default = 1,
        width = 35,
        textAlignH = ui.ALIGNMENT.End,
        validate = function(text)
            if text == '' then return true, '' end
            local number = tonumber(text)
            if not number then
                return false, nil
            else
                return true, Util.clamp(number, 1, MAX_MAG)
            end
        end,
        onValueChanged = function(value)
            if value == '' then return end -- Do not update values and/or sliders in this case
            enchanter.effect_to_add.magnitudeMin = value
            enchanter.effect_to_add.magnitudeMax = value
            magnitude_scrollbar:setPosition(mag_slider_value_to_position(value), true)
        end
    }
    magnitude_scrollbar = I.UIToolkit.Components.scrollBar{
        horizontal = true,
        length = 250,
        handleSize = 20,
        scrollStep = 2,
        maxScroll = mag_slider_value_to_position(MAX_MAG),
        onScroll = function(position)
            local value = mag_slider_position_to_value(position)

            enchanter.effect_to_add.magnitudeMin = value
            enchanter.effect_to_add.magnitudeMax = value
            magnitude_value:setValue(value)
            update_effect_to_add_cost()
        end,
    }
    local magnitude = generate_slider(
        "Magnitude:",
        magnitude_value.element,
        magnitude_scrollbar.element
    )
    local constant_effect_constant_magnitude = false
    if effects.get_hasMag(enchanter.effect_to_add.id) then
        if storage.globalSection("Settings_constant_enchanting_ui"):get("constant_effect_constant_magnitude") and enchanter.enchantment.type == core.magic.ENCHANTMENT_TYPE.ConstantEffect then
            constant_effect_constant_magnitude = true
            table.insert(valid_sliders, magnitude)
        else
            table.insert(valid_sliders, magnitudeMin)
            table.insert(valid_sliders, magnitudeMax)
        end
    end

    local duration_min = 1
    if effects.is_effect_applied_once(enchanter.effect_to_add.id) then
        duration_min = 0
    end

    local duration_scrollbar = {}
    local duration_value = I.UIToolkit.Components.textEdit {
        default = duration_min,
        width = 35,
        textAlignH = ui.ALIGNMENT.End,
        validate = function(text)
            if text == '' then return true, '' end
            local number = tonumber(text)
            if not number then
                return false, nil
            else
                return true, Util.clamp(number, duration_min, MAX_DUR)
            end
        end,
        onValueChanged = function(value)
            if value == '' then return end -- Do not update values and/or sliders in this case
            enchanter.effect_to_add.duration = value
            duration_scrollbar:setPosition(dur_slider_value_to_position(value), true)
        end
    }
    duration_scrollbar = I.UIToolkit.Components.scrollBar{
        horizontal = true,
        length = 250,
        handleSize = 15,
        scrollStep = 1,
        maxScroll = dur_slider_value_to_position(MAX_DUR),
        onScroll = function(position)
            local value = dur_slider_position_to_value(position)
            value = math.max(value, duration_min)

            enchanter.effect_to_add.duration = value
            duration_value:setValue(value)

            update_effect_to_add_cost()
        end,
    }
    local theme = I.UIToolkit.getTheme()
    local text_width = 129

    local duration_text = I.UIToolkit.Interactive.makeInteractive({
        tooltip = {body = "Duration defines how long an effect is active for. Some effects that support 'Applied Once' allow a duration of 0, while those that don't allow a minimum of 1. This means they are applied on every game frame instead of every second. A duration of 0 results in the same effect cost as a duration of 1. Please refer to OpenMW documentation on isAppliedOnce for Magic Effects for more info."},
    }, {
        template = I.MWUI.templates.textNormal,
        props = {
            text = "Duration:",
            textSize = theme.Sizes.textNormal,
            size = v2(text_width, theme.Sizes.textNormal),
            autoSize = false
        }
    })
    local duration = templates.flex({duration_text, duration_value.element, duration_scrollbar.element}, "duration_slider", true, UI.ALIGNMENT.Center, UI.ALIGNMENT.End, 5, 5)

    if effects.get_hasDuration(enchanter.effect_to_add.id, enchanter.enchantment.type) then
        table.insert(valid_sliders, duration)
    end
    
    local area_value = I.UIToolkit.Components.textEdit {
        default = 0,
        width = 35,
        textAlignH = ui.ALIGNMENT.End,
        validate = function(text)
            if text == '' then return true, '' end
            local number = tonumber(text)
            if not number then
                return false, nil
            else
                return true, Util.clamp(number, 0, MAX_AREA)
            end
        end,
        onValueChanged = function(value)
            if value == '' then return end -- Do not update values and/or sliders in this case
            enchanter.effect_to_add.area = value
            area_scrollbar:setPosition(area_slider_value_to_position(value), true)
        end
    }
    area_scrollbar = I.UIToolkit.Components.scrollBar{
        horizontal = true,
        length = 250,
        handleSize = 25,
        scrollStep = 2,
        maxScroll = area_slider_value_to_position(MAX_AREA),
        onScroll = function(position)
            local value = area_slider_position_to_value(position)

            enchanter.effect_to_add.area = value
            area_value:setValue(value)

            update_effect_to_add_cost()
        end,
    }
    local area = generate_slider(
        "Area:",
        area_value.element,
        area_scrollbar.element
    )
    if enchanter.effect_to_add.range == core.magic.RANGE.Self then
        area_scrollbar:setDisabled(true)
    else
        area_scrollbar:setDisabled(false)
    end
    if not force_no_area then -- Will handle enchanter.effect_to_add.range ~= core.magic.RANGE.Self on range change
        table.insert(valid_sliders, area)
    end
    
    if enchanter.effect_to_modify then
        range_input:selectById(enchanter.effect_to_add.range)
        if constant_effect_constant_magnitude then
            magnitude_scrollbar:setPosition(mag_slider_value_to_position(enchanter.effect_to_add.magnitudeMin))
        else
            magnitudeMax_scrollbar:setPosition(mag_slider_value_to_position(enchanter.effect_to_add.magnitudeMax))
            magnitudeMin_scrollbar:setPosition(mag_slider_value_to_position(enchanter.effect_to_add.magnitudeMin)) -- MAX must be set before min, to avoid min overriding the max
        end
        duration_scrollbar:setPosition(dur_slider_value_to_position(enchanter.effect_to_add.duration))
        area_scrollbar:setPosition(area_slider_value_to_position(enchanter.effect_to_add.area))

        if enchanter.effect_to_add.affectedAttribute then
            attribute_select:selectById(enchanter.effect_to_add.affectedAttribute.id)
        end
        if enchanter.effect_to_add.affectedSkill then
            skill_select:selectById(enchanter.effect_to_add.affectedSkill.id)
        end
    else
        enchanter.effect_to_add.duration = duration_min
    end

    update_effect_to_add_cost() -- run this once to set the current cost
    
    local sliders = templates.flex(valid_sliders, "customize_effect_sliders", false, UI.ALIGNMENT.Start, UI.ALIGNMENT.Start, 5, 5)

    local layout = {
        name = "customize_effect_ui",
        type = UI.TYPE.Flex,
        props = {
            horizontal = false,
        },
        content = UI.content {
            {
                props = {
                    size = v2(window_size[1], titleHeight),
                },
                content = ui.content {
                    {
                        template = I.UIToolkit.Templates.header(),
                        props = {
                            text = 'Customize Effect:',
                            textSize = theme.Sizes.textNormal + 2,
                            position = v2(5, 5),
                        },
                    },
                    effect_cost.element
                },
            },
            effect_icon_element,
            range,
            sliders,
            buttons,
        }
    }

    customize_effect_ui._closeListPopup = I.UIToolkit.Popups.show {
        body = layout,
    }
end

function customize_effect_ui.closePopup()
    if not customize_effect_ui._closeListPopup then return end
    customize_effect_ui._closeListPopup()
    customize_effect_ui._closeListPopup = nil
end

return customize_effect_ui
