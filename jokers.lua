---@diagnostic disable: inject-field, missing-fields, param-type-mismatch
SMODS.Atlas({ key = "teyvatro_jokers", path = "teyvatro_jokers.png", px = 71, py = 95 })

function teyvatro_imbue(element, context)
    if context.before then
        for i, c in pairs(context.scoring_hand) do
            if c.ability.set ~= "Enhanced" then
                context.scoring_hand[i]:set_ability("m_teyvatro_"..element)
                G.E_MANAGER:add_event(Event({ func = function()
                    play_sound('tarot1')
                    c:juice_up(0.3, 0.5)
                    return true
                end }))
                break
            end
        end
    end
end

SMODS.Joker {
    key = "amber",
    blueprint_compat = true,
    rarity = 1,
    cost = 4,
    pos = { x = 0, y = 0 },
    config = { extra = { mult = 6 } },
    discovered = true,
    atlas = "teyvatro_jokers",
    loc_vars = function(_self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_teyvatro_pyro
        return { vars = { card.ability.extra.mult } }
    end,
    calculate = function(_self, card, context)
        if context.individual and context.cardarea == G.play and
                SMODS.has_enhancement(context.other_card, 'm_teyvatro_pyro') then
            return {
                mult = card.ability.extra.mult,
            }
        end
    end
}

SMODS.Joker {
    key = "bennet",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 1, y = 0 },
    config = { extra = { mult = 15, dollars = 4, dollar_threshold = 10 } },
    discovered = true,
    atlas = "teyvatro_jokers",
    loc_vars = function(_self, _info_queue, card)
        return { vars = { card.ability.extra.mult, card.ability.extra.dollars, card.ability.extra.dollar_threshold } }
    end,
    calculate = function(_self, card, context)
        if context.joker_main then
            local ret = { mult = card.ability.extra.mult }
            if G.GAME.dollars < card.ability.extra.dollar_threshold then
                ret.dollars = card.ability.extra.dollars
            end
            return ret
        elseif context.fix_probability and not context.blueprint then
            return { numerator = 0 }
        end
    end
}

SMODS.Joker {
    key = "fischl",
    blueprint_compat = true,
    rarity = 1,
    cost = 5,
    pos = { x = 2, y = 0 },
    config = { extra = { t_mult = 8, type = 'Pair', count = 0 } },
    discovered = true,
    atlas = "teyvatro_jokers",
    loc_vars = function(_self, info_queue, card)
        info_queue[#info_queue+1] = {set = 'Other', key = "apply"}
        return { vars = { card.ability.extra.t_mult } }
    end,
    calculate = function(_self, card, context)
        if context.before and context.scoring_name == "Pair" then
            for i, c in pairs(context.scoring_hand) do
                if c.ability.set ~= "Enhanced" then
                    context.scoring_hand[i]:set_ability("m_teyvatro_electro")
                    --G.E_MANAGER:add_event(Event({ func = function()
                        card:juice_up(0.3, 0.5)
                        c:juice_up(0.3, 0.5)
                        play_sound('tarot1')
                        --return true
                    --end }))
                    break
                end
            end
            if context.cardarea == G.jokers then
                card.ability.extra.count = card.ability.extra.count + 1
            end
            --teyvatro_imbue("electro", context)
        elseif context.joker_main and context.scoring_name == "Pair" then
            return { mult = card.ability.extra.t_mult * card.ability.extra.count }
        elseif context.end_of_round then
            card.ability.extra.count = 0
        end
    end
} -- Fischl: +8mult per pair this round, pairs apply Electro.

SMODS.Joker {
    key = "kaeya",
    blueprint_compat = true,
    rarity = 1,
    cost = 5,
    pos = { x = 3, y = 0 },
    config = { extra = { t_chips = 60, type = 'High Card' } },
    discovered = true,
    atlas = "teyvatro_jokers",
    loc_vars = function(_self, info_queue, card)
        info_queue[#info_queue+1] = {set = 'Other', key = "apply"}
        return { vars = { card.ability.extra.t_chips } }
    end,
    calculate = function(_self, card, context)
        if context.cardarea == G.jokers and context.scoring_hand
                and context.before and context.scoring_name == "High Card" then
            G.E_MANAGER:add_event(Event({ func = function()
                context.scoring_hand[1]:set_ability("m_teyvatro_cryo")
            return true end }))
        elseif context.joker_main and context.scoring_name == "High Card" then
            return { chips = card.ability.extra.t_chips }
        end
    end
} -- Kaeya: high-card: +60chips & apply Cryo.
