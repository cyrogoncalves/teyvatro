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
        Enhanced = {
            m_teyvatro_pyro = {
                name = "Pyro Card",
                text = {
                    "Hydro takes priority; consumes 1 stack",
                    "for {X:mult,C:white}X1.5{}; else Cryo consumes all",
                    "for {X:mult,C:white}X2{}; else Electro Overload",
                    "consumes all Pyro/Electro for {X:mult,C:white}X3{}",
                    "1 in 2 to remove this enhancement",
                    "Otherwise, arms 2 Pyro stacks"
                }
            },
            m_teyvatro_hydro = {
                name = "Hydro Card",
                text = {
                    "Arms 2 Hydro stacks",
                    "When Pyro has stacks, consumes all",
                    "Pyro stacks for {X:mult,C:white}X2{} Mult"
                }
            },
            m_teyvatro_electro = {
                name = "Electro Card",
                text = {
                    "Without Pyro, sets 2 Electro stacks",
                    "With Pyro, Overload consumes all",
                    "Pyro/Electro stacks for {X:mult,C:white}X3{} Mult",
                    "1 in 2 to remove this enhancement"
                }
            },
            m_teyvatro_cryo = {
                name = "Cryo Card",
                text = {
                    "Arms 2 Cryo stacks",
                    "When Pyro has stacks, consumes 1",
                    "Pyro stack for {X:mult,C:white}X1.5{} Mult"
                }
            },
            m_teyvatro_geo = {
                name = "Geo Card",
                text = {
                    "Does not arm Geo stacks",
                    "Crystallizes with active Pyro, Hydro,",
                    "Electro, or Cryo (priority in that order)",
                    "Consumes all stacks of that element",
                    "Marks its leftmost held card for",
                    "{C:money}$2{} per reaction at round end"
                }
            }
        },
        Other = {
            teyvatro_crystal_seal = {
                name = "Crystal Seal",
                text = {
                    "Earn {C:money}$2{} at end of round",
                    "for each Crystallize on this card"
                },
            },
        }
    }
}
