SMODS.Atlas({ key = "teyvatro", path = "teyvatro.png", px = 71, py = 95 })
SMODS.Atlas({ key = "teyvatro_elements", path = "teyvatro_elements.png", px = 32, py = 32 })

local function teyvatro_create_active_stack_indicator(p, h, c)
    local items = {
        { counter = p, position = { x = 0, y = 0 } },
        { counter = h, position = { x = 1, y = 0 } },
        { counter = c, position = { x = 5, y = 0 } }
    }
    local nodes = {}
    for _, item in ipairs(items) do
        if item.counter and item.counter > 0 then
            local icon = Sprite(0, 0, 1, 1, G.ASSET_ATLAS.teyvatro_elements, item.position)
            nodes[#nodes + 1] = {
                n = G.UIT.C,
                config = { align = "cm", padding = 0.05 },
                nodes = {
                    { n = G.UIT.O, config = { object = icon, scale = 0.64 * item.counter } }
                }
            }
        end
    end
    return nodes
end

function teyvatro_refresh_active_stack_indicator(p, h, c)
    if not G or not G.play then return end

    if G.teyvatro_active_stack_indicator
        then G.teyvatro_active_stack_indicator:remove() end
    G.teyvatro_active_stack_indicator = UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = { align = "cm", minw = 1, minh = 0.5, r = 0.08, padding = 0.08, colour = G.C.CLEAR },
            nodes = {
                { n = G.UIT.R, config = { align = "cm", padding = 0.04 }, nodes = teyvatro_create_active_stack_indicator(p, h, c) }
            }
        },
        config = { align = "cm", offset = { x = 0, y = -G.CARD_H * 1.25 }, major = G.play, bond = "Weak" }
    })
    --G.teyvatro_active_stack_indicator:recalculate()
    G.teyvatro_active_stack_indicator:juice_up(0.3, 0)
end

local function teyvatro_queue_active_stack_indicator_refresh(p, h, c)
    if not G or not G.E_MANAGER then return end

    G.E_MANAGER:add_event(Event({ trigger = "after", delay = 0, func = function()
        teyvatro_refresh_active_stack_indicator(p, h, c)
        return true
    end }))
end

SMODS.Enhancement({
    key = "pyro",
    atlas = "teyvatro",
    pos = { x = 0, y = 0 },
    calculate = function(self, card, context)
        if context.cardarea == G.play and context.main_scoring then
            if G.GAME.teyvatro_hydro_stacks > 0 then
                G.GAME.teyvatro_hydro_stacks = G.GAME.teyvatro_hydro_stacks - 1
                teyvatro_queue_active_stack_indicator_refresh(0, G.GAME.teyvatro_hydro_stacks, 0)
                return { xmult = 1.5, message = "vaporize", card = context.other_card }
            elseif G.GAME.teyvatro_cryo_stacks > 0 then
                G.GAME.teyvatro_cryo_stacks = 0
                teyvatro_queue_active_stack_indicator_refresh(0, 0, 0)
                return { xmult = 2 }
            else
                G.GAME.teyvatro_pyro_stacks = 2
                teyvatro_queue_active_stack_indicator_refresh(2, 0, 0)
            end
        end
    end
})

SMODS.Enhancement({
    key = "hydro",
    atlas = "teyvatro",
    pos = { x = 1, y = 0 },
    calculate = function(self, card, context)
        if context.cardarea == G.play and context.main_scoring then
            if G.GAME.teyvatro_pyro_stacks > 0 then
                G.GAME.teyvatro_pyro_stacks = 0
                teyvatro_queue_active_stack_indicator_refresh(0, 0, 0)
                return { xmult = 2, message = "VAPORIZE", card = context.other_card }
            else
                G.GAME.teyvatro_hydro_stacks = 2
                teyvatro_queue_active_stack_indicator_refresh(0, 2, 0)
            end
        end
    end
})

SMODS.Enhancement({
    key = "cryo",
    atlas = "teyvatro",
    pos = { x = 5, y = 0 },
    calculate = function(self, card, context)
        if context.cardarea == G.play and context.main_scoring then
            if G.GAME.teyvatro_pyro_stacks > 0 then
                G.GAME.teyvatro_pyro_stacks = G.GAME.teyvatro_pyro_stacks - 1
                teyvatro_queue_active_stack_indicator_refresh(G.GAME.teyvatro_pyro_stacks, 0, 0)
                return { xmult = 1.5 }
            else
                G.GAME.teyvatro_cryo_stacks = 2
                teyvatro_queue_active_stack_indicator_refresh(0, 0, 2)
            end
        end
    end
})

local function reset_teyvatro_counters()
    --G.GAME.active_elements = { p=0, h=0, c=0 }
    G.GAME.teyvatro_pyro_stacks = 0
    G.GAME.teyvatro_hydro_stacks = 0
    G.GAME.teyvatro_cryo_stacks = 0
    teyvatro_refresh_active_stack_indicator(0, 0, 0)
end

SMODS.current_mod.reset_game_globals = function(run_start)
    reset_teyvatro_counters()
end

SMODS.current_mod.calculate = function(self, context)
    if context.round_eval and G.GAME then
        reset_teyvatro_counters()
    end
end

SMODS.Back({
    key = "vaporization",
    apply = function(self, back)
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0,
            func = function()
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
            end
        }))
    end
})
