# Course 1 — Week 3: The QuickSort Algorithm, Partitioning & Probability Review

- **Course**: [Course 1 — Divide and Conquer, Sorting and Searching, and Randomized Algorithms](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [QuickSort Comparison Counting](../../Assignments/03-quick-sort/README.md)
- **Personal Status**: Completed (Course 1 Final Grade: **97.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 3 focuses on **QuickSort**—one of the greatest practical algorithms and the primary vehicle for studying randomized algorithms, expectation, and linear-time partitioning.

### Part 1: QuickSort Algorithm (4 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Quicksort: Overview** | High-level recursive structure; in-place sorting with $O(1)$ auxiliary storage; comparison to MergeSort | `Algo1_slides/Part05/slides_algo-qsort-01-intro_typed.pdf` |
| `02.mp4` | `02.txt` | **Partitioning Around a Pivot** | Linear-time single-pass in-place partition using boundary pointer $i$; loop $j=l+1 \dots r$; swap $A[l]$ with $A[i-1]$ | `Algo1_slides/Part05/slides_algo-qsort-02-partition_typed.pdf` |
| `03.mp4` | `03.txt` | **Correctness of Quicksort [Review]** | Induction on array length $n$; maintaining invariant $A[l+1 \dots i-1] < p$ and $A[i \dots j-1] > p$ | `Algo1_slides/Part05/slides_algo-qsort-03-correctness_typed.pdf` |
| `04.mp4` | `04.txt` | **Choosing a Good Pivot** | Ramifications of pivot choice: first element on sorted array gives $\Theta(n^2)$ worst-case; random pivot gives $O(n \log n)$ average | `Algo1_slides/Part05/slides_algo-qsort-04-pivot_typed.pdf`, `04_01_QSort_on_already_sorted_ary_with_1st_elem_as_pivot-quadratic_runtime.png`, `04_02_QSort.png` |

### Part 2: QuickSort Analysis (3 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `05.mp4` | `05.txt` | **Analysis I: Decomposition Principle** | Running time dominated by key comparisons; indicator random variables $X_{ij} = \mathbb{I}(\text{elements } z_i \text{ and } z_j \text{ compared})$ | `Algo1_slides/Part06/slides_algo-qsort-analysis1_typed.pdf`, `05_01.png` |
| `06.mp4` | `06.txt` | **Analysis II: The Key Insight** | Elements $z_i, z_j$ compared if and only if either $z_i$ or $z_j$ is the first pivot chosen from $\{z_i, z_{i+1}, \dots, z_j\}$; $\Pr[X_{ij} = 1] = \frac{2}{j - i + 1}$ | `Algo1_slides/Part06/slides_algo-qsort-analysis2_typed.pdf` |
| `07.mp4` | `07.txt` | **Analysis III: Final Calculations** | Linearity of expectation: $\mathbb{E}[C] = \sum_{i < j} \frac{2}{j-i+1} = 2 \sum_{i=1}^n \sum_{k=2}^{n-i+1} \frac{1}{k} \le 2n \ln n \approx 1.39 n \log_2 n$ | `Algo1_slides/Part06/slides_algo-qsort-analysis3_typed.pdf` |

### Part 3: Probability Review (2 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `08_Proba_01.mp4` | `08.txt` | **Probability Review I** | Sample spaces, events, discrete random variables, expectation, linearity of expectation $\mathbb{E}[\sum X_i] = \sum \mathbb{E}[X_i]$ | `Algo1_slides/Part07/`, `08_01.png`–`08_05.png` |
| `09_Proba_02.mp4` | `09.txt` | **Probability Review II** | Conditional probability $\Pr[A \mid B] = \frac{\Pr[A \cap B]}{\Pr[B]}$, independence, product rule for Karger min-cut preparation | `Algo1_slides/Part07/`, `09_01.png`, `09_02.png` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo1_slides/Part05/`, `../Algo1_slides/Part06/`, `../Algo1_slides/Part07/`
- **Assignments & Quizzes**: `2021-01-11 Programming Assignment #3_p1.png`, `2021-01-11 Programming Assignment #3_p2.png`, `w03_2020-11-03 Programming Assignment #3.png`, `2021-01-11 Problem Set #3_p1.png`, `2021-01-11 Problem Set #3_p2.png`, `Quiz _w03_2020-11-03 - Problem Set #3.png`

---

## 3. Programming Assignment #3: QuickSort Comparison Counting

- **Assignment Spec**: [03-quick-sort/README.md](../../Assignments/03-quick-sort/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [quicksort.jl](../../Assignments/03-quick-sort/quicksort.jl), [cmp_counting.jl](../../Assignments/03-quick-sort/cmp_counting.jl), [quicksort_fast_3way.jl](../../Assignments/03-quick-sort/quicksort_fast_3way.jl)
  - Tests: [runtests_qs_std.jl](../../Assignments/03-quick-sort/runtests_qs_std.jl), [runtests_qs_3way.jl](../../Assignments/03-quick-sort/runtests_qs_3way.jl)

### 3.1 Problem Specification
Compute the total number of comparisons used to sort the 10,000 distinct integers in `QuickSort.txt` using the recursive QuickSort algorithm under three different pivot selection rules.

**Comparison Counting Rule**:
When a recursive call is invoked on a sub-array of length $m$, the partition subroutine compares the pivot element against each of the other $m - 1$ elements exactly once. Thus, exactly **$m - 1$ comparisons** are added to the running total for that recursive invocation before partitioning and splitting into recursive calls.

### 3.2 The Three Pivot Selection Strategies

1. **Rule 1: First Element as Pivot**
   - Always choose $A[l]$ as the pivot.
2. **Rule 2: Last Element as Pivot**
   - Always choose $A[r]$ as the pivot.
   - **Protocol**: Swap $A[r]$ with $A[l]$ *before* executing the partition loop, so the pivot is positioned at $l$.
3. **Rule 3: Median-of-Three Rule**
   - Examine three elements:
     - The first element $A[l]$.
     - The last element $A[r]$.
     - The middle element:
       - For an array of length $m = r - l + 1$, the middle element index is $l + \lfloor (m - 1) / 2 \rfloor$ (0-based index) or $l + (r - l) / 2$.
   - Identify the element whose numeric value is strictly between the other two.
   - Swap the chosen median element with $A[l]$ *before* executing the partition loop.

### 3.3 The In-Place Partition Subroutine
```
partition(A, l, r):
    p = A[l]
    i = l + 1
    for j = l + 1 to r:
        if A[j] < p:
            swap(A[j], A[i])
            i = i + 1
    swap(A[l], A[i - 1])
    return i - 1  // Final index of pivot
```

### 3.4 Target Solutions / Verified Results
On the 10,000-integer input from `QuickSort.txt`:

| Pivot Selection Rule | Total Comparisons | Complexity Behavior | Verified Answer |
|:---|:---:|:---|:---:|
| **Rule 1: First Element** | **162,085** | Susceptible to sorted/partially sorted subproblems | `162085` |
| **Rule 2: Last Element** | **164,123** | Similar behavior to first element | `164123` |
| **Rule 3: Median-of-Three** | **138,382** | Substantially balanced partitions $\implies \approx 14.6\%$ fewer comparisons | `138382` |

*(All three results submitted and verified with 100% autograder score on Coursera).*

---

## 4. Engineering Notes & Debugging Observations (from `notes.org`)

1. **Pre-Partition Swap Requirement**:
   - The partition subroutine assumes the pivot is located at index $l$.
   - Any alternative pivot strategy (last element, median-of-three, or random) must **physically swap** the chosen pivot into index $l$ before beginning the partition scan.
2. **Median-of-Three Odd/Even Indexing**:
   - For an even-length array (e.g., $m = 4$, elements at indices $0, 1, 2, 3$), the middle index by Roughgarden's specification is index $1$ (i.e., $l + (m - 1) / 2$).
   - Testing edge cases with 2-element subarrays $[x, y]$: middle element is $A[0]$, so candidate set is $\{A[0], A[0], A[1]\} \implies$ median is $A[0]$.
3. **Partition Boundary Conditions**:
   - The boundary variable $i$ tracks the partition point between elements $< p$ and $> p$.
   - The final swap puts the pivot at $i - 1$, and recursive calls proceed on $A[l \dots i - 2]$ and $A[i \dots r]$.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Use an `@enum PivotRule First Last Median3` to drive pivot selection cleanly via multiple dispatch or pattern matching.
  - In-place swaps via `a[i], a[j] = a[j], a[i]`.
  - Zero allocation recursion.
- **Reference Implementation**:
```julia
module QuickSortCounting

export PivotRule, First, Last, Median3, quicksort_count!

@enum PivotRule First Last Median3

function median3_index(a::AbstractVector{Int}, l::Int, r::Int)::Int
    m = l + (r - l) ÷ 2
    # Elements: a[l], a[m], a[r]
    vl, vm, vr = a[l], a[m], a[r]
    if (vl <= vm && vm <= vr) || (vr <= vm && vm <= vl)
        return m
    elseif (vm <= vl && vl <= vr) || (vr <= vl && vl <= vm)
        return l
    else
        return r
    end
end

function choose_pivot!(a::AbstractVector{Int}, l::Int, r::Int, rule::PivotRule)
    p_idx = if rule == First
        l
    elseif rule == Last
        r
    else # Median3
        median3_index(a, l, r)
    end
    if p_idx != l
        a[l], a[p_idx] = a[p_idx], a[l]
    end
end

function partition!(a::AbstractVector{Int}, l::Int, r::Int)::Int
    pivot = a[l]
    i = l + 1
    @inbounds for j in l+1:r
        if a[j] < pivot
            a[i], a[j] = a[j], a[i]
            i += 1
        end
    end
    # Put pivot in its final sorted position
    a[l], a[i - 1] = a[i - 1], a[l]
    return i - 1
end

function quicksort_count!(a::AbstractVector{Int}, l::Int, r::Int, rule::PivotRule)::Int64
    if l >= r
        return 0
    end

    # Comparison count rule: m - 1 comparisons added for subarray of length m
    comp_count = Int64(r - l)

    choose_pivot!(a, l, r, rule)
    pivot_pos = partition!(a, l, r)

    comp_count += quicksort_count!(a, l, pivot_pos - 1, rule)
    comp_count += quicksort_count!(a, pivot_pos + 1, r, rule)

    return comp_count
end

function quicksort_count!(a::AbstractVector{Int}, rule::PivotRule)::Int64
    return quicksort_count!(a, 1, length(a), rule)
end

end # module
```

---

### 5.2 Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Enum `PivotStrategy { First, Last, MedianOfThree }`.
  - Generic function over `T: Ord + Copy`.
  - Slice indexing `&mut [T]` with `0..len` indexing.
- **Reference Rust Implementation**:
```rust
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PivotStrategy {
    First,
    Last,
    MedianOfThree,
}

pub fn quicksort_count<T: Ord + Copy>(arr: &mut [T], strategy: PivotStrategy) -> u64 {
    if arr.len() <= 1 {
        return 0;
    }
    qsort(arr, 0, arr.len() - 1, strategy)
}

fn choose_pivot<T: Ord + Copy>(arr: &mut [T], l: usize, r: usize, strategy: PivotStrategy) {
    let p_idx = match strategy {
        PivotStrategy::First => l,
        PivotStrategy::Last => r,
        PivotStrategy::MedianOfThree => {
            let m = l + (r - l) / 2;
            let (vl, vm, vr) = (arr[l], arr[m], arr[r]);
            if (vl <= vm && vm <= vr) || (vr <= vm && vm <= vl) {
                m
            } else if (vm <= vl && vl <= vr) || (vr <= vl && vl <= vm) {
                l
            } else {
                r
            }
        }
    };
    if p_idx != l {
        arr.swap(l, p_idx);
    }
}

fn partition<T: Ord + Copy>(arr: &mut [T], l: usize, r: usize) -> usize {
    let pivot = arr[l];
    let mut i = l + 1;
    for j in l + 1..=r {
        if arr[j] < pivot {
            arr.swap(i, j);
            i += 1;
        }
    }
    arr.swap(l, i - 1);
    i - 1
}

fn qsort<T: Ord + Copy>(arr: &mut [T], l: usize, r: usize, strategy: PivotStrategy) -> u64 {
    if l >= r {
        return 0;
    }
    let mut comparisons = (r - l) as u64;

    choose_pivot(arr, l, r, strategy);
    let p_pos = partition(arr, l, r);

    if p_pos > l {
        comparisons += qsort(arr, l, p_pos - 1, strategy);
    }
    if p_pos < r {
        comparisons += qsort(arr, p_pos + 1, r, strategy);
    }
    comparisons
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_quicksort() {
        let mut a = [3, 8, 2, 5, 1, 4, 7, 6];
        let c = quicksort_count(&mut a, PivotStrategy::First);
        assert_eq!(a, [1, 2, 3, 4, 5, 6, 7, 8]);
        assert!(c > 0);
    }
}
```
