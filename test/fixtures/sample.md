# Algorithms
## Graphs

Q: How do you implement Breadth-First Search iteratively in Python?
A: Use a queue and a visited set:
```python
from collections import deque
def bfs(graph, start):
    q, seen = deque([start]), {start}
    while q:
        node = q.popleft()
        for nxt in graph[node]:
            if nxt not in seen:
                seen.add(nxt); q.append(nxt)
```
Hint: Use `collections.deque` and a `visited` set.
Source: CLRS Ch. 22
Tags: graphs, bfs

Q: What is the time complexity of BFS?
A: O(V + E)
Tags: graphs, complexity
Reverse: true

Q: What is the time complexity of BFS?
A: O(V + E)

Q: A card with a missing answer
Hint: this one is bad on purpose

## Sorting
Q: Is quicksort stable?
A: No, in its standard in-place form.
