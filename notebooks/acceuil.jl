try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% code id=812f6f
using Casino
using WGLMakie
import WGLMakie.Makie

WGLMakie.activate!()

#%% code id=83c672
function charger_interface(fichier)

    code = read(fichier, String)

    cellules = split(code, r"(?m)^#+%%[^\n]*\n")

    for cellule in cellules[2:end]

        texte = strip(cellule)

        # Ignorer les cellules Markdown
        startswith(texte, "@md") && continue

        # Ignorer l'activation du projet
        startswith(texte, "import Pkg") && continue

        # Ignorer le lancement automatique
        startswith(texte, "WGLMakie.activate!()") && continue

        # Adapter temporairement le Craps
        texte = replace(
            texte,
            "function craps_app(;" =>
            "function craps_app(fig;"
        )

        texte = replace(
            texte,
            "fig = Makie.Figure(size = (1200, 760), fontsize = 16)" =>
            ""
        )

        # Adapter temporairement le Yams
        texte = replace(
            texte,
            "function lancer_interface_yams(solde_depart=100.0)" =>
            "function lancer_interface_yams(solde_depart, fig)"
        )

        texte = replace(
            texte,
            "fig = Figure(size = (1000, 600))" =>
            ""
        )

        include_string(@__MODULE__, texte, fichier)

    end
end

#%% code id=8232cf
charger_interface("notebooks/roulette.jl")
charger_interface("notebooks/craps.jl")
charger_interface("notebooks/yams.jl")

#%% code id=c3ea02
const ACCUEIL_FOND = "#101D16"
const ACCUEIL_DORE = "#D9B66D"
const ACCUEIL_VERT = "#254D37"

#%% code id=5457f5
function nettoyer_interface!(fig)

    for element in copy(fig.content)
        delete!(element)
    end

    trim!(fig.layout)

    # Récupération des dimensions
    nb_lignes, nb_colonnes = size(fig.layout)

    for i in 1:nb_colonnes
        colsize!(fig.layout, i, Auto())
    end

    for i in 1:nb_lignes
        rowsize!(fig.layout, i, Auto())
    end

    return fig
end

#%% code id=df3de3
function menu_casino!(fig)

    nettoyer_interface!(fig)

    fig.scene.backgroundcolor[] = Makie.to_color(ACCUEIL_FOND)

    
    # TITRE

    Makie.Label(
        fig[1, 1:3],
        "♠    ♥    ♣    ♦",
        fontsize = 50,
        color = ACCUEIL_DORE
    )

    Makie.Label(
        fig[2, 1:3],
        "CASINO ROYALE",
        fontsize = 65,
        color = ACCUEIL_DORE,
        font = :bold
    )

    Makie.Label(
        fig[3, 1:3],
        "Bienvenue dans notre casino virtuel",
        fontsize = 28,
        color = :white
    )

    Makie.Label(
        fig[4, 1:3],
        "CHOISISSEZ VOTRE JEU",
        fontsize = 25,
        color = ACCUEIL_DORE
    )

    # INFORMATIONS DES JEUX

    jeux = [:roulette, :craps, :yams]

    noms = ["ROULETTE", "CRAPS", "YAMS"]

    symboles = ["◉", "⚄ ⚂", "⚀ ⚄ ⚅"]

    descriptions = [
        "37 numéros\nLa roue du hasard",
        "Deux dés\nLe jeu des paris",
        "Cinq dés\nLe jeu des combinaisons"
    ]

    # CREATION DES PANNEAUX

    for i in 1:3

        panneau = fig[5, i] = GridLayout()

        Box(
            panneau[1:4, 1],
            color = ACCUEIL_VERT,
            strokecolor = ACCUEIL_DORE,
            strokewidth = 2,
            cornerradius = 15
        )

        Makie.Label(
            panneau[1, 1],
            symboles[i],
            fontsize = 65,
            color = ACCUEIL_DORE
        )

        Makie.Label(
            panneau[2, 1],
            noms[i],
            fontsize = 32,
            font = :bold,
            color = ACCUEIL_DORE
        )

        Makie.Label(
            panneau[3, 1],
            descriptions[i],
            fontsize = 20,
            color = :white,
            justification = :center
        )

        bouton = Makie.Button(
            panneau[4, 1],
            label = "JOUER",
            buttoncolor = ACCUEIL_DORE,
            labelcolor = :black,
            fontsize = 22,
            width = 250,
            height = 60
        )

        rowgap!(panneau, 20)

        on(bouton.clicks) do _
            ouvrir_jeu!(fig, jeux[i])
        end

    end

    # PIED DE PAGE

    Makie.Label(
        fig[6, 1:3],
        "Master 1 MIASHS | Statistique et Science des Données",
        fontsize = 18,
        color = ACCUEIL_DORE
    )

    Makie.Label(
        fig[7, 1:3],
        "Université Grenoble Alpes | Logiciels spécialisés",
        fontsize = 16,
        color = :white
    )

    rowgap!(fig.layout, 25)
    colgap!(fig.layout, 30)

    return fig

end

#%% code id=c1dba6
function ouvrir_jeu!(fig, jeu)

    nettoyer_interface!(fig)

    # ROULETTE

    if jeu == :roulette

        fig.scene.backgroundcolor[] = Makie.to_color(ACCUEIL_FOND)

        table_roulette!(fig, 0.0)

    # CRAPS

    elseif jeu == :craps

        fig.scene.backgroundcolor[] = Makie.to_color(:white)

        craps_app(fig)

    # YAMS

    elseif jeu == :yams

        fig.scene.backgroundcolor[] = Makie.to_color(:white)

        lancer_interface_yams(100.0, fig)

    end

    # BOUTON DE RETOUR

    derniere_ligne = size(fig.layout)[1] + 1

    btn_retour = Makie.Button(
        fig[derniere_ligne, 1:2],
        label = "← RETOUR À L'ACCUEIL",
        buttoncolor = ACCUEIL_DORE,
        labelcolor = :black,
        fontsize = 20,
        width = 300,
        height = 50
    )

    on(btn_retour.clicks) do _
        menu_casino!(fig)
    end

    return fig

end

#%% code id=81a60e
function accueil_casino()

    fig = Figure(
        size = (1400, 1300),
        backgroundcolor = ACCUEIL_FOND,
        figure_padding = 30
    )

    menu_casino!(fig)

    return fig
end

#%% code id=493c3b
WGLMakie.activate!()

fig_casino = accueil_casino()

display(fig_casino)

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = 5b2c2afe-4bbf-40a0-a54e-9699071a2b7c
#   format = 2
# ╚═╡
