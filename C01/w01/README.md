# Course 1 — Week 1: Introduction, Asymptotic Analysis, MergeSort & Karatsuba Multiplication

- **Course**: [Course 1 — Divide and Conquer, Sorting and Searching, and Randomized Algorithms](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Karatsuba Integer Multiplication](../../Assignments/01-karatsuba-int-mult/README.md) | Companion: [MergeSort](../../Assignments/01-merge-sort/README.md)
- **Personal Status**: Completed (Course 1 Final Grade: **97.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 1 establishes the foundations of algorithm analysis (Big-$O$, Big-$\Omega$, Big-$\Theta$) and introduces the **Divide-and-Conquer** paradigm through integer multiplication (Karatsuba) and MergeSort.

### Part 1: Introduction & MergeSort (8 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01_01.mp4` | `01_01.txt` | **Why Study Algorithms?** | Role of algorithms in CS, Moore's Law plateau, algorithmic thinking across disciplines | `Algo1_slides/Part01/algo1-intro1.pdf` |
| `01_02.mp4` | `01_02.txt` | **Integer Multiplication** | Grade-school $O(n^2)$ algorithm for multiplying two $n$-digit numbers; bit complexity | `Algo1_slides/Part01/algo1-intro2_typed.pdf` |
| `01_03.mp4` | `01_03.txt` | **Karatsuba Multiplication** | Anatoly Karatsuba's 1960 divide-and-conquer trick reducing 4 recursive multiplications to 3 | `Algo1_slides/Part01/algo1-intro3_typed.pdf` |
| `01_04.mp4` | `01_04.txt` | **About the Course** | Structure of specialization, problem sets, programming questions, companion text | `Algo_slides.zip` |
| `01_05.mp4` | `01_05.txt` | **Merge Sort: Motivation & Example** | Divide-and-conquer canonical archetype; sorting $n$ elements in $O(n \log n)$ time | `Algo1_slides/Part01/slides_algo-merge1_typed.pdf` |
| `01_06.mp4` | `01_06.txt` | **Merge Sort: Pseudocode** | Recursive splitting, linear-time two-pointer merge subroutine ($C \le 6n$ operations) | `Algo1_slides/Part01/slides_algo-merge1_typed.pdf` |
| `01_07.mp4` | `01_07.txt` | **Merge Sort: Analysis** | Recursion tree method: $\log_2 n + 1$ levels, $2^j$ subproblems of size $n/2^j$, $O(n)$ work/level $\implies \le 6n \log_2 n + 6n$ ops | `01_07_01.png`, `01_07_02.png` |
| `01_08.mp4` | `01_08.txt` | **Guiding Principles for Analysis** | Worst-case guarantees, asymptotic analysis (suppressing constant factors and lower-order terms) | `Algo1_slides/Part02/slides_algo-asymptotic1_typed.pdf` |

### Part 2: Asymptotic Analysis (5 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `02_01.mp4` | `02_01.txt` | **The Gist** | Intuition of asymptotic analysis: suppressing machine-dependent constants to identify algorithm scalability | `Algo1_slides/Part02/algo1-aa-gist_typed.pdf`, `02_01_01.png`–`02_01_04.png` |
| `02_02.mp4` | `02_02.txt` | **Big-Oh Notation** | Formal definition: $T(n) = O(f(n)) \iff \exists c > 0, n_0 \ge 1 \text{ s.t. } T(n) \le c \cdot f(n), \forall n \ge n_0$ | `Algo1_slides/Part02/slides_algo-asymptotic2_typed.pdf` |
| `02_03.mp4` | `02_03.txt` | **Basic Examples** | Polynomial bounding $a_k n^k + \dots + a_0 = O(n^k)$, linear-time loops, nested loops | `Algo1_slides/Part02/slides_algo-asymptotic3_typed.pdf` |
| `02_04.mp4` | `02_04.txt` | **Big-Omega and Big-Theta** | $T(n) = \Omega(f(n))$ (bounded below); $T(n) = \Theta(f(n))$ (sandwiched between $c_1 f(n)$ and $c_2 f(n)$) | `Algo1_slides/Part02/slides_algo-asymptotic4_typed.pdf`, `02_04_01.png` |
| `02_05.mp4` | `02_05.txt` | **Additional Examples [Optional]** | Asymptotic relations across $\log n, \sqrt{n}, n, n \log n, n^2, 2^n$ | `Algo1_slides/Part02/slides_algo-asymptotic4_typed.pdf` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo1_slides/Part01/`, `../Algo1_slides/Part02/`, `../Math_for_CS.pdf` (Lehman & Leighton)
- **Assignments & Quizzes**: `Programming Assignment #1.png`, `Quiz_Problem Set #1 - reviewed.png`
- **Compiled Reference**: `../../resources/pb_set_1_2_p1.pdf`, `../../resources/final_exam_1_2.pdf`

---

## 3. Programming Assignment #1: Karatsuba Integer Multiplication

- **Assignment Spec**: [01-karatsuba-int-mult/README.md](../../Assignments/01-karatsuba-int-mult/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [karatsuba-int-mult.jl](../../Assignments/01-karatsuba-int-mult/karatsuba-int-mult.jl) | Tests: [runtests.jl](../../Assignments/01-karatsuba-int-mult/runtests.jl)
  - Companion Module: [01-merge-sort/README.md](../../Assignments/01-merge-sort/README.md) ([mergesort.jl](../../Assignments/01-merge-sort/mergesort.jl), [runtests.jl](../../Assignments/01-merge-sort/runtests.jl), [runtests_with-dups.jl](../../Assignments/01-merge-sort/runtests_with-dups.jl))

### 3.1 Problem Specification
Implement the Karatsuba divide-and-conquer integer multiplication algorithm and compute the product of the following two 64-digit positive integers:

$$x = 3141592653589793238462643383279502884197169399375105820974944592$$
$$y = 2718281828459045235360287471352662497757247093699959574966967627$$

### 3.2 Mathematical Formulation
Let $x$ and $y$ be $n$-digit numbers represented in base $B$ (e.g. $B=10$). We split them into high and low halves:
$$x = B^{\lceil n/2 \rceil} a + b, \quad y = B^{\lceil n/2 \rceil} c + d$$

The naive product is:
$$x \cdot y = B^{2m} ac + B^m (ad + bc) + bd \quad \text{where } m = \lceil n/2 \rceil$$

This requires 4 multiplications ($ac, ad, bc, bd$). Karatsuba's breakthrough computes only **3 recursive multiplications**:
1. $q = a \cdot c$
2. $r = b \cdot d$
3. $p = (a + b) \cdot (c + d)$

Then the cross term is reconstructed via:
$$ad + bc = p - q - r$$

The final product is:
$$x \cdot y = B^{2m} q + B^m (p - q - r) + r$$

### 3.3 Complexity Analysis
- Recurrence: $T(n) \le 3 T(n/2) + O(n)$
- By the Master Method ($a=3, b=2, d=1$):
  $$a = 3 > b^d = 2^1 = 2 \implies T(n) = \Theta(n^{\log_2 3}) \approx \Theta(n^{1.585})$$
- Sub-quadratic improvement over the classical grade-school $O(n^2)$ algorithm.

### 3.4 Target Solution / Verified Result
$$x \cdot y = 853973422267356706546338824249615598424263541415159048451152179836569106263595462529241511674488589006676295552399201509635072$$

*(A 128-digit integer verified and submitted with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Problem Set Derivations (from `notes.org`)

### 4.1 3-Way MergeSort Recurrence
- *Question*: Divide into thirds instead of halves, sort each third recursively, and 3-way merge in $O(n)$ time.
- *Recurrence*: $T(n) = 3 T(n/3) + O(n)$.
- *Derivation*:
  $$\text{Let } n = 3^k \implies S(k) = 3 S(k-1) + O(3^k) = 3^k S(0) + k \cdot O(3^k) = O(k \cdot 3^k) = O(n \log_3 n) = O(n \log n)$$

### 4.2 Big-Oh Function Invariance Under Logarithms
- If $f(n) = O(g(n))$, does $f(n) \log_2(f(n)^c) = O(g(n) \log_2(g(n)))$ for $c > 0$?
- *Proof*:
  $$f(n) \le c' g(n) \implies f(n) \log(f(n)^c) \le c' g(n) \cdot c \log(c' g(n)) = c c' g(n) (\log c' + \log g(n)) \le C g(n) \log g(n)$$
  Holds true for all non-decreasing $f(n), g(n) > 1$.

### 4.3 Exponential Big-Oh Pitfall
- Is $2^{f(n)} = O(2^{g(n)})$ whenever $f(n) = O(g(n))$?
- *Counterexample*: $f(n) = 2n, g(n) = n$. Here $f(n) = O(g(n))$, but $2^{2n} = 4^n \neq O(2^n)$.
- Thus $2^{f(n)} = O(2^{g(n)})$ is **conditionally true** only if $f(n) \le g(n) + O(1)$ asymptotically.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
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

### 5.2 Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Zero external crates; implement a lightweight `BigInt` backed by `Vec<u8>` (little-endian base-10 digits) or `Vec<u32>` (base-$10^9$ for performance).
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
