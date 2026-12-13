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
    using .MergeSort: merge_sort!, merge_sort
end

struct KeyedItem
    key::Int
    id::Int
end
Base.isless(a::KeyedItem, b::KeyedItem) = isless(a.key, b.key)
Base.:(<=)(a::KeyedItem, b::KeyedItem) = a.key <= b.key

@testset "MergeSort ($TARGET)" begin
    @testset "Basics & edge cases" begin
        empty_v = Int[]
        res_empty = merge_sort!(empty_v)
        @test res_empty === empty_v
        @test empty_v == Int[]

        single_v = [10]
        res_single = merge_sort!(single_v)
        @test res_single === single_v
        @test single_v == [10]

        @test merge_sort!(["b", "a"]) == ["a", "b"]
        @test merge_sort!(["foo", "bar", "titi", "tata", "tutu"]) ==
              ["bar", "foo", "tata", "titi", "tutu"]

        # Already sorted, reverse sorted, all equal
        @test merge_sort!([1, 2, 3, 4, 5]) == [1, 2, 3, 4, 5]
        @test merge_sort!([5, 4, 3, 2, 1]) == [1, 2, 3, 4, 5]
        @test merge_sort!([7, 7, 7, 7, 7]) == [7, 7, 7, 7, 7]
    end

    @testset "In-place mutation contract (!)" begin
        x = [3, 1, 4, 1, 5, 9, 2, 6]
        res = merge_sort!(x)
        @test res === x
        @test x == [1, 1, 2, 3, 4, 5, 6, 9]

        s = ["foo", "bar", "titi", "tata", "tutu"]
        res_s = merge_sort!(s)
        @test res_s === s
        @test s == ["bar", "foo", "tata", "titi", "tutu"]
    end

    @testset "Stability on ties" begin
        items = [
            KeyedItem(2, 1),
            KeyedItem(1, 2),
            KeyedItem(2, 3),
            KeyedItem(1, 4),
            KeyedItem(2, 5),
            KeyedItem(3, 6),
            KeyedItem(1, 7),
        ]
        merge_sort!(items)
        @test [it.key for it in items] == [1, 1, 1, 2, 2, 2, 3]
        @test [it.id for it in items] == [2, 4, 7, 1, 3, 5, 6]
    end

    @testset "Small samples without repetition" begin
        x, sorted_x = [-3, 5, 2, -2], [-3, -2, 2, 5]
        @test merge_sort!(x) == sorted_x

        x, sorted_x = [-3, 4, -5, 8, -1, 7, 2, 5, -6, 0], [-6, -5, -3, -1, 0, 2, 4, 5, 7, 8]
        @test merge_sort!(x) == sorted_x

        x = [35, 33, 10, 45, 30, 49, 48, 34, 12, 5, 14, 43, 16, 24, 31]
        sorted_x = [5, 10, 12, 14, 16, 24, 30, 31, 33, 34, 35, 43, 45, 48, 49]
        @test merge_sort!(x) == sorted_x
    end

    @testset "Small samples with repeated elements" begin
        x = [35, 33, 10, 45, 30, 35, 49, 25, 48, 34, 12, 12, 5, 14, 43, 12, 16, 24, 16, 31]
        sorted_x =
            [5, 10, 12, 12, 12, 14, 16, 16, 24, 25, 30, 31, 33, 34, 35, 35, 43, 45, 48, 49]
        @test merge_sort!(x) == sorted_x

        @test merge_sort!([2, 1, 2, 1, 4, 1, 3, 3]) == [1, 1, 1, 2, 2, 3, 3, 4]
        @test merge_sort!([2, 1, 2, 1, 4, 1, 3, 3, 2]) == [1, 1, 1, 2, 2, 2, 3, 3, 4]

        x30 = [
            2,
            1,
            2,
            1,
            2,
            1,
            2,
            1,
            3,
            3,
            3,
            1,
            2,
            3,
            4,
            4,
            4,
            5,
            6,
            7,
            9,
            9,
            9,
            9,
            9,
            1,
            2,
            3,
            4,
            6,
        ]
        @test merge_sort!(copy(x30)) == sort(x30)
    end

    @testset "Random samples (1_000 to 100_000)" begin
        rng = MersenneTwister(42)

        x = rand(rng, -50:50, 1_000)
        @test merge_sort!(copy(x)) == sort(x)

        sorted_10k = collect(1:10_000)
        @test merge_sort!(shuffle(rng, sorted_10k)) == sorted_10k

        sorted_100k = collect(1:100_000)
        for _ = 1:3
            @test merge_sort!(shuffle(rng, sorted_100k)) == sorted_100k
        end

        for _ = 1:3
            xr = rand(rng, -500:500, 100_000)
            @test merge_sort!(copy(xr)) == sort(xr)
        end
    end

    if TARGET == :modern
        @testset "Modern API: non-mutating, views, kwargs, cutoff & validation" begin
            # Non-mutating merge_sort (no aliasing, works on immutable ranges)
            orig = [4, 2, 5, 1, 3]
            sorted = merge_sort(orig)
            @test sorted == [1, 2, 3, 4, 5]
            @test orig == [4, 2, 5, 1, 3]
            @test sorted !== orig
            @test merge_sort(5:-1:1) == [1, 2, 3, 4, 5]

            # In-place sorting on a @view slice
            arr = [100, 5, 2, 4, 1, 3, 200]
            sub = @view arr[2:6]
            @test merge_sort!(sub) === sub
            @test arr == [100, 1, 2, 3, 4, 5, 200]

            # Custom by, lt, and rev (preserving stability on ties)
            @test merge_sort([3, 1, 4, 1, 5]; rev = true) == [5, 4, 3, 1, 1]
            @test merge_sort(["pear", "fig", "apple", "kiwi"]; by = length) ==
                  ["fig", "pear", "kiwi", "apple"]
            @test merge_sort([3, 1, 4, 2]; lt = >) == [4, 3, 2, 1]

            items = [
                KeyedItem(2, 1),
                KeyedItem(1, 2),
                KeyedItem(2, 3),
                KeyedItem(3, 4),
                KeyedItem(1, 5),
            ]
            rev_sorted = merge_sort(items; rev = true)
            @test [it.key for it in rev_sorted] == [3, 2, 2, 1, 1]
            @test [it.id for it in rev_sorted] == [4, 1, 3, 2, 5]

            # Pure MergeSort without insertion-sort cutoff (cutoff = 1)
            @test merge_sort([9, 3, 7, 1, 5, 2, 8, 4, 6]; cutoff = 1) == collect(1:9)

            # Input validation
            @test_throws ArgumentError merge_sort!([3, 1, 2]; cutoff = 0)
            @test_throws ArgumentError merge_sort([3, 1, 2]; cutoff = -4)
        end
    end
end
