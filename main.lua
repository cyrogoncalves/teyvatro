---@diagnostic disable: missing-fields, need-check-nil, param-type-mismatch, inject-field
SMODS.Atlas({ key = "teyvatro", path = "teyvatro.png", px = 71, py = 95 })
SMODS.Atlas({ key = "teyvatro_elements", path = "teyvatro_elements.png", px = 32, py = 32 })

function teyvatro_refresh_ui(elements, reaction)
    if not G or not G.play then return end

    if G.GAME.teyvatro_active_stack_indicator
        then G.GAME.teyvatro_active_stack_indicator:remove() end
    local items = {
        { counter = elements.p, position = { x = 0, y = 0 } },
        { counter = elements.h, position = { x = 1, y = 0 } },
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
        c = G.GAME.active_elements.c
    }
    G.E_MANAGER:add_event(Event({ func = function()
        teyvatro_refresh_ui(bux, reaction)
        return true
    end }))
end

SMODS.Enhancement({
    key = "pyro",
    atlas = "teyvatro",
    pos = { x = 0, y = 0 },
    calculate = function(_self, _card, context)
        if context.cardarea == G.play and context.main_scoring then
            if G.GAME.active_elements.h > 0 then
                teyvatro_refresh({ h = G.GAME.active_elements.h - 1 }, {text="Vaporize", colour=G.C.RED})
                return { xmult = 1.5, card = context.other_card }
            elseif G.GAME.active_elements.c > 0 then
                teyvatro_refresh({ c = 0 }, {text="Melt", colour=G.C.RED})
                return { xmult = 2 }
            else
                teyvatro_refresh({ p = 2 }, {})
            end
        end
    end
})

SMODS.Enhancement({
    key = "hydro",
    atlas = "teyvatro",
    pos = { x = 1, y = 0 },
    calculate = function(_self, _card, context)
        if context.cardarea == G.play and context.main_scoring then
            if G.GAME.active_elements.p > 0 then
                teyvatro_refresh({ p = 0 }, {text="Vaporize", colour=G.C.BLUE})
                return { xmult = 2, card = context.other_card }
            else
                teyvatro_refresh({ h = 2 }, {})
            end
        end
    end
})

SMODS.Enhancement({
    key = "cryo",
    atlas = "teyvatro",
    pos = { x = 5, y = 0 },
    calculate = function(_self, _card, context)
        if context.cardarea == G.play and context.main_scoring then
            if G.GAME.active_elements.p > 0 then
                teyvatro_refresh({ p = G.GAME.active_elements.p - 1 }, {text="Melt", colour=G.C.UI.TEXT_LIGHT})
                return { xmult = 1.5 }
            else
                teyvatro_refresh({ c = 2 }, {})
            end
        end
    end
})

local function teyvatro_reset()
    G.GAME.active_elements = { p=0, h=0, c=0 }
    G.GAME.teyvatro_active_stack_indicator = nil
    teyvatro_refresh_ui(G.GAME.active_elements, {})
end

SMODS.current_mod.reset_game_globals = function(_run_start)
    teyvatro_reset()
end

SMODS.current_mod.calculate = function(_self, context)
    if context.round_eval and G.GAME then
        teyvatro_reset()
    elseif context.after and G.GAME then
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
                card:set_ability(i <= pyro_count
                    and G.P_CENTERS.m_teyvatro_pyro
                    or G.P_CENTERS.m_teyvatro_hydro)
            end

            return true
        end }))
    end
})
