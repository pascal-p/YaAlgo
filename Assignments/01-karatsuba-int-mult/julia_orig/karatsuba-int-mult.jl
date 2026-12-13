const TInteger = Tuple{Integer,Integer}

"""
   karatsuba(x, y)

   Principle (B = base),
   x = x₁ × Bᵐ + x₀
   y = y₁ × Bᵐ + y₀

   x×y = (x₁ × Bᵐ + x₀) × (y₁ × Bᵐ + y₀)
       = z₂ × B²ᵐ + z₁ × Bᵐ + z₀

   where: z₂ = x₁ × y₁
          z₀ = x₀ × y₀
          z₁ = x₁ × y₀ + x₀ × y₁ = (x₁ + x₀) × (y₁ + y₀) - z₂ - z₀ (or = (x₀ - x₁) × (y₁ - y₀) +  z₂ + z₀)

  ref. https://en.wikipedia.org/wiki/Karatsuba_algorithm

  the issue with (x₁ + x₀) × (y₁ + y₀) - z₂ - z₀ is that it can result in an overflow => result in  Bᵐ ≤ result ≤ 2×Bᵐ,
  whereas with (x₀ - x₁) × (y₁ - y₀) +  z₂ + z₀ the result is in -Bᵐ < result < Bᵐ

"""
function karatsuba(x::Integer, y::Integer)::Integer
    neg = (x < 0) ⊻ (y < 0)
    W = widen(promote_type(typeof(x), typeof(y)))
    if W <: Unsigned && neg
        W = BigInt
    end
    res = _karatsuba(abs(W(x)), abs(W(y)))
    neg ? -res : res
end

function _karatsuba(x::Integer, y::Integer)::Integer
    (x < 10 || y < 10) && return x * y
    ((x₁, x₀), (y₁, y₀), m) = split(x, y)

    z₀ = _karatsuba(x₀, y₀)
    z₂ = _karatsuba(x₁, y₁)

    # Unsigned-safe equivalent of: _karatsuba(x₀ - x₁, y₁ - y₀) + z₂ + z₀
    dx = x₀ ≥ x₁ ? x₀ - x₁ : x₁ - x₀
    dy = y₁ ≥ y₀ ? y₁ - y₀ : y₀ - y₁
    p = _karatsuba(dx, dy)
    z₁ = (x₀ ≥ x₁) == (y₁ ≥ y₀) ? z₂ + z₀ + p : z₂ + z₀ - p

    b₂, b₁ = power10(2m), power10(m)
    z₂ * b₂ + z₁ * b₁ + z₀
end

function split(x::Integer, y::Integer)::Tuple{TInteger,TInteger,Integer}
    n = max(length(string(x)), length(string(y)))
    m = ceil(Integer, n / 2)

    b = convert(Integer, power10(m))

    x₁, x₀ = divrem(x, b)  # x ÷ b, x % b
    y₁, y₀ = divrem(y, b)  # y ÷ b, y % b

    ((x₁, x₀), (y₁, y₀), m)
end

function power10(m::Integer)::Integer
    m ≤ 18 && return 10^m
    m ≤ 38 && return Int128(10)^m

    string("1", string("0" ^ m)) |> s -> parse(BigInt, s)
end
