# Course 3 — Week 4: Advanced Dynamic Programming (Knapsack, Sequence Alignment & Optimal BST) — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - 1D `Vector{Int64}` of size $W + 1$ updated in-place backwards.
  - `@inbounds` macro for inner-loop SIMD acceleration.
- **Reference Implementation**:
```julia
module KnapsackSolver

export solve_knapsack_1d

struct Item
    value::Int64
    weight::Int
end

function solve_knapsack_1d(capacity::Int, items::Vector{Item})::Int64
    # 1D rolling buffer initialized to zero: size W + 1
    dp = zeros(Int64, capacity + 1)

    for item in items
        w = item.weight
        v = item.value
        w > capacity && continue

        # Iterate backwards from capacity down to item weight
        # 1-based indexing in Julia: capacity c maps to index c + 1
        @inbounds for c in capacity:-1:w
            val_with_item = dp[c - w + 1] + v
            if val_with_item > dp[c + 1]
                dp[c + 1] = val_with_item
            end
        end
    end

    return dp[capacity + 1]
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - `Vec<u64>` of length `capacity + 1` (16 MB for $W=2,000,000$).
  - Backwards loop iteration with `rev()`.
- **Reference Rust Implementation**:
```rust
#[derive(Debug, Clone, Copy)]
pub struct Item {
    pub value: u64,
    pub weight: usize,
}

pub fn solve_knapsack(capacity: usize, items: &[Item]) -> u64 {
    let mut dp = vec![0u64; capacity + 1];

    for item in items {
        let w = item.weight;
        let v = item.value;
        if w > capacity {
            continue;
        }

        // Iterate backwards from capacity down to item weight
        for c in (w..=capacity).rev() {
            let candidate = dp[c - w] + v;
            if candidate > dp[c] {
                dp[c] = candidate;
            }
        }
    }

    dp[capacity]
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_knapsack() {
        let items = [
            Item { value: 3, weight: 4 },
            Item { value: 2, weight: 3 },
            Item { value: 4, weight: 2 },
            Item { value: 4, weight: 3 },
        ];
        // Capacity = 6: optimal items are (value 4, weight 2) and (value 4, weight 3) -> value 8, weight 5
        assert_eq!(solve_knapsack(6, &items), 8);
    }
}
```
