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

Week 1 establishes the foundations of algorithm analysis (Big-$`O`$, Big-$`\Omega`$, Big-$`\Theta`$) and introduces the **Divide-and-Conquer** paradigm through integer multiplication (Karatsuba) and MergeSort.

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
| `02_02.mp4` | `02_02.txt` | **Big-Oh Notation** | Formal definition: $`T(n) = O(f(n)) \iff \exists c > 0, n_0 \ge 1 \text{ s.t. } T(n) \le c \cdot f(n), \forall n \ge n_0`$ | `Algo1_slides/Part02/slides_algo-asymptotic2_typed.pdf` |
| `02_03.mp4` | `02_03.txt` | **Basic Examples** | Polynomial bounding $`a_k n^k + \dots + a_0 = O(n^k)`$, linear-time loops, nested loops | `Algo1_slides/Part02/slides_algo-asymptotic3_typed.pdf` |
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
  - Graded PA: [karatsuba-int-mult.jl](../../Assignments/01-karatsuba-int-mult/julia_orig/karatsuba-int-mult.jl) | Tests: [runtests.jl](../../Assignments/01-karatsuba-int-mult/julia_orig/runtests.jl)
  - Companion Module: [01-merge-sort/README.md](../../Assignments/01-merge-sort/README.md) ([mergesort.jl](../../Assignments/01-merge-sort/julia_orig/mergesort.jl), [runtests.jl](../../Assignments/01-merge-sort/julia_orig/runtests.jl), [runtests_with-dups.jl](../../Assignments/01-merge-sort/julia_orig/runtests_with-dups.jl))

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
$$x \cdot y = 8539734222673567065463550869546574495034888535765114961879601127067743044893204848617875072216249073013374895871952806582723184$$

*(A 127-digit integer verified and submitted with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Problem Set Derivations (from `notes.org`)

### 4.1 3-Way MergeSort Recurrence
- *Question*: Divide into thirds instead of halves, sort each third recursively, and 3-way merge in $O(n)$ time.
- *Recurrence*: $T(n) = 3 T(n/3) + O(n)$.
- *Derivation*:
  $$\text{Let } n = 3^k \implies S(k) = 3 S(k-1) + O(3^k) = 3^k S(0) + k \cdot O(3^k) = O(k \cdot 3^k) = O(n \log_3 n) = O(n \log n)$$

### 4.2 Big-Oh Function Invariance Under Logarithms
- If $f(n) = O(g(n))$, does $`f(n) \log_2(f(n)^c) = O(g(n) \log_2(g(n)))`$ for $c > 0$?
- *Proof*:
  $$f(n) \le c' g(n) \implies f(n) \log(f(n)^c) \le c' g(n) \cdot c \log(c' g(n)) = c c' g(n) (\log c' + \log g(n)) \le C g(n) \log g(n)$$
  Holds true for all non-decreasing $f(n), g(n) > 1$.

### 4.3 Exponential Big-Oh Pitfall
- Is $2^{f(n)} = O(2^{g(n)})$ whenever $f(n) = O(g(n))$?
- *Counterexample*: $f(n) = 2n, g(n) = n$. Here $f(n) = O(g(n))$, but $2^{2n} = 4^n \neq O(2^n)$.
- Thus $2^{f(n)} = O(2^{g(n)})$ is **conditionally true** only if $f(n) \le g(n) + O(1)$ asymptotically.

---

## 5. Re-Implementation Blueprint

- See **[BLUEPRINT.md](BLUEPRINT.md)** for the Modern Julia and Rust (`std`-only) reference design sketches for this week.
