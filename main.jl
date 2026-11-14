using Distributions
using Random

"""
    simular(X::DiscreteUnivariateDistribution, n_geracao::Integer, Z₀::Integer; rng=Random.default_rng())

Simula um processo de ramificação de Galton-Watson por até `n_geracao` gerações.
"""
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


function main()
    percent = 0
    size_of = 10000
    for i in simulate_n(DiscreteNonParametric([0, 1, 2], [0.2, 0.5, 0.3]), 100, 1, size_of)
        percent += i[end] == 0 ? 1 : 0
    end
    println(percent / size_of)

end

main()