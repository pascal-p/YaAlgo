# Course 1 — Week 1: Introduction, Asymptotic Analysis, MergeSort & Karatsuba Multiplication — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Represent non-negative integers as little-endian base-10 `Vector{UInt8}` (`digits[1]` is $10^0$).
  - Separate **public entry points** (which validate inputs once and dispatch on `AbstractVector{UInt8}`, `Integer`, and `AbstractString`) from a **private recursive kernel** `_karatsuba`.
  - Use type-stable `@view` splits (`@view x[1:mx]`, `@view x[(mx+1):nx]`) to avoid allocations and `SubArray`/`Vector` union splits.
  - Strictly multiply single digits (`UInt8 * UInt8`) in `_grade_school_mul` below a configurable `cutoff::Int = 16` (with `cutoff = 1` exercising pure single-digit recursion).
  - For `Integer` inputs, widen once via `W = widen(promote_type(typeof(x), typeof(y)))` to avoid overflow and `abs(typemin(Int64))` traps without unnecessary `BigInt` allocations.
- **Reference Implementation** *(see full wired-up source in [`Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl`](../../Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl))*:
```julia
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
        res[ix] = total % 0x0a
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

    (nx ≤ cutoff || ny ≤ cutoff) && return _grade_school_mul(x, y)

    m = max(nx, ny) ÷ 2
    mx, my = min(m, nx), min(m, ny)
    x_low = _strip_zeros_view(@view x[1:mx])
    x_high = _strip_zeros_view(@view x[(mx+1):nx])
    y_low = _strip_zeros_view(@view y[1:my])
    y_high = _strip_zeros_view(@view y[(my+1):ny])

    q = _karatsuba(x_high, y_high, cutoff) # a * c
    r = _karatsuba(x_low, y_low, cutoff)   # b * d
    p = _karatsuba(_add_digits(x_high, x_low), _add_digits(y_high, y_low), cutoff)

    cross = _sub_digits(_sub_digits(p, q), r)
    res = zeros(UInt8, max(length(r), length(q) + 2m + 1))
    @inbounds res[1:length(r)] .= r
    _add_at_offset!(res, cross, m)
    _add_at_offset!(res, q, 2m)
    _strip_zeros!(res)
end

# Public entry points validate once and delegate to `_karatsuba`:
# - karatsuba(x::AbstractVector{UInt8}, y::AbstractVector{UInt8}; cutoff::Int = 16)
# - karatsuba(x::Integer, y::Integer; cutoff::Int = 16)          # widens via Base.widen
# - karatsuba(x::AbstractString, y::AbstractString; cutoff::Int = 16)

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Zero external crates; implement a lightweight `BigInt` backed by `Vec<u8>` (little-endian base-10 digits) or `Vec<u32>` (base-$`10^9`$ for performance).
  - Recursion termination threshold: when `max(len_x, len_y) <= 16`, fall back to quadratic grade-school multiplication to minimize heap allocations.
  - Implement parsing from `&str` and `Display` for formatting.
- **Reference Rust Implementation**:
```rust
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BigNum {
    pub digits: Vec<u8>, // little-endian base-10 digits (digits[0] is least significant)
}

impl BigNum {
    pub fn from_str(s: &str) -> Self {
        let digits: Vec<u8> = s
            .trim()
            .chars()
            .rev()
            .filter_map(|c| c.to_digit(10).map(|d| d as u8))
            .collect();
        let mut b = Self { digits };
        b.normalize();
        b
    }

    pub fn to_string(&self) -> String {
        if self.digits.is_empty() {
            return "0".to_string();
        }
        self.digits.iter().rev().map(|d| (b'0' + d) as char).collect()
    }

    fn normalize(&mut self) {
        while self.digits.len() > 1 && *self.digits.last().unwrap() == 0 {
            self.digits.pop();
        }
        if self.digits.is_empty() {
            self.digits.push(0);
        }
    }

    pub fn add(&self, other: &Self) -> Self {
        let n = self.digits.len().max(other.digits.len());
        let mut res = Vec::with_capacity(n + 1);
        let mut carry = 0u8;
        for i in 0..n {
            let a = *self.digits.get(i).unwrap_or(&0);
            let b = *other.digits.get(i).unwrap_or(&0);
            let sum = a + b + carry;
            res.push(sum % 10);
            carry = sum / 10;
        }
        if carry > 0 {
            res.push(carry);
        }
        Self { digits: res }
    }

    pub fn sub(&self, other: &Self) -> Self {
        let mut res = Vec::with_capacity(self.digits.len());
        let mut borrow = 0i16;
        for i in 0..self.digits.len() {
            let a = self.digits[i] as i16;
            let b = *other.digits.get(i).unwrap_or(&0) as i16;
            let diff = a - b - borrow;
            if diff < 0 {
                res.push((diff + 10) as u8);
                borrow = 1;
            } else {
                res.push(diff as u8);
                borrow = 0;
            }
        }
        let mut b = Self { digits: res };
        b.normalize();
        b
    }

    pub fn shift(&self, m: usize) -> Self {
        if self.digits == [0] {
            return self.clone();
        }
        let mut res = vec![0u8; m];
        res.extend_from_slice(&self.digits);
        Self { digits: res }
    }

    pub fn karatsuba_mul(&self, other: &Self) -> Self {
        let n = self.digits.len().max(other.digits.len());
        if n <= 16 {
            return self.grade_school_mul(other);
        }

        let m = n / 2;
        let x_low = Self {
            digits: self.digits.iter().take(m).copied().collect(),
        };
        let x_high = Self {
            digits: self.digits.iter().skip(m).copied().collect(),
        };
        let y_low = Self {
            digits: other.digits.iter().take(m).copied().collect(),
        };
        let y_high = Self {
            digits: other.digits.iter().skip(m).copied().collect(),
        };

        let q = x_high.karatsuba_mul(&y_high); // a * c
        let r = x_low.karatsuba_mul(&y_low);   // b * d

        let p = x_high.add(&x_low).karatsuba_mul(&y_high.add(&y_low)); // (a+b)(c+d)
        let cross = p.sub(&q).sub(&r); // p - q - r

        // Result = q * 10^(2m) + cross * 10^m + r
        q.shift(2 * m).add(&cross.shift(m)).add(&r)
    }

    fn grade_school_mul(&self, other: &Self) -> Self {
        let mut prod = vec![0u8; self.digits.len() + other.digits.len() + 1];
        for (i, &a) in self.digits.iter().enumerate() {
            let mut carry = 0u16;
            for (j, &b) in other.digits.iter().enumerate() {
                let idx = i + j;
                let t = prod[idx] as u16 + (a as u16) * (b as u16) + carry;
                prod[idx] = (t % 10) as u8;
                carry = t / 10;
            }
            if carry > 0 {
                prod[i + other.digits.len()] += carry as u8;
            }
        }
        let mut res = Self { digits: prod };
        res.normalize();
        res
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_stanford_assignment_1() {
        let x = BigNum::from_str("3141592653589793238462643383279502884197169399375105820974944592");
        let y = BigNum::from_str("2718281828459045235360287471352662497757247093699959574966967627");
        let expected = "8539734222673567065463550869546574495034888535765114961879601127067743044893204848617875072216249073013374895871952806582723184";
        let product = x.karatsuba_mul(&y);
        assert_eq!(product.to_string(), expected);
    }
}
```
