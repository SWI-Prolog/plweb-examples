<!-- unapproved -->
# Choosing a set of items with chain/2

To pick three *different* items from a list, all_distinct/1 is the
obvious constraint.  It finds every set of items once for each order
of the items, though.  `chain(Is, #<)` forces the indexes into
increasing order, so that each set is found exactly once.  This is
called *symmetry breaking*.

Below, we choose three items whose weights add up to a given total.

```prolog
:- use_module(library(clpfd)).
:- use_module(library(apply)).

weights([2, 3, 4, 5, 7]).

item_weight(Weights, I, W) :-
    element(I, Weights, W).

three_items(Is, Total) :-
    weights(Ws),
    length(Ws, N),
    Is = [_, _, _],
    Is ins 1..N,
    chain(Is, #<),
    maplist(item_weight(Ws), Is, ItemWs),
    sum(ItemWs, #=, Total).
```

```prolog
?- three_items(Is, 12), label(Is).
Is = [1, 2, 5] ;
Is = [2, 3, 4].
```

With all_distinct/1 instead of chain/2 the same query has 12
answers: each of the two sets in all 6 orders.

The chain also narrows the domains before labeling: in a chain of
three increasing values from `1..5`, the first value is at most 3 and
the last is at least 3.

```prolog
?- Is = [A, B, C], Is ins 1..5, chain(Is, #<).
Is = [A, B, C],
A in 1..3,
A#=<B+ -1,
B in 2..4,
B#=<C+ -1,
C in 3..5.
```

If equal values are allowed, e.g., when the same item may be chosen
more than once, use `chain(Is, #=<)`.
