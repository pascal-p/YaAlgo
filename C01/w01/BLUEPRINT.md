# Course 1 — Week 1: Introduction, Asymptotic Analysis, MergeSort & Karatsuba Multiplication — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Avoid string-based operations for digit multiplication; represent large integers as `Vector{UInt8}` (base-10 little-endian digits: `digits[1]` is $10^0$).
  - Use `@views` to pass slices of digit vectors into recursive calls without memory allocations.
  - Base case: when `length(digits) <= 32`, perform direct `BigInt` or hardware multiplication.
- **Reference Implementation**:
```julia
module KaratsubaMultiplication

export karatsuba

function add_digits(a::AbstractVector{UInt8}, b::AbstractVector{UInt8})::Vector{UInt8}
    n = max(length(a), length(b))
    res = Vector{UInt8}(undef, n + 1)
    carry = 0x00
    @inbounds for i in 1:n
        va = i <= length(a) ? a[i] : 0x00
        vb = i <= length(b) ? b[i] : 0x00
        total = va + vb + carry
        res[i] = total % 0x0a
        carry = total ÷ 0x0a
    end
    res[end] = carry
    while length(res) > 1 && res[end] == 0x00
        pop!(res)
    end
    return res
end

function sub_digits(a::AbstractVector{UInt8}, b::AbstractVector{UInt8})::Vector{UInt8}
    res = Vector{UInt8}(undef, length(a))
    borrow = 0
    @inbounds for i in 1:length(a)
        va = Int(a[i])
        vb = i <= length(b) ? Int(b[i]) : 0
        diff = va - vb - borrow
        if diff < 0
            diff += 10
            borrow = 1
        else
            borrow = 0
        end
        res[i] = UInt8(diff)
    end
    while length(res) > 1 && res[end] == 0x00
        pop!(res)
    end
    return res
end

function karatsuba(x::AbstractVector{UInt8}, y::AbstractVector{UInt8})::Vector{UInt8}
    nx, ny = length(x), length(y)
    if nx == 0 || ny == 0
        return [0x00]
    end
    if nx <= 16 || ny <= 16
        # Small base case: direct grade-school multiplication
        prod = zeros(UInt8, nx + ny)
        @inbounds for i in 1:nx
            carry = 0x00
            for j in 1:ny
                t = prod[i + j - 1] + x[i] * y[j] + carry
                prod[i + j - 1] = t % 0x0a
                carry = t ÷ 0x0a
            end
            prod[i + ny] += carry
        end
        while length(prod) > 1 && prod[end] == 0x00
            pop!(prod)
        end
        return prod
    end

    m = max(nx, ny) ÷ 2
    # Little-endian split: x = x_high * 10^m + x_low
    x_low = @view x[1:min(m, nx)]
    x_high = m < nx ? (@view x[m+1:nx]) : UInt8[]
    y_low = @view y[1:min(m, ny)]
    y_high = m < ny ? (@view y[m+1:ny]) : UInt8[]

    q = karatsuba(x_high, y_high) # a * c
    r = karatsuba(x_low, y_low)   # b * d

    a_plus_b = add_digits(x_high, x_low)
    c_plus_d = add_digits(y_high, y_low)
    p = karatsuba(a_plus_b, c_plus_d) # (a + b) * (c + d)

    # cross = p - q - r
    cross = sub_digits(sub_digits(p, q), r)

    # Result = q * 10^(2m) + cross * 10^m + r
    res_len = length(q) + 2m + 2
    res = zeros(UInt8, res_len)

    # add r at offset 0
    res[1:length(r)] .= r
    # add cross at offset m
    res = add_at_offset(res, cross, m)
    # add q at offset 2m
    res = add_at_offset(res, q, 2m)

    while length(res) > 1 && res[end] == 0x00
        pop!(res)
    end
    return res
end

function add_at_offset(base::Vector{UInt8}, addend::Vector{UInt8}, offset::Int)::Vector{UInt8}
    carry = 0x00
    n = max(length(base), offset + length(addend) + 1)
    if length(base) < n
        resize!(base, n)
    end
    @inbounds for i in 1:length(addend)
        idx = offset + i
        t = base[idx] + addend[i] + carry
        base[idx] = t % 0x0a
        carry = t ÷ 0x0a
    end
    idx = offset + length(addend) + 1
    while carry > 0x00 && idx <= length(base)
        t = base[idx] + carry
        base[idx] = t % 0x0a
        carry = t ÷ 0x0a
        idx += 1
    end
    return base
end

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
        let expected = "853973422267356706546338824249615598424263541415159048451152179836569106263595462529241511674488589006676295552399201509635072";
        let product = x.karatsuba_mul(&y);
        assert_eq!(product.to_string(), expected);
    }
}
```
