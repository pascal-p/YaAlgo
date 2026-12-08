# Binary Heap (`YAH`)

**[Assignments Hub](../README.md)** | **[Course Guide (C02 — Week 3)](../../C02/w03/README.md)**

---

## How to run?

```shell
# cd 08-heap

# julia --project=. runtests_heap.jl
Test Summary:   | Pass  Total  Time
min heap basics |    3      3  0.3s
Test Summary:                    | Pass  Total  Time
min heap - deletions at any pos. |   18     18  0.3s
Test Summary:   | Pass  Total  Time
min heap insert |    5      5  0.0s
Test Summary: | Pass  Total  Time
min heapify   |    1      1  0.1s
Test Summary:                     | Pass  Total  Time
min heapify with index map checks |    2      2  0.1s
Test Summary: | Pass  Total  Time
max heapify   |    1      1  0.0s
Test Summary:              | Pass  Total  Time
max heapify with index map |    2      2  0.1s
Test Summary:   | Pass  Total  Time
max heap insert |    5      5  0.0s
Test Summary:                         | Pass  Total  Time
max heap insert, with index map check |    6      6  0.1s
Test Summary:        | Pass  Total  Time
min heap extract_min |   11     11  0.0s
Test Summary:                    | Pass  Total  Time
min heap extract_min - with ties |   11     11  0.0s
Test Summary:                              | Pass  Total  Time
min heap extract_min, with index map check |   15     15  0.3s
Test Summary:        | Pass  Total  Time
max heap extract_max |   11     11  0.0s
Test Summary:     | Pass  Total  Time
min heap deletion |    4      4  0.1s
Test Summary:                           | Pass  Total  Time
min heap deletion, with index map check |   16     16  0.4s
Test Summary:     | Pass  Total  Time
max heap deletion |    4      4  0.0s
Test Summary:                                          | Pass  Total  Time
max heap deletion - ignoring absence of item to delete |    6      6  0.4s
Test Summary:                               | Pass  Total  Time
repeated insert!/delete! operations on heap |   46     46  0.0s
Test Summary: | Pass  Total  Time
exceptions    |    3      3  0.0s
```


```shell

# julia --project=. runtests_min_heap.jl
Test Summary:   | Pass  Total  Time
min heap basics |    3      3  0.1s
Test Summary:   | Pass  Total  Time
min heap insert |    5      5  0.0s
Test Summary:        | Pass  Total  Time
min heap extract_min |   11     11  0.0s
Test Summary: | Pass  Total  Time
delete        |    4      4  0.0s
Test Summary: | Pass  Total  Time
exceptions    |    2      2  0.0s
```
