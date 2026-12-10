# Run with julia --project=. --threads=auto benchmark/frontdoor_listing.jl
using CausalInference, Graphs, Statistics

function benchmark_frontdoor_listing(n; repeats=7)
    graph = SimpleDiGraph(n)
    for vertex in 1:(n - 1)
        add_edge!(graph, vertex, vertex + 1)
    end
    exposure, outcome = Set([1]), Set([n])
    required, eligible = Set{Int}(), Set(2:(n - 1))
    original() = collect(CausalInference.ConstraintIterator(
        graph, exposure, outcome, required, eligible,
        CausalInference.find_frontdoor_adjustment))
    optimised() = collect(list_frontdoor_adjustment(
        graph, exposure, outcome, required, eligible))
    @assert Set(original()) == Set(optimised())
    for (name, enumerate) in [("original", original), ("optimised", optimised)]
        enumerate()
        samples = [@timed(enumerate()) for _ in 1:repeats]
        println((n=n, implementation=name, sets=length(samples[1].value),
            seconds=median(sample.time for sample in samples),
            bytes=median(sample.bytes for sample in samples)))
    end
end

for n in (8, 12)
    benchmark_frontdoor_listing(n)
end
