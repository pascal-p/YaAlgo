using Test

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
    include(joinpath(@__DIR__, "..", "julia_orig", "karatsuba-int-mult.jl"))
else
    include(joinpath(@__DIR__, "..", "julia", "src", "Karatsuba.jl"))
    using .Karatsuba: karatsuba
end

@testset "Karatsuba ($TARGET)" begin
    @testset "Minimum tests" begin
        @test karatsuba(1, 0) == 0
        @test karatsuba(9, 2) == 18
        @test karatsuba(2, 9) == 18

        @test karatsuba(21, 32) == 672
        @test karatsuba(32, 21) == 672

        @test karatsuba(1234, 5678) == 7006652
        @test karatsuba(5678, 1234) == 7006652
        @test karatsuba(0, 12345678) == 0

        #! format: off
        for (pair, exp) in [
            ((1233, 54637), 67367421),
            ((12334, 564637), 6964232758),
            ((10304, 560037), 5770621248),
            ((1099, 5637), 6195063),
            ((560037, 10304), 5770621248),
            (
                (99999999999999999, 8888888888888888888888888),
                888888888888888879999999911111111111111112,
            ),
        ]
            @test karatsuba(pair...) == exp
        end
        #! format: on

        @test karatsuba(
            3141592653589793238462643383279502884197169399375105820974944592,
            2718281828459045235360287471352662497757247093699959574966967627,
        ) ==
              8539734222673567065463550869546574495034888535765114961879601127067743044893204848617875072216249073013374895871952806582723184
    end

    @testset "Fixed-width integer overflow" begin
        @test karatsuba(Int8(100), Int8(100)) == 10_000
        @test karatsuba(10^10, 10^10) == big(10)^20
        @test karatsuba(typemax(Int64), typemax(Int64)) == big(typemax(Int64))^2
        @test karatsuba(Int128(10)^20, Int128(10)^20) == big(10)^40
    end

    @testset "Unsigned integers" begin
        @test karatsuba(UInt64(9001), UInt64(1009)) == 9_082_009
        @test karatsuba(UInt64(1234), UInt64(5678)) == 7_006_652
        @test karatsuba(typemax(UInt64), typemax(UInt64)) == big(typemax(UInt64))^2
    end

    @testset "Negative integers and signs" begin
        @test karatsuba(-1234, 5678) == -7_006_652
        @test karatsuba(1234, -5678) == -7_006_652
        @test karatsuba(-1234, -5678) == 7_006_652
        @test karatsuba(-10^10, -10^10) == big(10)^20
        @test karatsuba(-10^10, 10^10) == -big(10)^20
        @test karatsuba(typemin(Int64), typemin(Int64)) == big(typemin(Int64))^2
    end

    if TARGET == :modern
        @testset "Modern API: digit vectors, strings, cutoff & validation" begin
            # Little-endian Vector{UInt8}: 1234 * 5678 = 7006652
            @test karatsuba(UInt8[4, 3, 2, 1], UInt8[8, 7, 6, 5]) ==
                  UInt8[2, 5, 6, 6, 0, 0, 7]
            @test karatsuba(UInt8[], UInt8[1, 2, 3]) == UInt8[0]
            @test karatsuba(UInt8[0, 0, 0], UInt8[9, 9]) == UInt8[0]
            @test karatsuba(UInt8[4, 3, 2, 1, 0, 0], UInt8[8, 7, 6, 5, 0]) ==
                  UInt8[2, 5, 6, 6, 0, 0, 7]

            # Pure single-digit recursion (cutoff = 1)
            @test karatsuba(1234, 5678; cutoff = 1) == 7_006_652
            @test karatsuba(999, 999; cutoff = 1) == 998_001
            @test karatsuba(10^10, 10^10; cutoff = 1) == big(10)^20
            @test karatsuba(UInt8[9, 9, 9], UInt8[9, 9, 9]; cutoff = 1) ==
                  UInt8[1, 0, 0, 8, 9, 9]

            # Return-type widening (no unnecessary BigInt for Int64 / UInt64)
            @test karatsuba(1234, 5678) isa Int128
            @test karatsuba(UInt64(1234), UInt64(5678)) isa UInt128
            @test karatsuba(Int8(100), Int8(100)) isa Int16

            # String interface (including signs, leading zeros, and 64-digit challenge)
            @test karatsuba("001234", "+5678") == "7006652"
            @test karatsuba("-1234", "5678") == "-7006652"
            @test karatsuba("-1234", "-5678") == "7006652"
            @test karatsuba("-0", "12345") == "0"
            @test karatsuba(
                "3141592653589793238462643383279502884197169399375105820974944592",
                "2718281828459045235360287471352662497757247093699959574966967627",
            ) ==
                  "8539734222673567065463550869546574495034888535765114961879601127067743044893204848617875072216249073013374895871952806582723184"
            @test karatsuba(
                "3141592653589793238462643383279502884197169399375105820974944592",
                "2718281828459045235360287471352662497757247093699959574966967627";
                cutoff = 1,
            ) ==
                  "8539734222673567065463550869546574495034888535765114961879601127067743044893204848617875072216249073013374895871952806582723184"

            # Input validation
            @test_throws ArgumentError karatsuba(UInt8[10], UInt8[1])
            @test_throws ArgumentError karatsuba(UInt8[1], UInt8[255])
            @test_throws ArgumentError karatsuba(12, 34; cutoff = 0)
            @test_throws ArgumentError karatsuba("", "12")
            @test_throws ArgumentError karatsuba("-", "12")
            @test_throws ArgumentError karatsuba("12a3", "45")
        end
    end
end
