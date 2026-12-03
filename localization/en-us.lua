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
                    "for {X:mult,C:white}X1.5{}; else Cryo",
                    "consumes all for {X:mult,C:white}X2{}",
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
            m_teyvatro_cryo = {
                name = "Cryo Card",
                text = {
                    "Arms 2 Cryo stacks",
                    "When Pyro has stacks, consumes 1",
                    "Pyro stack for {X:mult,C:white}X1.5{} Mult"
                }
            }
        }
    }
}
