<!-- unapproved -->
# A deterministic integer range that runs in all directions

zcompare/3 is compare/3 for integers that may still be unbound.
Passing the order (`<`, `=` or `>`) as the first argument of a helper
lets clause indexing pick the case.  Below, from_to/3 is like
numlist/3, but returns an empty list if `Low > High`.

```prolog
:- use_module(library(clpfd)).

from_to(Low, High, Xs) :-
    zcompare(Order, Low, High),
    from_to_(Order, Low, High, Xs).

from_to_(>, _, _, []).
from_to_(=, X, X, [X]).
from_to_(<, Low, High, [Low|Xs]) :-
    Next #= Low + 1,
    from_to(Next, High, Xs).
```

With both bounds known, it leaves no choice point:

```prolog
?- from_to(1, 4, Xs).
Xs = [1, 2, 3, 4].

?- from_to(3, 1, Xs).
Xs = [].
```

Unlike numlist/3, which raises an instantiation error here, it can
also find the bounds from the list:

```prolog
?- from_to(Low, High, [5, 6, 7]).
Low = 5,
High = 7 ;
false.
```

The obvious version with compare/3 gives no error, but a wrong
answer: an unbound `High` is smaller than any number in the standard
order of terms.

```wrong
range(Low, High, Xs) :-
    compare(Order, Low, High),
    range_(Order, Low, High, Xs).

range_(>, _, _, []).
range_(=, X, X, [X]).
range_(<, Low, High, [Low|Xs]) :-
    Next is Low + 1,
    range(Next, High, Xs).
```

```wrong
?- range(1, High, [1, 2, 3]).
false.
```
