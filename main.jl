using Distributions
using Random

function simulate(
    X::DiscreteUnivariateDistribution,
    n_geracao::Integer,
    Z₀::Integer;
    rng::AbstractRNG = Random.default_rng(),
)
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
    Z₀::Integer;
    rng::AbstractRNG = Random.default_rng(),
)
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
    [simulate_opt(X,n_geracao, Z₀) for _ in 1:size_of]
end



function main()
    percent = 0
    size_of = 10000
    for i in simulate_n_opt(Geometric(1/3) , 15, 1, size_of)
        percent += i[end] == 0 ? 1 : 0
    end
    println(percent / size_of)

end

main()


# simulate_n(MixtureModel([Dirac(0), Geometric(2/5) + 1], [0.5, 0.5]), 50, 1, size_of) <- 56