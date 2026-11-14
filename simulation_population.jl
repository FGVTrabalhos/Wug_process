using Distributions
using Plots

function grafico(m, n_geracao, pop)
    populacao = pop
    historico_tamanho = [populacao]

    # Itera o número de gerações
    for _ in 1:n_geracao

        # Simula uma nova geração
        populacao = rand(Poisson(populacao * m))
        push!(historico_tamanho, populacao)

        # Finzaliza se a população ser extinta
        if populacao == 0
            break
        end
    end

    plot(range(0, length(historico_tamanho)-1), historico_tamanho)
end

function simulation(num_testes)
    
    p = [0.2, 0.5, 0.3]
    dist_filhos = Categorical(p)

    extinto = 0

    for _ in 1:num_testes
        populacao = 1

        # Itera o número de gerações
        for _ in 1:100
            nova_populacao = 0

            # Determina o número de filhos para cada pessoa
            for _ in 1:populacao
                filhos = rand(dist_filhos) - 1
                nova_populacao += filhos
            end

            populacao = nova_populacao

            # Finzaliza se a população ser extinta
            if populacao == 0
                extinto += 1
                break
            end

        end

    end

    return extinto
end

"""
function simular(m, n_geracao, pop)
    populacao = pop
    historico_tamanho = zeros(n_geracao)

    # Itera o número de gerações
    for geracao in 1:n_geracao

        # Poisson
        dist = Poisson(populacao * m)

        # Simula uma nova geração
        populacao = rand(dist)
        historico_tamanho[geracao] = populacao

        # Finzaliza se a população ser extinta
        if populacao == 0
            print(geracao)
            return historico_tamanho
        end
    end

    return historico_tamanho
end
"""

"""
function simular(m, n_geracao)
    # Distribuição
    dist = Poisson(m)

    populacao = 1
    historico_tamanho = zeros(n_geracao)

    # Itera o número de gerações
    for geracao in 1:n_geracao
        nova_populacao = 0

        # Determina o número de filhos para cada pessoa
        for _ in 1:populacao
            filhos = rand(dist)
            nova_populacao += filhos
        end

        populacao = nova_populacao
        historico_tamanho[geracao] = populacao

        # Finzaliza se a população ser extinta
        if populacao == 0
            return historico_tamanho
        end
    end

    return historico_tamanho
end
"""