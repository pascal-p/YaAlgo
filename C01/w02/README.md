# Course 1 — Week 2: Divide-and-Conquer Basics, the Master Method & Counting Inversions

- **Course**: [Course 1 — Divide and Conquer, Sorting and Searching, and Randomized Algorithms](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Counting Inversions](../../Assignments/02-counting-inversions/README.md) | Companion: [Strassen Matrix Multiplication](../../Assignments/01-strassen-algo/README.md)
- **Personal Status**: Completed (Course 1 Final Grade: **97.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 2 covers three foundational Divide-and-Conquer applications (Counting Inversions, Strassen's Matrix Multiplication, Closest Pair of Points) and develops the **Master Method**—a general mathematical recipe for solving divide-and-conquer recurrences.

### Part 1: Divide-and-Conquer Algorithms (5 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01_01.mp4` | `01_01.txt` | **Counting Inversions I** | Problem motivation: ranking similarity, collaborative filtering; reduction to MergeSort | `Algo1_slides/Part03/slides_algo-inversions1_typed.pdf`, `01_01_01.png`, `01_01_02.png` |
| `01_02.mp4` | `01_02.txt` | **Counting Inversions II** | `CountSplitInv` subroutine: when element from right half copied before left half, remaining elements in left half form split inversions | `Algo1_slides/Part03/slides_algo-inversions2_typed.pdf`, `01_02_01.png`–`01_02_03.png` |
| `01_03.mp4` | `01_03.txt` | **Strassen's Subcubic Matrix Multiplication** | Volker Strassen's 1969 method reducing $2 \times 2$ block matrix products from 8 to 7; $T(n) = 7 T(n/2) + O(n^2) \implies O(n^{\log_2 7}) \approx O(n^{2.81})$ | `Algo1_slides/Part03/slides_algo-strassen_typed.pdf`, `01_03_01.png`, `01_03_02.png` |
| `01_04.mp4` | `01_04.txt` | **Closest Pair of Points I [Optional]** | 2D Euclidean geometry; 1D warmup; recursive split by $x$-median; $\delta = \min(d_{left}, d_{right})$ | `Algo1_slides/Part03/slides_algo-closest1_typed.pdf`, `01_04_01.png`–`01_04_04.png` |
| `01_05.mp4` | `01_05.txt` | **Closest Pair of Points II [Optional]** | $2\delta$-strip filtering around median; geometry lemma: only need to check next 7 points sorted by $y$; $O(n \log n)$ overall | `Algo1_slides/Part03/slides_algo-closest2_typed.pdf` |

### Part 2: The Master Method (6 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `02_01.mp4` | `02_01.txt` | **Motivation** | Black-box recipe for recurrences of form $T(n) \le a T(n/b) + O(n^d)$ ($a \ge 1$: subproblems, $b > 1$: shrinkage factor, $d \ge 0$: combine work) | `Algo1_slides/Part04/slides_algo-master1_typed.pdf`, `02_01.png` |
| `02_02.mp4` | `02_02.txt` | **Formal Statement** | 3 Cases: Case 1 ($a = b^d \implies O(n^d \log n)$), Case 2 ($a < b^d \implies O(n^d)$), Case 3 ($a > b^d \implies O(n^{\log_b a})$) | `Algo1_slides/Part04/slides_algo-master2_typed.pdf`, `02_02_01.png`, `02_02_02.png` |
| `02_03.mp4` | `02_03.txt` | **Examples** | MergeSort ($a=2, b=2, d=1 \implies O(n \log n)$); Binary Search ($a=1, b=2, d=0 \implies O(\log n)$); Karatsuba ($a=3, b=2, d=1 \implies O(n^{1.585})$); Strassen ($a=7, b=2, d=2 \implies O(n^{2.81})$) | `Algo1_slides/Part04/slides_algo-master3_typed.pdf` |
| `02_04.mp4` | `02_04.txt` | **Proof I** | Recursion tree sum: $\sum_{j=0}^{\log_b n} a^j \cdot c (n/b^j)^d = c n^d \sum_{j=0}^{\log_b n} (a / b^d)^j$; ratio $r = a / b^d$ determines behavior | `Algo1_slides/Part04/slides_algo-master4_typed.pdf`, `02_04_01.png` |
| `02_05.mp4` | `02_05.txt` | **Interpretation of the 3 Cases** | Geometric series evaluation: $r=1$ (work equal across all levels), $r < 1$ (work dominated by root level), $r > 1$ (work dominated by leaves) | `Algo1_slides/Part04/slides_algo-master5_typed.pdf`, `02_05_01.png` |
| `02_06.mp4` | `02_06.txt` | **Proof II** | Evaluating leaf work $a^{\log_b n} = n^{\log_b a}$; resolving floors and ceilings | `Algo1_slides/Part04/slides_algo-master6_typed.pdf`, `02_06_01.png` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo1_slides/Part03/`, `../Algo1_slides/Part04/`
- **Assignments & Problem Sets**: `2021-01-11 Programming Assignment #2.png`, `w02_2020-11-03 Programming Assignment #2.png`, `2021-01-11 Problem Set #2_p1_100p.png`, `2021-01-11 Problem Set #2_p2_100p.png`, `Optional Theory Problems (Batch #1).png`

---

## 3. Programming Assignment #2: Counting Inversions

- **Assignment Spec**: [02-counting-inversions/README.md](../../Assignments/02-counting-inversions/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [counting_inversions.jl](../../Assignments/02-counting-inversions/counting_inversions.jl) | Tests: [runtests.jl](../../Assignments/02-counting-inversions/runtests.jl)
  - Companion Module: [01-strassen-algo/README.md](../../Assignments/01-strassen-algo/README.md) ([strassen_algo.jl](../../Assignments/01-strassen-algo/strassen_algo.jl), [runtests.jl](../../Assignments/01-strassen-algo/runtests.jl))

### 3.1 Problem Specification
Download `IntegerArray.txt`, which contains all integers between 1 and 100,000 (inclusive) in an unsorted order with no repetitions. Compute the total number of inversions in the array:

$$\text{An inversion is a pair of indices } (i, j) \text{ such that } i < j \text{ and } A[i] > A[j].$$

### 3.2 Algorithmic Formulation: Divide-and-Conquer Inversion Counting
A naive nested loop checks all $\binom{n}{2} = \frac{n(n-1)}{2}$ pairs in $\Theta(n^2)$ time. The divide-and-conquer approach embeds inversion counting into MergeSort in $O(n \log n)$ time:

1. **Divide**: Split array $A$ into left half $L$ and right half $R$.
2. **Conquer**:
   - Recursively sort and count inversions in $L$: $(L_{sorted}, \text{inv}_L)$.
   - Recursively sort and count inversions in $R$: $(R_{sorted}, \text{inv}_R)$.
3. **Combine (`Merge-and-Count-Split-Inversions`)**:
   - Merge $L_{sorted}$ and $R_{sorted}$ using two pointers $i$ and $j$.
   - **Key Invariant**: When $R[j] < L[i]$, $R[j]$ is smaller than $L[i]$ and **all remaining elements** in $L$ from index $i$ to $|L|$. Therefore, exactly $|L| - i + 1$ split inversions are added to the count.
   - Total inversions = $\text{inv}_L + \text{inv}_R + \text{inv}_{split}$.

### 3.3 Critical Technical Hurdle: 64-Bit Integer Overflow
- Maximum possible inversions in an array of size $N = 100,000$:
  $$\binom{100,000}{2} = \frac{100,000 \times 99,999}{2} = 4,999,950,000 \approx 5 \times 10^9$$
- Since $2^{31} - 1 = 2,147,483,647$, a standard 32-bit signed integer will **silently overflow**. The accumulator **must** use a 64-bit integer (`Int64` in Julia, `u64` / `i64` in Rust).

### 3.4 Target Solution / Verified Result
$$\text{Total Inversions} = \mathbf{2,407,905,288}$$

*(Submitted and verified with 100% score on Coursera).*

---

## 4. Personal Notes & Problem Set Derivations (from `notes.org`)

### 4.1 Master Theorem Quiz Problems
1. $T(n) = 7 T(n/3) + n^2$:
   - $a = 7, b = 3, d = 2 \implies b^d = 3^2 = 9$.
   - $a = 7 < b^d = 9 \implies \text{Case 2: } \Theta(n^2)$.
2. $T(n) = 9 T(n/3) + n^2$:
   - $a = 9, b = 3, d = 2 \implies b^d = 3^2 = 9$.
   - $a = 9 = b^d = 9 \implies \text{Case 1: } \Theta(n^2 \log n)$.
3. $T(n) = 5 T(n/3) + 4n$:
   - $a = 5, b = 3, d = 1 \implies b^d = 3^1 = 3$.
   - $a = 5 > b^d = 3 \implies \text{Case 3: } \Theta(n^{\log_3 5}) \approx \Theta(n^{1.465})$.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - In-place merge sort using a single pre-allocated auxiliary scratch buffer `aux` to avoid allocating new sub-arrays at every recursion level.
  - Return `Int64` for the inversion count.
  - Use `@inbounds` and `@views` for memory efficiency and zero allocations during recursion.
- **Reference Implementation**:
```julia
module InversionCounting

export count_inversions

function count_inversions(arr::Vector{Int})::Int64
    a = copy(arr)
    aux = similar(a)
    return sort_and_count!(a, aux, 1, length(a))
end

function sort_and_count!(a::Vector{Int}, aux::Vector{Int}, lo::Int, hi::Int)::Int64
    if lo >= hi
        return 0
    end
    mid = lo + (hi - lo) ÷ 2
    left_inv = sort_and_count!(a, aux, lo, mid)
    right_inv = sort_and_count!(a, aux, mid + 1, hi)
    split_inv = merge_and_count!(a, aux, lo, mid, hi)
    return left_inv + right_inv + split_inv
end

function merge_and_count!(a::Vector{Int}, aux::Vector{Int}, lo::Int, mid::Int, hi::Int)::Int64
    # Copy slice to aux
    @inbounds for k in lo:hi
        aux[k] = a[k]
    end

    inv_count = Int64(0)
    i = lo
    j = mid + 1

    @inbounds for k in lo:hi
        if i > mid
            a[k] = aux[j]
            j += 1
        elseif j > hi
            a[k] = aux[i]
            i += 1
        elseif aux[i] <= aux[j]
            a[k] = aux[i]
            i += 1
        else
            a[k] = aux[j]
            # Key step: aux[j] is smaller than all remaining elements in left half aux[i..mid]
            inv_count += (mid - i + 1)
            j += 1
        end
    end
    return inv_count
end

end # module
```

---

### 5.2 Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Zero external dependencies. Single auxiliary vector allocation reused across the entire recursion stack.
  - Safe Rust slice operations; accumulator uses `u64`.
  - Generic over any type implementing `Ord + Copy`.
- **Reference Rust Implementation**:
```rust
pub fn count_inversions<T: Ord + Copy>(arr: &mut [T]) -> u64 {
    let mut aux = arr.to_vec();
    sort_and_count(arr, &mut aux, 0, arr.len())
}

fn sort_and_count<T: Ord + Copy>(arr: &mut [T], aux: &mut [T], lo: usize, hi: usize) -> u64 {
    if hi <= lo + 1 {
        return 0;
    }
    let mid = lo + (hi - lo) / 2;
    let mut inv = 0u64;
    inv += sort_and_count(arr, aux, lo, mid);
    inv += sort_and_count(arr, aux, mid, hi);
    inv += merge_and_count(arr, aux, lo, mid, hi);
    inv
}

fn merge_and_count<T: Ord + Copy>(arr: &mut [T], aux: &mut [T], lo: usize, mid: usize, hi: usize) -> u64 {
    aux[lo..hi].copy_from_slice(&arr[lo..hi]);

    let mut inv = 0u64;
    let mut i = lo;
    let mut j = mid;

    for k in lo..hi {
        if i >= mid {
            arr[k] = aux[j];
            j += 1;
        } else if j >= hi {
            arr[k] = aux[i];
            i += 1;
        } else if aux[i] <= aux[j] {
            arr[k] = aux[i];
            i += 1;
        } else {
            arr[k] = aux[j];
            // Remaining elements in left half [i..mid) are strictly greater than aux[j]
            inv += (mid - i) as u64;
            j += 1;
        }
    }
    inv
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_inversions() {
        let mut arr = [1, 3, 5, 2, 4, 6];
        // Inversions: (3,2), (5,2), (5,4) = 3
        assert_eq!(count_inversions(&mut arr), 3);
        assert_eq!(arr, [1, 2, 3, 4, 5, 6]);
    }

    #[test]
    fn test_reverse_sorted() {
        let mut arr = [6, 5, 4, 3, 2, 1];
        // 6 * 5 / 2 = 15
        assert_eq!(count_inversions(&mut arr), 15);
    }
}
```
