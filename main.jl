using Distributions
using Random
using Plots


# Funções de simulação


function simulate(
    X::DiscreteUnivariateDistribution,
    n_geracao::Integer,
    Z₀::Integer
)
    rng::AbstractRNG = Random.default_rng()
    Zₙ = Int(Z₀)
    historico_tamanho = Int[Zₙ]
    sizehint!(historico_tamanho, n_geracao + 1)

    Zₙ == 0 && return historico_tamanho

    sp = Random.Sampler(rng, X)

    for _ in 1:n_geracao
        Zₙ = sum((rand(rng, sp) for _ in 1:Zₙ); init = 0)
        push!(historico_tamanho, Zₙ)
        Zₙ == 0 && break
    end

    return historico_tamanho
end


function simulate_n(
    X::DiscreteUnivariateDistribution,
    n_geracao::Integer,
    Z₀::Integer,
    size_of::Integer
)
    [simulate(X,n_geracao, Z₀) for _ in 1:size_of]
end


function simulate_opt(
    X::DiscreteUnivariateDistribution,
    n_geracao::Integer,
    Z₀::Integer
)
    rng::AbstractRNG = Random.default_rng()
    Zₙ = Int(Z₀)
    time = 0

    Zₙ == 0 && return (0, 0)

    sp = Random.Sampler(rng, X)

    for _ in 1:n_geracao
        Zₙ = sum((rand(rng, sp) for _ in 1:Zₙ); init = 0)
        time += 1
        Zₙ == 0 && break
    end

    return (time, Zₙ)
end


function simulate_n_opt(
    X::DiscreteUnivariateDistribution,
    n_geracao::Integer,
    Z₀::Integer,
    size_of::Integer
)
    acc = 0
    for _ in 1:size_of
        acc += simulate_opt(X,n_geracao, Z₀)[end] == 0 
    end
    return acc
end


# Função geradora de probabilidades e ρ


function pgf(X::DiscreteUnivariateDistribution)
    function wrap(s::Real)
        s == 0 && return pdf(X, 0)
        s == 1 && return 1.0
        return mgf(X, log(s))        
    end
    return wrap
end


function pgf(X::AbstractMixtureModel{Univariate, Discrete})
    pgfs = [pgf(c) for c in components(X)]
    pesos = probs(X)
    return s::Real -> sum(w * g(s) for (w, g) in zip(pesos, pgfs))
end


function find_ρ(G::Function; tol::Float64 = 1e-12, max_iter::Int = 50000)
    s = 0.0
    for _ in 1:max_iter
        s_next = G(s)
        abs(s_next - s) < tol && return s_next
        s = s_next
    end
    return s
end


# Gráficos


function plotar_trajetorias(
    X::DiscreteUnivariateDistribution,
    n_geracao::Integer = 15,
    Z₀::Integer = 1,
    n_traj::Integer = 50;
    file_name::String = "",
    y_label::String = "Zₙ"
)
    trajetorias = simulate_n(X, n_geracao, Z₀, n_traj)

    plt = plot(
        legend = false,
        background_color = :transparent,
        foreground_color = :mintcream,
        grid = true,
        gridalpha = 0.15,
        xlabel = "Geração (n)",
        ylabel = y_label,
        xlims = (0, n_geracao),
        size = (700, 420),
        dpi = 300
    )

    for traj in trajetorias
        geracoes = 0:(length(traj) - 1)
        extinguiu = (traj[end] == 0)

        plot!(
            plt,
            geracoes,
            traj,
            color = extinguiu ? :salmon : :paleturquoise1,
            alpha = extinguiu ? 0.35 : 0.45,
            linewidth = 2
        )
    end
    if file_name != ""
        savefig(plt, file_name)
    end
    return plt
end


# =======================================================================================================


function wug_population_sim()
    size_of = 100
    X = Binomial(4,0.3)
    Gₓ = pgf(X)
    println( "valor de ρ: $(find_ρ(Gₓ))" )
    println( "Valor computado de ρ: $(simulate_n_opt(X, 15, 1, size_of) / size_of)" )

    plotar_trajetorias(X,15,1,30; file_name = "fancy_wugs.svg", y_label = "wugs chiques")
end


function wug_sick_sim()
    size_of = 1000
    X = NegativeBinomial(0.2,0.2/2.7)
    Gₓ = pgf(X)
    println( "valor de ρ: $(find_ρ(Gₓ))" )
    println( "Valor computado de ρ: $(simulate_n_opt(X, 10, 1, size_of) / size_of)" )
    
    plotar_trajetorias(X,5,1,15; file_name = "Wugs_doentes.svg", y_label = "Wugs doentes")
end


function nice_sim_1()
    size_of = 10000
    X = MixtureModel([Dirac(0), Geometric(2/5) + 1], [0.5, 0.5])
    Gₓ = pgf(X)
    println( "valor de ρ: $(find_ρ(Gₓ))" )
    println( "Valor computado de ρ: $(simulate_n_opt(X, 15, 1, size_of) / size_of)" )
end


function nice_sim_2()
    size_of = 1000
    X = Geometric(1/3)
    Gₓ = pgf(X)
    println( "valor de ρ: $(find_ρ(Gₓ))" )
    println( "Valor computado de ρ: $(simulate_n_opt(X, 15, 1, size_of) / size_of)" )
    nothing
end


function main()
    #wug_sick_sim()
    #wug_sick_sim()
    nice_sim_1()
    nice_sim_2()
    nothing
end


main()
nothing