---@diagnostic disable: missing-fields, need-check-nil, param-type-mismatch, inject-field
SMODS.Atlas({ key = "teyvatro", path = "teyvatro.png", px = 71, py = 95 })
SMODS.Atlas({ key = "teyvatro_enhancements", path = "teyvatro.png", px = 71, py = 95 })
SMODS.Atlas({ key = "teyvatro_elements", path = "teyvatro_elements.png", px = 32, py = 32 })

function teyvatro_refresh_ui(elements, reaction)
    if not G or not G.play then return end

    if G.GAME.teyvatro_active_stack_indicator and G.GAME.teyvatro_active_stack_indicator.remove
        then G.GAME.teyvatro_active_stack_indicator:remove() end
    local items = {
        { counter = elements.p, position = { x = 0, y = 0 } },
        { counter = elements.h, position = { x = 1, y = 0 } },
        { counter = elements.e, position = { x = 3, y = 0 } },
        { counter = elements.c, position = { x = 5, y = 0 } }
    }
    local nodes = {}
    for _, item in ipairs(items) do
        if item.counter and item.counter > 0 then
            local icon = Sprite(0, 0, 1, 1, G.ASSET_ATLAS.teyvatro_elements, item.position)
            nodes[#nodes + 1] = { n = G.UIT.O, config = { object = icon } }
        end
    end
    if reaction.text then
        nodes[#nodes + 1] = {
            n = G.UIT.T,
            config = {
                text = reaction.text,
                colour = reaction.colour or G.C.WHITE,
                scale = 1,
                shadow = true
            }
        }
    end
    G.GAME.teyvatro_active_stack_indicator = UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = { align = "cm", minw = 1, minh = 0.5, r = 0.08, padding = 0.08, colour = G.C.CLEAR },
            nodes = {
                { n = G.UIT.R, config = { align = "cm", padding = 0.04 }, nodes = nodes }
            }
        },
        config = { align = "cm", offset = { x = 0, y = -G.CARD_H * 1.25 }, major = G.play, bond = "Weak" }
    })
    G.GAME.teyvatro_active_stack_indicator:juice_up(0.3, 0.3)
end

local function teyvatro_refresh(updates, reaction)
    if not G.E_MANAGER then return end
    for k, v in pairs(updates) do G.GAME.active_elements[k] = v end
    local bux = {
        p = G.GAME.active_elements.p,
        h = G.GAME.active_elements.h,
        e = G.GAME.active_elements.e,
        c = G.GAME.active_elements.c
    }
    G.E_MANAGER:add_event(Event({ func = function()
        teyvatro_refresh_ui(bux, reaction)
        return true
    end }))
end

local shield_sprite = nil

SMODS.DrawStep {
    key = 'quantum_enhancement_overlay',
    order = 35,
    layers = { card = true, both = true },
    conditions = { facing = 'front' },
    func = function(card, _layer)
        if (card.ability.teyvatro_shield or 0) > 0 then
            if shield_sprite == nil then
                shield_sprite = Sprite(0, 0, 1, 1, G.ASSET_ATLAS.teyvatro_enhancements, { x = 0, y = 1 })
            end
            shield_sprite.role.draw_major = card
            shield_sprite:draw_shader('dissolve', nil, nil, nil, card.children.center)
        end
    end
}

local orig_card_uiBox = Card.generate_UIBox_ability_table
function Card.generate_UIBox_ability_table(self)
    local ret = orig_card_uiBox(self)
    local shield = self.ability.teyvatro_shield or 0
    if shield > 0 then
        generate_card_ui({set = 'Other', key = 'shield', vars = { shield*2 }}, ret)
    end
    return ret
end

local orig_draw_from_play_to_discard = G.FUNCS.draw_from_play_to_discard
G.FUNCS.draw_from_play_to_discard = function(e)
    if not G.GAME.teyvatro_freeze then return orig_draw_from_play_to_discard(e) end

    local play_count = #G.play.cards
    local it = 1
    for k, v in ipairs(G.play.cards) do
        if (not v.shattered) and (not v.destroyed) then
            if k > G.GAME.teyvatro_freeze then
                draw_card(G.play,G.discard, it*100/play_count,'down', false, v)
            else
                draw_card(G.play, G.hand, it*100/play_count, 'up', true, v)
            end
            it = it + 1
        end
    end
    G.GAME.teyvatro_freeze = 0
end

local elements = {
    { stack = "p", key = "pyro", colour = G.C.RED },
    { stack = "h", key = "hydro", colour = G.C.BLUE },
    { stack = "a", key = "anemo", colour = G.C.PALE_GREEN },
    { stack = "e", key = "electro", colour = G.C.PURPLE },
    { stack = "d", key = "dendro", colour = G.C.GREEN },
    { stack = "c", key = "cryo", colour = G.C.UI.TEXT_LIGHT },
    { stack = "g", key = "geo", colour = G.C.GOLD }
}

local function teyvatro_apply(card, context, element)
    local active = G.GAME.active_elements

    if element.key == "pyro" and active.e > 0 or element.key == "electro" and active.p > 0 then
        teyvatro_refresh({ p = 0, e = 0 }, { text = "Overload", colour = element.colour })
        if SMODS.pseudorandom_probability(card, "teyvatro_overload", 1, 2) then
            G.E_MANAGER:add_event(Event({ func = function()
                card:set_ability(G.P_CENTERS.c_base)
                return true
            end }))
        end
        return { xmult = 3, card = card }
    end

    if element.key == "pyro" then
        if active.h > 0 then
            teyvatro_refresh({ h = active.h - 1 }, {text="Vaporize", colour=element.colour})
            return { xmult = 1.5 }
        elseif active.c > 0 then
            teyvatro_refresh({ c = 0 }, {text="Melt", colour=element.colour})
            return { xmult = 2 }
        else
            teyvatro_refresh({ p = 2 }, {})
        end

    elseif element.key == "hydro" then
        if active.p > 0 then
            teyvatro_refresh({ p = 0 }, {text="Vaporize", colour=element.colour})
            return { xmult = 2 }
        elseif active.c > 0 then
            G.GAME.teyvatro_freeze = G.GAME.teyvatro_freeze + 1
            teyvatro_refresh({ c = 0 }, {text="Freeze", colour=element.colour})
        elseif active.e > 0 then
            -- cumulative round-scoped mult
            teyvatro_refresh(
                { h = 1, e = active.e - 1 },
                { text = "Electro-charged", colour = element.colour }
            )
            G.GAME.teyvatro_electrocharged = G.GAME.teyvatro_electrocharged + 1
            return { mult = G.GAME.teyvatro_electrocharged }
        else
            teyvatro_refresh({ h = 2 }, {})
        end

    elseif element.key == "anemo" and context.scoring_hand[#context.scoring_hand] ~= card then
        for _, el in ipairs(elements) do
            if (active[el.stack] or 0) > 0 then
                for i, c in pairs(context.scoring_hand) do
                    if c == card then
                        G.E_MANAGER:add_event(Event({ func = function()
                            context.scoring_hand[i + 1]:set_ability("m_teyvatro_"..el.key)
                            return true
                        end }))
                        break
                    end
                end
                teyvatro_refresh({ [el.stack] = 2 }, { text="Swirl", el.colour })
                return { bonus = 60 }
            end
        end

    elseif element.key == "electro" then
        if active.h > 0 then -- Electro-charged: cumulative round-scoped mult
            teyvatro_refresh(
                { h = active.e - 1, e = 1 },
                { text = "Electro-charged", colour = element.colour }
            )
            G.GAME.teyvatro_electrocharged = G.GAME.teyvatro_electrocharged + 1
            return { mult = G.GAME.teyvatro_electrocharged }
        elseif active.c > 0 then
            G.GAME.teyvatro_superconduct = 2
            teyvatro_refresh({ c = 0 }, { text = "Superconduct", colour = element.colour })
        else
            teyvatro_refresh({ e = 2 }, {})
        end

    elseif element.key == "cryo" then
        if active.p > 0 then
            teyvatro_refresh({ p = active.p - 1 }, {text="Melt", colour=element.colour})
            return { xmult = 1.5 }
        elseif active.h > 0 then
            G.GAME.teyvatro_freeze = G.GAME.teyvatro_freeze + 1
            teyvatro_refresh({ h = 0 }, {text="Freeze", colour=element.colour})
        elseif active.e > 0 then
            G.GAME.teyvatro_superconduct = 2
            teyvatro_refresh({ e = 0 }, { text = "Superconduct", colour = element.colour })
        else
            teyvatro_refresh({ c = 2 }, {})
        end

    elseif element.key == "geo" then
        for _, el in ipairs(elements) do
            if (active[el.stack] or 0) > 0 then
                for _, held_card in ipairs(G.hand.cards) do
                    if held_card.config.center.key == "m_teyvatro_" .. el.key then
                        G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.3, func = function()
                            held_card:juice_up(0.3, 0.3)
                            --play_sound(sound.sound, sound.per, sound.vol)
                            held_card.ability.teyvatro_shield = (held_card.ability.teyvatro_shield or 0) + 1
                            return true
                        end }))
                        break
                    end
                end
                teyvatro_refresh({ [el.stack] = 0 }, { text = "Crystallize", el.colour })
                break
            end
        end
    end
end

for i, el in ipairs(elements) do
    SMODS.Enhancement({
        key = el.key,
        atlas = "teyvatro",
        pos = { x = i-1, y = 0 },
        calculate = function(_self, card, context)
            if context.cardarea == G.play and context.main_scoring then
                return teyvatro_apply(card, context, el)
            end
        end
    })
end

local function teyvatro_reset()
    G.GAME.teyvatro_freeze = 0
    G.GAME.teyvatro_electrocharged = 0
    G.GAME.teyvatro_superconduct = 0
    G.GAME.active_elements = { p=0, h=0, e=0, c=0 }
    --G.GAME.teyvatro_active_stack_indicator = nil
    teyvatro_refresh_ui(G.GAME.active_elements, {})
end

SMODS.current_mod.reset_game_globals = function(_run_start)
    teyvatro_reset()
end

SMODS.current_mod.calculate = function(_self, context)
    if not G.GAME then return end
    if context.round_eval then
        teyvatro_reset()
    elseif context.individual and context.end_of_round and context.cardarea == G.hand then
        local card = context.other_card
        local count = card.ability.teyvatro_shield or 0
        if count > 0 then
            ease_dollars(2 * count)
            play_sound('gold_seal')
            card:juice_up(0.3, 0.5)
            card.ability.teyvatro_shield = 0
            return { message = "Moneh!", colour = G.C.GOLD }
        end
    elseif context.individual and context.cardarea == G.play
            and G.GAME.teyvatro_superconduct > 0 and context.other_card
            and context.other_card.ability.set ~= "Enhanced" then
        return { chips = 30, card = context.other_card }
    elseif context.after then
        G.GAME.teyvatro_superconduct = math.max(0, G.GAME.teyvatro_superconduct - 1)
        teyvatro_refresh({}, {})
    end
end

SMODS.Back({
    key = "vaporization",
    apply = function(_self, _back)
        G.E_MANAGER:add_event(Event({ func = function()
            if not G.playing_cards or #G.playing_cards == 0 then return false end

            local starting_cards = {}
            for _, card in ipairs(G.playing_cards) do
                starting_cards[#starting_cards + 1] = card
            end
            pseudoshuffle(starting_cards, pseudoseed("teyvatro_vaporization"))

            local pyro_count = math.floor(#starting_cards / 2)
            for i, card in ipairs(starting_cards) do
                if i % 2 == 0 then
                    if i % 4 == 0 then
                        card:set_ability(i <= pyro_count
                            and G.P_CENTERS.m_teyvatro_pyro
                            or G.P_CENTERS.m_teyvatro_geo)
                    else
                        card:set_ability(i <= pyro_count
                            and G.P_CENTERS.m_teyvatro_cryo
                            or G.P_CENTERS.m_teyvatro_hydro)
                    end
                end
            end

            return true
        end }))
    end
})
