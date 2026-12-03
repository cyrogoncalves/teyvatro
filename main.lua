SMODS.Atlas({ key = "teyvatro", path = "teyvatro.png", px = 71, py = 95 })

local teyvatro_initialized_game = nil

local function reset_teyvatro_counters()
    if not G.GAME then return end

    G.GAME.teyvatro_pyro_stacks = 0
    G.GAME.teyvatro_hydro_stacks = 0
    G.GAME.teyvatro_cryo_stacks = 0
end

local function ensure_teyvatro_counters()
    if not G.GAME then return false end

    if teyvatro_initialized_game ~= G.GAME then
        reset_teyvatro_counters()
        teyvatro_initialized_game = G.GAME
    end
    return true
end

SMODS.Enhancement({
    key = "pyro",
    atlas = "teyvatro",
    pos = { x = 0, y = 0 },
    calculate = function(self, card, context)
        if context.cardarea == G.play and context.main_scoring then
            if not ensure_teyvatro_counters() then return end

            if G.GAME.teyvatro_hydro_stacks > 0 then
                G.GAME.teyvatro_hydro_stacks = G.GAME.teyvatro_hydro_stacks - 1
                return { xmult = 1.5 }
            elseif G.GAME.teyvatro_cryo_stacks > 0 then
                G.GAME.teyvatro_cryo_stacks = 0
                return { xmult = 2 }
            else
                G.GAME.teyvatro_pyro_stacks = 2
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
            if not ensure_teyvatro_counters() then return end

            if G.GAME.teyvatro_pyro_stacks > 0 then
                G.GAME.teyvatro_pyro_stacks = 0
                return { xmult = 2 }
            else
                G.GAME.teyvatro_hydro_stacks = 2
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
            if not ensure_teyvatro_counters() then return end

            if G.GAME.teyvatro_pyro_stacks > 0 then
                G.GAME.teyvatro_pyro_stacks = G.GAME.teyvatro_pyro_stacks - 1
                return { xmult = 1.5 }
            else
                G.GAME.teyvatro_cryo_stacks = 2
            end
        end
    end
})

SMODS.current_mod.reset_game_globals = function(run_start)
    reset_teyvatro_counters()
    teyvatro_initialized_game = nil
end

SMODS.current_mod.calculate = function(self, context)
    if context.round_eval and G.GAME then
        reset_teyvatro_counters()
        teyvatro_initialized_game = nil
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
