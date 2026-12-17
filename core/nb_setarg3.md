<!-- unapproved -->
# Keeping the best solution so far with nb_setarg/3

To find the best solution, aggregate_all/3 with `min(Cost, Witness)`
is usually the right choice.  But it must enumerate _all_ solutions.
A search can be much faster if it uses the best solution found so far
to prune branches that cannot beat it (branch and bound).  The search
then needs a value that survives backtracking.  nb_setarg/3 stores it
in a term that is local to the call:

```
:- use_module(library(lists)).

road(a, b, 4).
road(a, c, 1).
road(c, b, 1).
road(b, d, 5).
road(c, d, 8).

cheapest_route(From, To, Cost, Path) :-
    State = best(inf, none),
    (   route(From, To, [From], 0, State, Cost0, Path0),
        nb_setarg(1, State, Cost0),
        nb_setarg(2, State, Path0),
        fail
    ;   State = best(Cost, Path),
        Path \== none
    ).

route(To, To, Visited, Cost, _, Cost, Path) :-
    reverse(Visited, Path).
route(From, To, Visited, Cost0, State, Cost, Path) :-
    road(From, Next, C),
    \+ memberchk(Next, Visited),
    Cost1 is Cost0 + C,
    arg(1, State, Best),
    Cost1 < Best,                       % prune
    route(Next, To, [Next|Visited], Cost1, State, Cost, Path).
```

```
?- cheapest_route(a, d, Cost, Path).
Cost = 7,
Path = [a, c, b, d].
?- cheapest_route(d, a, Cost, Path).
false.
```

Each route that route/7 finds is cheaper than the best one so far, so
it replaces it.  After the first route (cost 9), the search drops
every branch that already costs 9 or more.

nb_setarg/3 copies the value, as nb_setval/2 does.  setarg/3 would
not work here: backtracking into route/7 undoes its assignment.
Because `State` is a fresh term for each call, cheapest_route/4 is
reentrant and thread-safe, which a global variable or a dynamic
predicate is not.
