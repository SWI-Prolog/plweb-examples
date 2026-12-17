<!-- unapproved -->
# The shortest round trip along some cities

A sales rep visits five cities once and returns home.  In circuit/1,
the list `Next` holds for each city the position of the city visited
after it, so `circuit(Next)` says the visits form one round trip.
element/3 picks the distance of each leg from the city's row in the
distance table.

```prolog
:- use_module(library(clpfd)).
:- use_module(library(pairs)).
:- use_module(library(apply)).

% city_km(City, Km): road distance to each city, in the
% order of these clauses
city_km(amsterdam, [  0,  45,  78,  60, 125]).
city_km(utrecht,   [ 45,   0,  60,  65,  90]).
city_km(rotterdam, [ 78,  60,   0,  27, 110]).
city_km(the_hague, [ 60,  65,  27,   0, 135]).
city_km(eindhoven, [125,  90, 110, 135,   0]).

tour(Cities, Next, Km) :-
    findall(City-Row, city_km(City, Row), Pairs),
    pairs_keys_values(Pairs, Cities, Rows),
    same_length(Rows, Next),
    circuit(Next),
    maplist(element, Next, Rows, Legs),
    sum(Legs, #=, Km).

legs(Cities, Next, Legs) :-
    maplist(city_nth(Cities), Next, To),
    pairs_keys_values(Legs, Cities, To).

city_nth(Cities, I, City) :-
    nth1(I, Cities, City).
```

`labeling([min(Km)], Next)` returns the shortest tour first.  Each
tour can be driven in two directions, so once/1 keeps only the first
answer.  legs/3 turns `Next` into readable `From-To` pairs.

```prolog
?- tour(Cities, Next, Km),
   once(labeling([min(Km)], Next)),
   legs(Cities, Next, Legs).
Cities = [amsterdam, utrecht, rotterdam, the_hague, eindhoven],
Next = [2, 5, 4, 1, 3],
Km = 332,
Legs = [amsterdam-utrecht, utrecht-eindhoven, rotterdam-the_hague,
        the_hague-amsterdam, eindhoven-rotterdam].
```

The distance of a city to itself is never used: circuit/1 does not
allow a city to be its own successor.
