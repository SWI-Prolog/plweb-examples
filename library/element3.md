<!-- unapproved -->
# Choosing from a table with element/3

element(I, List, X) states that X is the I-th element of List, where
I may still be unknown.  Using the same index in several lists links
the columns of a table, so constraints on one column restrict the
choice of row:

```
:- use_module(library(clpfd)).

% laptop(Name, Price, BatteryHours)
laptop(basic,   450,  6).
laptop(office,  700, 10).
laptop(travel,  950, 14).
laptop(studio, 1400,  8).

best_laptop(Budget, Name) :-
    findall(N-P-H, laptop(N, P, H), Rows),
    maplist(row, Rows, Names, Prices, Hours),
    element(I, Prices, Price),
    element(I, Hours, BatteryHours),
    Price #=< Budget,
    once(labeling([max(BatteryHours)], [I])),
    nth1(I, Names, Name).

row(N-P-H, N, P, H).
```

The laptop with the longest battery life within the budget:

```
?- best_laptop(800, Name).
Name = office.

?- best_laptop(2000, Name).
Name = travel.

?- best_laptop(400, Name).
false.
```

element/3 works in both directions: a constraint on the price
removes rows from the domain of the index, before any labeling.
Unlike nth1/3 with an unbound index, it does not enumerate the
elements.  Only the integer index is labeled; the name is looked up
with nth1/3 afterwards, as element/3 only handles integers.
