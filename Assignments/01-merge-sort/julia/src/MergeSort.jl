module MergeSort

export merge_sort!, merge_sort

function _insertion_sort!(v::AbstractVector, lo::Int, hi::Int, cmp::F) where {F}
    @inbounds for ix ∈ (lo+1):hi
        x = v[ix]
        jx = ix - 1
        while jx ≥ lo && cmp(x, v[jx])
            v[jx+1] = v[jx]
            jx -= 1
        end
        v[jx+1] = x
    end
    v
end

function _merge!(
    v::AbstractVector,
    buf::AbstractVector,
    lo::Int,
    mid::Int,
    hi::Int,
    cmp::F,
) where {F}
    # Copy only the left half into the scratch buffer; the right half stays in place.
    copyto!(buf, lo, v, lo, mid - lo + 1)

    ix = lo
    jx = mid + 1
    kx = lo
    @inbounds while ix ≤ mid && jx ≤ hi
        if cmp(v[jx], buf[ix])
            v[kx] = v[jx]
            jx += 1
        else
            v[kx] = buf[ix]
            ix += 1
        end
        kx += 1
    end

    if ix ≤ mid
        copyto!(v, kx, buf, ix, mid - ix + 1)
    end
    v
end

function _mergesort!(
    v::AbstractVector,
    buf::AbstractVector,
    lo::Int,
    hi::Int,
    cutoff::Int,
    cmp::F,
) where {F}
    if hi - lo + 1 ≤ cutoff
        return _insertion_sort!(v, lo, hi, cmp)
    end

    mid = lo + ((hi - lo) >>> 1)
    _mergesort!(v, buf, lo, mid, cutoff, cmp)
    _mergesort!(v, buf, mid + 1, hi, cutoff, cmp)

    # Fast path: skip merge when the two halves are already ordered.
    if @inbounds cmp(v[mid+1], v[mid])
        _merge!(v, buf, lo, mid, hi, cmp)
    end
    v
end

@inline function _make_cmp(lt::L, by::B, rev::Bool) where {L,B}
    if by === identity
        return rev ? ((a, b) -> lt(b, a)) : lt
    end
    rev ? ((a, b) -> lt(by(b), by(a))) : ((a, b) -> lt(by(a), by(b)))
end

"""
    merge_sort!(v::AbstractVector; lt = isless, by = identity, rev::Bool = false, cutoff::Int = 16)

Sort `v` in-place using a stable top-down MergeSort backed by a single reusable scratch
buffer (`O(n)` auxiliary space) and an insertion-sort base case for subarrays of length at
most `cutoff`. Returns `v`.
"""
function merge_sort!(
    v::AbstractVector;
    lt = isless,
    by = identity,
    rev::Bool = false,
    cutoff::Int = 16,
)
    cutoff ≥ 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
    length(v) ≤ 1 && return v
    buf = similar(v)
    cmp = _make_cmp(lt, by, rev)
    _mergesort!(v, buf, firstindex(v), lastindex(v), cutoff, cmp)
    v
end

"""
    merge_sort(v::AbstractVector; lt = isless, by = identity, rev::Bool = false, cutoff::Int = 16)

Return a new sorted `Vector` containing the elements of `v` without mutating `v`.
"""
merge_sort(
    v::AbstractVector;
    lt = isless,
    by = identity,
    rev::Bool = false,
    cutoff::Int = 16,
) = merge_sort!(collect(v); lt = lt, by = by, rev = rev, cutoff = cutoff)

end # module
