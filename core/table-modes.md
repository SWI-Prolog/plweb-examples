# Shortest routes with mode-directed tabling

A tabled predicate that computes a distance over a road network with
cycles does not terminate: every detour gives a new, longer distance,
so the table keeps growing until Prolog runs out of table space.  A
*mode* in the table declaration keeps only the best answer per call.
Below, `min` keeps the smallest distance for each pair of cities.

This is also known as _answer subsumption_.  The values of a moded
argument are ordered, in a lattice or a partial order.  The table
keeps one answer that _subsumes_ all answers found so far in this
order, and a new answer only changes the table if it is not subsumed.
For `min`, a distance subsumes every longer distance, so the detours
no longer add answers and the evaluation terminates.

```
:- use_module(library(lists)).

:- table distance(_,_,min).

distance(From, To, D) :-
    leg(From, To, D).
distance(From, To, D) :-
    distance(From, Via, D0),
    leg(Via, To, D1),
    D is D0+D1.

leg(A, B, D) :- road(A, B, D).
leg(A, B, D) :- road(B, A, D).

road(amsterdam, utrecht,   45).
road(amsterdam, haarlem,   20).
road(haarlem,   leiden,    35).
road(leiden,    den_haag,  20).
road(utrecht,   den_haag,  65).
road(utrecht,   arnhem,    65).
road(den_haag,  rotterdam, 25).
road(rotterdam, utrecht,   60).
```

```
?- distance(amsterdam, rotterdam, D).
D = 100.
```

## Keeping the route

To get the route as well, make the moded argument a pair
`Distance-Cities`.  `min` compares answers in the standard order of
terms, which compares the distance first.

```
:- table route(_,_,min).

route(From, To, D-[From,To]) :-
    leg(From, To, D).
route(From, To, D-Cities) :-
    route(From, Via, Best),
    Best = D0-Cities0,
    leg(Via, To, D1),
    D is D0+D1,
    append(Cities0, [To], Cities).
```

```
?- route(amsterdam, rotterdam, R).
R = 100-[amsterdam, haarlem, leiden, den_haag, rotterdam].

?- route(amsterdam, arnhem, R).
R = 110-[amsterdam, utrecht, arnhem].
```

A moded argument must be unbound when the predicate is called.  That
is why the recursive clause calls `route(From, Via, Best)` and only
then unifies `Best`.  Calling `route(From, Via, D0-Cities0)` raises an
uninstantiation error.

Other modes are `max`, `sum`, `first`, `last`, `po(PI)` and
`lattice(PI)`, where `PI` is your own comparison or combination
predicate.  See table/1.
