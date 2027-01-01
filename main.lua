---@diagnostic disable: missing-fields, need-check-nil, param-type-mismatch, inject-field
SMODS.Atlas({ key = "teyvatro", path = "teyvatro.png", px = 71, py = 95 })
SMODS.Atlas({ key = "teyvatro_enhancements", path = "teyvatro.png", px = 71, py = 95 })
SMODS.Atlas({ key = "teyvatro_elements", path = "teyvatro_elements.png", px = 32, py = 32 })
SMODS.Atlas({ key = "teyvatro_consumables", path = "teyvatro_consumables.png", px = 71, py = 95 })

assert(SMODS.load_file("jokers.lua"))()

local elements = {
    { stack = "p", key = "pyro", colour = G.C.RED, tarot = "passion" },
    { stack = "h", key = "hydro", colour = G.C.BLUE, tarot = "promise" },
    { stack = "a", key = "anemo", colour = G.C.PALE_GREEN, tarot = "freedom" },
    { stack = "e", key = "electro", colour = G.C.PURPLE, tarot = "eternity" },
    { stack = "d", key = "dendro", colour = G.C.GREEN, tarot = "wisdom" },
    { stack = "c", key = "cryo", colour = G.C.UI.TEXT_LIGHT, tarot = "insight" },
    { stack = "g", key = "geo", colour = G.C.GOLD, tarot = "order" }
}

function teyvatro_refresh_ui(updates, text, element)
    if not G or not G.play then return end

    if G.GAME.teyvatro_elements_panel and G.GAME.teyvatro_elements_panel.remove
        then G.GAME.teyvatro_elements_panel:remove() end
    local nodes = {}
    for i, el in ipairs(elements) do
        if (updates[el.stack] or 0) > 0 then
            local icon = Sprite(0, 0, 1, 1, G.ASSET_ATLAS.teyvatro_elements, { x = i-1, y = 0 })
            nodes[#nodes + 1] = { n=G.UIT.O, config={ object=icon } }
        end
    end
    if text then
        nodes[#nodes + 1] = { n=G.UIT.T, config={ text=text, colour=element.colour, scale=1, shadow=true } }
    end
    G.GAME.teyvatro_elements_panel = UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = { align="cm", minw=1, minh=.5, r=.08, padding=.08, colour=G.C.CLEAR },
            nodes = {
                { n=G.UIT.R, config={ align="cm", padding=.04 }, nodes=nodes }
            }
        },
        config = { align="cm", offset={ x=0, y=-G.CARD_H*1.25 }, major=G.play, bond="Weak" }
    })
    G.GAME.teyvatro_elements_panel:juice_up(0.3, 0.3)
end

local function teyvatro_refresh(updates, text, element)
    if not G.E_MANAGER then return end
    for k, v in pairs(updates) do G.GAME.active_elements[k] = v end
    local bux = {} for k, v in pairs(G.GAME.active_elements) do bux[k] = v end
    G.E_MANAGER:add_event(Event({ func = function()
        teyvatro_refresh_ui(bux, text, element)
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
                draw_card(G.play,G.discard, it*100/play_count, 'down', false, v)
            else
                draw_card(G.play, G.hand, it*100/play_count, 'up', true, v)
            end
            it = it + 1
        end
    end
    G.GAME.teyvatro_freeze = 0
end

local function teyvatro_apply(card, context, element)
    local active = G.GAME.active_elements

    if element.key == "pyro" and active.h > 0 or element.key == "hydro" and active.p > 0 then
        teyvatro_refresh(active.h > 0 and { h=active.h-1 } or { p=0 }, "Vaporize", element)
        return { xmult = active.h > 0 and 1.5 or 2 }
    elseif element.key == "pyro" and active.c > 0 or element.key == "cryo" and active.p > 0 then
        teyvatro_refresh(active.c > 0 and { c=0 } or { p=active.p-1 }, "Melt", element)
        return { xmult = active.c > 0 and 2 or 1.5 }

    elseif element.key == "pyro" and active.e > 0 or element.key == "electro" and active.p > 0 then
        if SMODS.pseudorandom_probability(card, "teyvatro_overload", 1, 2) then
            G.E_MANAGER:add_event(Event({ func = function()
                card:set_ability(G.P_CENTERS.c_base)
            return true end }))
        end
        teyvatro_refresh({ p = 0, e = 0 }, "Overload", element)
        return { xmult = 3, card = card }

    elseif element.key == "hydro" and active.c > 0 or element.key == "cryo" and active.h > 0 then
        G.GAME.teyvatro_freeze = G.GAME.teyvatro_freeze + 1
        teyvatro_refresh({ h=0, c=0 }, "Freeze", element)
        return

    elseif element.key == "hydro" and active.e > 0 or element.key == "electro" and active.h > 0 then
        -- cumulative round-scoped mult
        G.GAME.teyvatro_electrocharged = G.GAME.teyvatro_electrocharged + 1
        local up = active.e > 0 and { h=1, e=active.e-1 } or { h=active.h-1, e=1 }
        teyvatro_refresh(up, "Electro-charged", element)
        return { mult = G.GAME.teyvatro_electrocharged }

    elseif element.key == "electro" and active.c > 0 or element.key == "cryo" and active.e > 0 then
        G.GAME.teyvatro_superconduct = 2
        teyvatro_refresh({ e=0, c=0 }, "Superconduct", element)
        return

    elseif element.key == "anemo" then
        if context.scoring_hand[#context.scoring_hand] == card then return end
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
                teyvatro_refresh({ [el.stack] = 2 }, "Swirl", el)
                return { bonus = 60 }
            end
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
                teyvatro_refresh({ [el.stack] = 0 }, "Crystallize", el)
                break
            end
        end

    else
        teyvatro_refresh({ [element.stack] = 2 })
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
    SMODS.Consumable {
        key = el.tarot,
        set = "Tarot",
        atlas = "teyvatro_consumables",
        pos = { x = i-1, y = 0 },
        config = { max_highlighted = 2, mod_conv = "m_teyvatro_" .. el.key },
        loc_vars = function(_self, info_queue, card)
            info_queue[#info_queue + 1] = G.P_CENTERS[card.ability.mod_conv]
            return { vars = { card.ability.max_highlighted, localize { type = 'name_text', set = 'Enhanced', key = card.ability.mod_conv } } }
        end,
    }
end

local function teyvatro_reset()
    G.GAME.teyvatro_freeze = 0
    G.GAME.teyvatro_electrocharged = 0
    G.GAME.teyvatro_superconduct = 0
    G.GAME.active_elements = { p=0, h=0, e=0, c=0 }
    teyvatro_refresh_ui(G.GAME.active_elements)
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
        teyvatro_refresh({})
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

            SMODS.add_card { set = 'Joker', key = 'j_teyvatro_amber' }
            SMODS.add_card { set = 'Joker', key = 'j_teyvatro_fischl' }
            SMODS.add_card { set = 'Joker', key = 'j_teyvatro_kaeya' }

            for _, k in ipairs({
                "j_marble","j_steel_joker","j_stone","j_ticket","j_glass","j_midas_mask",
                "c_magician","c_hierophant","c_empress","c_justice","c_devil","c_chariot","c_tower",
                "m_lucky","m_bonus","m_mult","m_glass","m_gold","m_steel","m_stone"
            }) do G.GAME.banned_keys[k] = true end

            return true
        end }))
    end
})
