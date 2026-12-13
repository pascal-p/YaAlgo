using Test
using Random

const TARGET = if "--orig" in ARGS
    :orig
elseif "--modern" in ARGS
    :modern
elseif isdir(joinpath(@__DIR__, "..", "julia", "src"))
    :modern
else
    :orig
end

if TARGET == :orig
    include(joinpath(@__DIR__, "..", "julia_orig", "mergesort.jl"))
else
    include(joinpath(@__DIR__, "..", "julia", "src", "MergeSort.jl"))
    using .MergeSort: merge_sort!
end

@testset "MergeSort large stress tests ($TARGET)" begin
    rng = MersenneTwister(42)

    @testset "1_000_000 elements" begin
        sorted_1m = collect(1:1_000_000)
        @test merge_sort!(shuffle(rng, sorted_1m)) == sorted_1m

        xr = rand(rng, -500:500, 1_000_000)
        @test merge_sort!(copy(xr)) == sort(xr)
    end

    @testset "10_000_000 elements" begin
        sorted_10m = collect(1:10_000_000)
        @test merge_sort!(shuffle(rng, sorted_10m)) == sorted_10m
    end
end
