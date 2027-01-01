return {
    descriptions = {
        Back = {
            b_teyvatro_vaporization = {
                name = "Vaporization Deck",
                text = {
                    "Starting deck is split evenly",
                    "between Pyro and Hydro cards"
                }
            }
        },
        Joker = {
            j_teyvatro_amber = {
                name = "Amber",
                text = {
                    "Played cards with",
                    "{C:RED}Pyro{} give",
                    "{C:mult}+#1#{} Mult when scored",
                }
            },
            j_teyvatro_bennet = {
                name = "Bennet",
                text = {
                    "{C:mult}+#1#{} Mult.",
                    "{C:money}+$#2#{} if hand is played",
                    "with less than {C:money}$#3#{}",
                    "All {C:attention}listed{} {C:green,E:1,S:1.1}probabilities{}",
                    "are always {C:attention}0{}",
                    "{C:inactive}(ex: {C:green}1 in 6{C:inactive} -> {C:green}0 in 6{C:inactive})",
                }
            },
            j_teyvatro_fischl = {
                name = "Fischl",
                text = {
                    "Gains {C:mult}+#1#{} Mult per pair",
                    "hand played this round.",
                    "Pairs {C:attention}apply{} Electro."
                }
            },
            j_teyvatro_kaeya = {
                name = "Kaeya",
                text = {
                    "{C:chips}+#1#{} Chips if played",
                    "hand is a {C:attention}High Card{}.",
                    "High cards {C:attention}apply{} Cryo."
                },
            },
        },
        Enhanced = {
            m_teyvatro_qt_shield = {
                name = "Shielded",
                text = {
                    "Earn {C:money}$2{} at end of round",
                    "for each Crystallize on this card"
                }
            },
            m_teyvatro_pyro = {
                name = "Pyro Card",
                text = { "Inflicts Pyro" }
            },
            m_teyvatro_hydro = {
                name = "Hydro Card",
                text = { "Inflicts Hydro" }
            },
            m_teyvatro_electro = {
                name = "Electro Card",
                text = { "Inflicts Electro" }
            },
            m_teyvatro_cryo = {
                name = "Cryo Card",
                text = { "Inflicts Cryo" }
            },
            m_teyvatro_geo = {
                name = "Geo Card",
                text = { "Inflicts Geo" }
            }
        },
        Tarot = {
            c_teyvatro_passion = {
                name = "Passion",
                text = {
                    "Enhances {C:attention}#1#",
                    "selected cards to",
                    "{C:attention}#2#s",
                }
            },
            c_teyvatro_promise = {
                name = "Promise",
                text = {
                    "Enhances {C:attention}#1#",
                    "selected cards to",
                    "{C:attention}#2#s",
                }
            },
            c_teyvatro_freedom = {
                name = "Freedom",
                text = {
                    "Enhances {C:attention}#1#",
                    "selected cards to",
                    "{C:attention}#2#s",
                }
            },
            c_teyvatro_eternity = {
                name = "Eternity",
                text = {
                    "Enhances {C:attention}#1#",
                    "selected cards to",
                    "{C:attention}#2#s",
                }
            },
            c_teyvatro_wisdom = {
                name = "Wisdom",
                text = {
                    "Enhances {C:attention}#1#",
                    "selected cards to",
                    "{C:attention}#2#s",
                }
            },
            c_teyvatro_insight = {
                name = "Insight",
                text = {
                    "Enhances {C:attention}#1#",
                    "selected cards to",
                    "{C:attention}#2#s",
                }
            },
            c_teyvatro_order = {
                name = "Order",
                text = {
                    "Enhances {C:attention}#1#",
                    "selected cards to",
                    "{C:attention}#2#s",
                }
            },
        },
        Other = {
            shield = {
                name = "Shielded",
                text = {
                    "{C:money}$#1#{} and consumes",
                    "if this card is held in hand",
                    "at end of round ($1 per stack)",
                }
            },
            apply = {
                name = "Apply Element",
                text = {
                    "First non-enhanced card",
                    "in scoring hand is enhanced",
                    "with the specified element",
                    "before scoring"
                }
            }

        }
    }
}
