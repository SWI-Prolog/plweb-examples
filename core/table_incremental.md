<!-- unapproved -->
# Incremental tabling: keeping tables up to date

A table is a cache.  If a tabled predicate depends on dynamic facts,
modifying these facts does _not_ update the table, unless both the
tabled predicate and the dynamic predicate are declared `incremental`.

```
:- table reachable/2 as incremental.
:- dynamic link/2 as incremental.

reachable(X, Y) :-
    link(X, Y).
reachable(X, Y) :-
    reachable(X, Z),
    link(Z, Y).

link(a, b).
link(b, c).
```

```
?- setof(X, reachable(a, X), L).
L = [b, c].

?- assertz(link(c, d)).
true.

?- setof(X, reachable(a, X), L).
L = [b, c, d].

?- retract(link(a, b)).
true.

?- reachable(a, X).
false.
```

Without the two `incremental` declarations, the last two queries would
still return the answers of the first one.  Alternatively, clear the
affected tables with abolish_table_subgoals/1 after changing the data.
abolish_all_tables/0 clears all tables; that is fine in a small,
isolated program such as a test, but not in a large application.
