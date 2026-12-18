<!-- unapproved -->
# The memory of a toy machine with put_assoc/4

An AVL tree from library(assoc) serves as a sparse array: only the
addresses that were written take space, however large they are.
Below, the memory of a toy machine reads 0 at an address that was
never written:

```
:- use_module(library(apply)).
:- use_module(library(assoc)).

memory_get(Address, Memory, Value) :-
    (   get_assoc(Address, Memory, Value0)
    ->  Value = Value0
    ;   Value = 0
    ).

step(store(Address, Value), Memory0, Memory) :-
    put_assoc(Address, Memory0, Value, Memory).
step(add(A, B, To), Memory0, Memory) :-
    memory_get(A, Memory0, X),
    memory_get(B, Memory0, Y),
    Z is X+Y,
    put_assoc(To, Memory0, Z, Memory).

run(Program, Memory) :-
    empty_assoc(Memory0),
    foldl(step, Program, Memory0, Memory).
```

```
?- run([ store(4096, 5),
         store(1000000, 7),
         add(4096, 1000000, 8),
         add(8, 12, 9)
       ], _Memory),
   assoc_to_list(_Memory, Pairs).
Pairs = [8-12, 9-12, 4096-5, 1000000-7].
```

put_assoc/4 does not change the tree: it returns a new one that shares
all but O(log N) nodes with the old one.  All versions remain valid,
so keeping the memory after each step costs little.  scanl/4 collects
them:

```
trace(Program, Memories) :-
    empty_assoc(Memory0),
    scanl(step, Program, Memory0, Memories).
```

```
?- trace([store(1, 5), add(1, 1, 2)], _Memories),
   maplist(assoc_to_list, _Memories, Lists).
Lists = [[], [1-5], [1-5, 2-10]].
```

library(rbtrees) offers the same with red-black trees.  Compare with
the [other array representations](</examples/usage/arrays>).
