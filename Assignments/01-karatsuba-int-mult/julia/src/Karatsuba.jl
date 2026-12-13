module Karatsuba

export karatsuba

function _strip_zeros!(v::Vector{UInt8})::Vector{UInt8}
    while length(v) > 1 && @inbounds(v[end]) == 0x00
        pop!(v)
    end
    v
end

function _strip_zeros_view(v::AbstractVector{UInt8})
    n = length(v)
    while n > 1 && @inbounds(v[n]) == 0x00
        n -= 1
    end
    @view v[1:n]
end

function _add_digits(a::AbstractVector{UInt8}, b::AbstractVector{UInt8})::Vector{UInt8}
    na, nb = length(a), length(b)
    n = max(na, nb)
    res = Vector{UInt8}(undef, n + 1)
    carry = 0x00
    @inbounds for ix ∈ 1:n
        va = ix ≤ na ? a[ix] : 0x00
        vb = ix ≤ nb ? b[ix] : 0x00
        total = va + vb + carry
        res[ix] = total % 0x0a  # ≡ 10
        carry = total ÷ 0x0a
    end
    @inbounds res[n+1] = carry
    _strip_zeros!(res)
end

function _sub_digits(a::AbstractVector{UInt8}, b::AbstractVector{UInt8})::Vector{UInt8}
    na, nb = length(a), length(b)
    res = Vector{UInt8}(undef, na)
    borrow = 0
    @inbounds for ix ∈ 1:na
        va = Int(a[ix])
        vb = ix ≤ nb ? Int(b[ix]) : 0
        diff = va - vb - borrow
        if diff < 0
            diff += 10
            borrow = 1
        else
            borrow = 0
        end
        res[ix] = UInt8(diff)
    end
    _strip_zeros!(res)
end

function _add_at_offset!(
    base::Vector{UInt8},
    addend::AbstractVector{UInt8},
    offset::Int,
)::Vector{UInt8}
    na = length(addend)
    na == 0 && return base
    needed = offset + na
    if length(base) < needed
        old_len = length(base)
        resize!(base, needed)
        @inbounds base[(old_len+1):needed] .= 0x00
    end
    carry = 0x00
    @inbounds for ix ∈ 1:na
        jx = offset + ix
        t = base[jx] + addend[ix] + carry
        base[jx] = t % 0x0a
        carry = t ÷ 0x0a
    end
    jx = needed + 1
    while carry > 0x00
        if jx > length(base)
            push!(base, carry)
            break
        end
        @inbounds begin
            t = base[jx] + carry
            base[jx] = t % 0x0a
            carry = t ÷ 0x0a
        end
        jx += 1
    end
    base
end

function _grade_school_mul(
    x::AbstractVector{UInt8},
    y::AbstractVector{UInt8},
)::Vector{UInt8}
    nx, ny = length(x), length(y)
    prod = zeros(UInt8, nx + ny)
    @inbounds for ix ∈ 1:nx
        xi = x[ix]
        carry = 0x00
        for jx ∈ 1:ny
            idx = ix + jx - 1
            t = prod[idx] + xi * y[jx] + carry
            prod[idx] = t % 0x0a
            carry = t ÷ 0x0a
        end
        prod[ix+ny] += carry
    end
    _strip_zeros!(prod)
end

function _karatsuba(
    x::AbstractVector{UInt8},
    y::AbstractVector{UInt8},
    cutoff::Int,
)::Vector{UInt8}
    nx, ny = length(x), length(y)
    (nx == 0 || ny == 0) && return UInt8[0x00]
    ((nx == 1 && @inbounds(x[1]) == 0x00) || (ny == 1 && @inbounds(y[1]) == 0x00)) &&
        return UInt8[0x00]

    if nx ≤ cutoff || ny ≤ cutoff
        return _grade_school_mul(x, y)
    end

    m = max(nx, ny) ÷ 2
    mx = min(m, nx)
    my = min(m, ny)
    x_low = _strip_zeros_view(@view x[1:mx])
    x_high = _strip_zeros_view(@view x[(mx+1):nx])
    y_low = _strip_zeros_view(@view y[1:my])
    y_high = _strip_zeros_view(@view y[(my+1):ny])

    q = _karatsuba(x_high, y_high, cutoff) # a * c
    r = _karatsuba(x_low, y_low, cutoff)   # b * d

    a_plus_b = _add_digits(x_high, x_low)
    c_plus_d = _add_digits(y_high, y_low)
    p = _karatsuba(a_plus_b, c_plus_d, cutoff) # (a + b) * (c + d)

    # cross = p - q - r = a * d + b * c
    cross = _sub_digits(_sub_digits(p, q), r)

    # Result = q * 10^(2m) + cross * 10^m + r
    res = zeros(UInt8, max(length(r), length(q) + 2m + 1))
    @inbounds res[1:length(r)] .= r
    _add_at_offset!(res, cross, m)
    _add_at_offset!(res, q, 2m)
    _strip_zeros!(res)
end

function _digits_to_int(::Type{T}, d::AbstractVector{UInt8})::T where {T<:Integer}
    acc = zero(T)
    base = T(10)
    @inbounds for ix ∈ lastindex(d):-1:firstindex(d)
        acc = acc * base + T(d[ix])
    end
    acc
end

function _parse_signed_digits(s::AbstractString)::Tuple{Bool,Vector{UInt8}}
    isempty(s) && throw(ArgumentError("Input string must not be empty"))
    neg = false
    start_ix = firstindex(s)
    first_char = s[start_ix]
    if first_char == '-'
        neg = true
        start_ix = nextind(s, start_ix)
    elseif first_char == '+'
        start_ix = nextind(s, start_ix)
    end
    start_ix > lastindex(s) &&
        throw(ArgumentError("Input string has no digits: $(repr(s))"))

    # Count ASCII digits first and fill little-endian
    len = ncodeunits(s) - start_ix + 1
    d = Vector{UInt8}(undef, len)
    pos = len
    for ch ∈ SubString(s, start_ix)
        ('0' ≤ ch ≤ '9') || throw(ArgumentError("Invalid digit $(repr(ch)) in $(repr(s))"))
        @inbounds d[pos] = UInt8(ch - '0')
        pos -= 1
    end
    (neg, _strip_zeros!(d))
end

function _digits_to_string(d::AbstractVector{UInt8}, neg::Bool)::String
    is_zero = length(d) == 1 && @inbounds(d[1]) == 0x00
    n = length(d)
    buf = Vector{UInt8}(undef, n + (neg && !is_zero ? 1 : 0))
    offset = 0
    if neg && !is_zero
        @inbounds buf[1] = UInt8('-')
        offset = 1
    end
    @inbounds for ix ∈ 1:n
        buf[offset+ix] = UInt8('0') + d[n-ix+1]
    end
    String(buf)
end

"""
    karatsuba(x::AbstractVector{UInt8}, y::AbstractVector{UInt8}; cutoff::Int = 16) -> Vector{UInt8}

Multiply two non-negative base-10 integers represented as little-endian digit vectors
(`x[1]` is the least significant digit, each entry in `0x00:0x09`) using Karatsuba's
divide-and-conquer algorithm. Falls back to single-digit grade-school multiplication
when either operand has at most `cutoff` digits.
"""
function karatsuba(
    x::AbstractVector{UInt8},
    y::AbstractVector{UInt8};
    cutoff::Int = 16,
)::Vector{UInt8}
    cutoff >= 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
    all(d -> d <= 0x09, x) || throw(ArgumentError("Digits of x must be in 0x00:0x09"))
    all(d -> d <= 0x09, y) || throw(ArgumentError("Digits of y must be in 0x00:0x09"))
    _karatsuba(_strip_zeros_view(x), _strip_zeros_view(y), cutoff)
end

"""
    karatsuba(x::Integer, y::Integer; cutoff::Int = 16)

Multiply two integers using Karatsuba's algorithm. Widens inputs once via
`widen(promote_type(typeof(x), typeof(y)))` to prevent fixed-width overflow without
unnecessary `BigInt` allocations.
"""
function karatsuba(x::Integer, y::Integer; cutoff::Int = 16)
    cutoff >= 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
    neg = (x < 0) ⊻ (y < 0)
    W = widen(promote_type(typeof(x), typeof(y)))
    if W === Bool
        return x & y
    elseif W <: Unsigned && neg
        W = BigInt
    end
    xd = digits(UInt8, abs(W(x)); base = 10)
    yd = digits(UInt8, abs(W(y)); base = 10)
    prod_digits = _karatsuba(xd, yd, cutoff)
    res = _digits_to_int(W, prod_digits)
    neg ? -res : res
end

"""
    karatsuba(x::AbstractString, y::AbstractString; cutoff::Int = 16) -> String

Multiply two base-10 integer strings (with optional leading `+` or `-`) using Karatsuba's
algorithm and return the normalized decimal string product.
"""
function karatsuba(x::AbstractString, y::AbstractString; cutoff::Int = 16)::String
    cutoff ≥ 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
    neg_x, xd = _parse_signed_digits(x)
    neg_y, yd = _parse_signed_digits(y)
    prod_digits = _karatsuba(xd, yd, cutoff)
    _digits_to_string(prod_digits, neg_x ⊻ neg_y)
end

end # module
