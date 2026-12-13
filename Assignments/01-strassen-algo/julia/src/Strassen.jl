module Strassen

export strassen

function _mul_naive!(Z::AbstractMatrix, X::AbstractMatrix, Y::AbstractMatrix)
    m, k = size(X)
    p = size(Y, 2)
    fill!(Z, zero(eltype(Z)))
    @inbounds for jx ∈ 1:p
        for kx ∈ 1:k
            ykj = Y[kx, jx]
            for ix ∈ 1:m
                Z[ix, jx] += X[ix, kx] * ykj
            end
        end
    end
    Z
end

function _add!(out::AbstractMatrix, A::AbstractMatrix, B::AbstractMatrix)
    @inbounds for jx ∈ axes(out, 2), ix in axes(out, 1)
        out[ix, jx] = A[ix, jx] + B[ix, jx]
    end
    out
end

function _sub!(out::AbstractMatrix, A::AbstractMatrix, B::AbstractMatrix)
    @inbounds for jx ∈ axes(out, 2), ix in axes(out, 1)
        out[ix, jx] = A[ix, jx] - B[ix, jx]
    end
    out
end

function _add_to!(out::AbstractMatrix, P::AbstractMatrix)
    @inbounds for jx ∈ axes(out, 2), ix in axes(out, 1)
        out[ix, jx] += P[ix, jx]
    end
    out
end

function _sub_from!(out::AbstractMatrix, P::AbstractMatrix)
    @inbounds for jx ∈ axes(out, 2), ix in axes(out, 1)
        out[ix, jx] -= P[ix, jx]
    end
    out
end

function _neg_to!(out::AbstractMatrix, P::AbstractMatrix)
    @inbounds for jx ∈ axes(out, 2), ix in axes(out, 1)
        out[ix, jx] = -P[ix, jx]
    end
    out
end

function _build_workspace(::Type{T}, n::Int, cutoff::Int) where {T}
    ws = NTuple{3,Matrix{T}}[]
    sz = n
    while sz > cutoff
        h = sz ÷ 2
        push!(ws, (Matrix{T}(undef, h, h), Matrix{T}(undef, h, h), Matrix{T}(undef, h, h)))
        sz = h
    end
    ws
end

function _strassen!(
    Z::AbstractMatrix{T},
    X::AbstractMatrix{T},
    Y::AbstractMatrix{T},
    cutoff::Int,
    ws::Vector{NTuple{3,Matrix{T}}},
    lvl::Int,
) where {T}
    n = size(X, 1)
    if n ≤ cutoff
        return _mul_naive!(Z, X, Y)
    end

    h = n ÷ 2
    r1, r2 = 1:h, (h+1):n

    A = @view X[r1, r1]
    B = @view X[r1, r2]
    C = @view X[r2, r1]
    D = @view X[r2, r2]

    E = @view Y[r1, r1]
    F = @view Y[r1, r2]
    G = @view Y[r2, r1]
    H = @view Y[r2, r2]

    C11 = @view Z[r1, r1]
    C12 = @view Z[r1, r2]
    C21 = @view Z[r2, r1]
    C22 = @view Z[r2, r2]

    S1, S2, P = ws[lvl]
    next_lvl = lvl + 1

    # P₁ = A × (F - H)  -> C12 = P₁, C22 = P₁
    _sub!(S2, F, H)
    _strassen!(P, A, S2, cutoff, ws, next_lvl)
    copyto!(C12, P)
    copyto!(C22, P)

    # P₂ = (A + B) × H  -> C11 = -P₂, C12 += P₂
    _add!(S1, A, B)
    _strassen!(P, S1, H, cutoff, ws, next_lvl)
    _neg_to!(C11, P)
    _add_to!(C12, P)

    # P₃ = (C + D) × E  -> C21 = P₃, C22 -= P₃
    _add!(S1, C, D)
    _strassen!(P, S1, E, cutoff, ws, next_lvl)
    copyto!(C21, P)
    _sub_from!(C22, P)

    # P₄ = D × (G - E)  -> C11 += P₄, C21 += P₄
    _sub!(S2, G, E)
    _strassen!(P, D, S2, cutoff, ws, next_lvl)
    _add_to!(C11, P)
    _add_to!(C21, P)

    # P₅ = (A + D) × (E + H) -> C11 += P₅, C22 += P₅
    _add!(S1, A, D)
    _add!(S2, E, H)
    _strassen!(P, S1, S2, cutoff, ws, next_lvl)
    _add_to!(C11, P)
    _add_to!(C22, P)

    # P₆ = (B - D) × (G + H) -> C11 += P₆
    _sub!(S1, B, D)
    _add!(S2, G, H)
    _strassen!(P, S1, S2, cutoff, ws, next_lvl)
    _add_to!(C11, P)

    # P₇ = (A - C) × (E + F) -> C22 -= P₇
    _sub!(S1, A, C)
    _add!(S2, E, F)
    _strassen!(P, S1, S2, cutoff, ws, next_lvl)
    _sub_from!(C22, P)

    Z
end

function _pad_matrix(::Type{T}, M::AbstractMatrix, n::Int)::Matrix{T} where {T}
    r, c = size(M)
    P = zeros(T, n, n)
    @inbounds for jx ∈ 1:c, ix ∈ 1:r
        P[ix, jx] = M[ix, jx]
    end
    P
end

"""
    strassen(X::AbstractMatrix{<:Number}, Y::AbstractMatrix{<:Number}; cutoff::Int = 32) -> Matrix

Multiply matrices `X` (`m × k`) and `Y` (`k × p`) using Strassen's sub-cubic
`O(n^log₂(7))` algorithm with zero-copy `@view` quadrants, a pre-allocated 3-buffer
per-level workspace, and a column-major naive base case for sizes `≤ cutoff`.
"""
function strassen(
    X::AbstractMatrix{<:Number},
    Y::AbstractMatrix{<:Number};
    cutoff::Int = 32,
)
    cutoff ≥ 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
    m, k = size(X)
    k2, p = size(Y)
    k == k2 || throw(DimensionMismatch("X has size ($m, $k) but Y has size ($k2, $p)"))

    T = promote_type(eltype(X), eltype(Y))
    (m == 0 || k == 0 || p == 0) && return zeros(T, m, p)

    if max(m, k, p) ≤ cutoff
        Z = Matrix{T}(undef, m, p)
        return _mul_naive!(Z, X, Y)
    end

    n = nextpow(2, max(m, k, p))
    Xp = (m == n && k == n && X isa Matrix{T}) ? X : _pad_matrix(T, X, n)
    Yp = (k == n && p == n && Y isa Matrix{T}) ? Y : _pad_matrix(T, Y, n)
    Zp = Matrix{T}(undef, n, n)

    ws = _build_workspace(T, n, cutoff)
    _strassen!(Zp, Xp, Yp, cutoff, ws, 1)

    (m == n && p == n) ? Zp : Zp[1:m, 1:p]
end

end # module
