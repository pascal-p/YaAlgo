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
    include(joinpath(@__DIR__, "..", "julia_orig", "strassen_algo.jl"))
    const strassen_mul = strassen_fn
else
    include(joinpath(@__DIR__, "..", "julia", "src", "Strassen.jl"))
    using .Strassen: strassen
    const strassen_mul = strassen
end

@testset "Strassen performance tests ($TARGET)" begin
    rng = MersenneTwister(42)

    @testset "64×64 matrix mult" begin
        X = rand(rng, -50:50, 64, 64)
        Y = rand(rng, -50:50, 64, 64)
        @test strassen_mul(X, Y) == X * Y
    end

    if TARGET == :modern
        @testset "256×256 matrix mult (modern)" begin
            X = rand(rng, -50:50, 256, 256)
            Y = rand(rng, -50:50, 256, 256)
            @test strassen_mul(X, Y) == X * Y
        end

        @testset "512×512 Float64 matrix mult (modern)" begin
            X = rand(rng, 512, 512)
            Y = rand(rng, 512, 512)
            @test strassen_mul(X, Y) ≈ X * Y
        end
    end
end
