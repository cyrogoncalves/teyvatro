SMODS.Atlas({
    key = "teyvatro",
    path = "teyvatro.png",
    px = 71,
    py = 95
})

SMODS.Enhancement({
    key = "pyro",
    atlas = "teyvatro",
    pos = { x = 0, y = 0 },
    calculate = function(self, card, context)
        if context.cardarea == G.play and context.main_scoring then
            G.GAME.teyvatro_pyro_armed = true
        end
    end
})

SMODS.Enhancement({
    key = "hydro",
    atlas = "teyvatro",
    pos = { x = 0, y = 1 },
    calculate = function(self, card, context)
        if context.cardarea == G.play
            and context.main_scoring
            and G.GAME.teyvatro_pyro_armed == true
        then
            G.GAME.teyvatro_pyro_armed = false
            return { xmult = 2 }
        end
    end
})

SMODS.current_mod.calculate = function(self, context)
    if context.round_eval and G.GAME then
        G.GAME.teyvatro_pyro_armed = false
    end
end

SMODS.Back({
    key = "vaporization",
    apply = function(self, back)
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0,
            func = function()
                if not G.playing_cards or #G.playing_cards == 0 then
                    return false
                end

                local starting_cards = {}
                for _, card in ipairs(G.playing_cards) do
                    starting_cards[#starting_cards + 1] = card
                end

                pseudoshuffle(starting_cards, pseudoseed("teyvatro_vaporization"))

                local pyro_count = math.floor(#starting_cards / 2)
                for i, card in ipairs(starting_cards) do
                    local enhancement = i <= pyro_count
                        and G.P_CENTERS.m_teyvatro_pyro
                        or G.P_CENTERS.m_teyvatro_hydro
                    card:set_ability(enhancement)
                end

                return true
            end
        }))
    end
})
