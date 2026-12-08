# Course 2 — Week 4: Hash Tables, Universal Hashing, Bloom Filters & The 2-SUM Problem

- **Course**: [Course 2 — Graph Search, Shortest Paths, and Data Structures](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [The 2-SUM Problem](../../Assignments/12-2-sum/README.md)
- **Companion Modules**: [Hash Table (`YAHT`)](../../Assignments/11-htable/README.md), [Queue (`YAQ`)](../../Assignments/11-queue/README.md), [Linked List (`YASLL`)](../../Assignments/11-sllist/README.md)
- **Personal Status**: Completed (Course 2 Final Grade: **98.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 4 focuses on **Hash Tables**, **Universal Hashing**, space-efficient probabilistic sets (**Bloom Filters**), and culminates in solving the large-scale **2-SUM problem** across 1,000,000 integers.

### Lecture Breakdown (9 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Hash Tables: Operations & Applications** | Dictionary ADT: `Insert`, `Delete`, `Lookup` in $O(1)$ expected time; deduplication, de-anonymization | `Algo2_slides/Part14/` |
| `02.mp4` | `02.txt` | **Implementation: Chaining vs. Open Addressing** | Collision resolution: separate chaining (linked list buckets) vs. open addressing (linear probing, double hashing) | `Algo2_slides/Part14/` |
| `03.mp4` | `03.txt` | **What Makes a Good Hash Function?** | Spreading data uniformly across buckets; deterministic pathological datasets: no single static hash function is immune | `Algo2_slides/Part14/` |
| `04.mp4` | `04.txt` | **Universal Hashing: Definition** | Family $\mathcal{H}$ of hash functions from universe $U$ to $\{0, \dots, n-1\}$ is universal if $\forall x \neq y, \Pr_{h \in \mathcal{H}}[h(x) = h(y)] \le \frac{1}{n}$ | `Algo2_slides/Part15/` |
| `05.mp4` | `05.txt` | **Universal Hashing: Analysis** | Linearity of expectation: expected chain length $\mathbb{E}[L] \le 1 + \alpha$ where load factor $\alpha = |S|/n \implies O(1)$ lookup guarantee | `Algo2_slides/Part15/` |
| `06.mp4` | `06.txt` | **Bloom Filters: Basics & Applications** | Space-efficient probabilistic set membership: bit array of $m$ bits and $k$ independent hash functions; zero false negatives | `Algo2_slides/Part16/` |
| `07.mp4` | `07.txt` | **Bloom Filters: Heuristic Analysis** | Probability of false positive $\epsilon \approx \left(1 - e^{-kn/m}\right)^k$; optimal number of hash functions $k = (\ln 2) \cdot \frac{m}{n} \approx 0.693 \frac{m}{n}$ | `Algo2_slides/Part16/` |
| `08.mp4` | `08.txt` | **The 2-SUM Problem** | Classical algorithmic question: finding pairs that sum to target $t$; sorting vs hashing trade-offs | `Algo2_slides/Part16/` |
| `09.mp4` | `09.txt` | **Course Review & Synthesis** | Connecting Course 1 (Divide & Conquer) with Course 2 (Graph Search, Heaps, Trees, Hashing) | `Algo2_slides/Part16/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo2_slides/Part14/`, `../Algo2_slides/Part15/`, `../Algo2_slides/Part16/`
- **Assignments & Problem Sets**: `2020-11-26 Programming Assignment #4.png`, `2021-01-11 Programming Assignment #4.png`, `Quiz_2020-11-26 Problem Set #4.png`, `2021-01-11 Problem Set #4_p1_90p.png`, `2021-01-11 Problem Set #4_p2_90p.png`, `2021-01-11 Problem Set #4_p1_100p.png`–`p3_100p.png`

---

## 3. Programming Assignment #4: The 2-SUM Algorithm

- **Assignment Spec**: [12-2-sum/README.md](../../Assignments/12-2-sum/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [2-sum.jl](../../Assignments/12-2-sum/2-sum.jl), [2-sum-htable.jl](../../Assignments/12-2-sum/2-sum-htable.jl) | Tests: [runtests.jl](../../Assignments/12-2-sum/runtests.jl), [2-sum-htable_tests.jl](../../Assignments/12-2-sum/2-sum-htable_tests.jl)
  - Supporting Modules: [11-htable](../../Assignments/11-htable/README.md) (`YAHT`), [11-queue](../../Assignments/11-queue/README.md) (`YAQ`), [11-sllist](../../Assignments/11-sllist/README.md) (`YASLL`)

### 3.1 Problem Specification
Download `algo1-programming_prob-2sum.txt`, which contains 1,000,000 (possibly negative) 64-bit integers.
Compute the number of target values $t$ in the closed interval $[-10000, 10000]$ (i.e. $20,001$ distinct integer targets) such that there exist **distinct** numbers $x$ and $y$ in the input file with:

$$x + y = t$$

### 3.2 Algorithmic Approaches & The Scalability Pitfall

#### Naive Hash Table Lookup (Unscalable)
For each of the $1,000,000$ numbers $x$, query the hash table for $y = t - x$ for each of the $20,001$ target values $t \in [-10000, 10000]$.
- Total lookups: $1,000,000 \times 20,001 \approx 2 \times 10^{10}$ hash queries.
- Even at 10 million lookups per second, this takes **over 30 minutes to several hours**.

#### The Refined Sorted Array Solution (Optimal: Under 1 Second!)
As detailed in `notes.org`, sorting the array first fundamentally transforms the complexity:
1. Deduplicate and sort the array $A$ of $N$ integers in $O(N \log N)$ time ($\approx 1.5 \times 10^7$ operations).
2. For each element $x \in A$, valid partners $y = t - x$ must satisfy:
   $$-10000 - x \le y \le 10000 - x$$
3. Use binary search (`lower_bound` / `upper_bound`) in the sorted array to find the index range $[j_{min}, j_{max}]$ containing all possible values of $y$.
4. For every $y \in A[j_{min} \dots j_{max}]$, if $y \neq x$, insert $t = x + y$ into a bitset / hash set of achievable targets.
5. Alternatively, use a **two-pointer sweeping window** from both ends (`left` at 0, `right` at $N-1$) advancing inwards whenever $x + y < -10000$ or $x + y > 10000$.
6. Count total unique targets in $[-10000, 10000]$.

### 3.3 Target Solution / Verified Result
$$\text{Unique Achievable Targets in } [-10000, 10000] = \mathbf{427}$$

*(Submitted and verified with 100% autograder score on Coursera).*

---

## 4. Engineering Notes & Forum Insights (from `notes.org`)

1. **Distinct Elements Invariant**:
   - The specification requires $x \neq y$. If $2x = t$, that target $t$ can only be formed if $x$ appears at least twice in the original input file.
2. **Two-Pointer Range Sweep**:
   - Let `left = 1`, `right = N`.
   - While `left < right`:
     - If $A[\text{left}] + A[\text{right}] < -10000$, increment `left`.
     - If $A[\text{left}] + A[\text{right}] > 10000$, decrement `right`.
     - When the sum falls in range $[-10000, 10000]$, scan a localized window or record achievable targets before advancing.
   - This linear scan over the sorted array executes in **less than 200 ms** in Julia and Rust!

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Deduplicate and sort `Vector{Int64}` with `sort!(unique(raw_numbers))`.
  - For each $x$, binary search valid partner bounds using `searchsortedfirst` and `searchsortedlast`.
  - Record targets in a `Set{Int}` or `BitSet`.
- **Reference Implementation**:
```julia
module TwoSumSolver

export count_2sum_targets

function count_2sum_targets(nums::Vector{Int64}, target_low::Int = -10000, target_high::Int = 10000)::Int
    # Step 1: Deduplicate and sort
    sorted_unique = sort(unique(nums))
    n = length(sorted_unique)
    achievable = Set{Int}()

    # Step 2: Binary search candidate range for each x
    for (i, x) in enumerate(sorted_unique)
        y_min = target_low - x
        y_max = target_high - x

        # Find bounds in sorted array
        lo_idx = searchsortedfirst(sorted_unique, y_min)
        hi_idx = searchsortedlast(sorted_unique, y_max)

        if lo_idx <= hi_idx
            for j in lo_idx:hi_idx
                if j != i
                    t = x + sorted_unique[j]
                    if target_low <= t <= target_high
                        push!(achievable, t)
                    end
                end
            end
        end
    end

    return length(achievable)
end

end # module
```

---

### 5.2 Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Sort distinct `Vec<i64>` and use `slice::partition_point` for $O(\log n)$ bound lookups.
  - Track achievable targets in a boolean array of size 20,001 (offset by $+10000$).
  - Zero heap allocations during target accumulation.
- **Reference Rust Implementation**:
```rust
pub fn count_2sum_targets(nums: &[i64], target_lo: i64, target_hi: i64) -> usize {
    let mut sorted = nums.to_vec();
    sorted.sort_unstable();
    sorted.dedup();

    let offset = (-target_lo) as usize;
    let range_size = (target_hi - target_lo + 1) as usize;
    let mut target_found = vec![false; range_size];

    for (i, &x) in sorted.iter().enumerate() {
        let y_min = target_lo - x;
        let y_max = target_hi - x;

        // Binary search bounds
        let lo_idx = sorted.partition_point(|&v| v < y_min);
        let hi_idx = sorted.partition_point(|&v| v <= y_max);

        for j in lo_idx..hi_idx {
            if j != i {
                let t = x + sorted[j];
                let idx = (t - target_lo) as usize;
                target_found[idx] = true;
            }
        }
    }

    target_found.iter().filter(|&&found| found).count()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_2sum() {
        let nums = [-3, -1, 1, 2, 9, 11];
        // Targets between 0 and 10:
        // -3 + 9 = 6
        // -1 + 1 = 0
        // -1 + 2 = 1
        // -1 + 9 = 8
        // 1 + 2 = 3
        // 1 + 9 = 10
        // Total valid distinct targets in range = 6
        let count = count_2sum_targets(&nums, 0, 10);
        assert_eq!(count, 6);
    }
}
```
