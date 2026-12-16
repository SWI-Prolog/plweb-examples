# Reachability over roads that are not yet checked

After a storm, some roads are known to be open and others have not
been checked.  An unchecked road is written using undefined/0: it is
neither open nor closed.  route/2 is plain tabled reachability; it
needs no changes to deal with the unknown roads.

```
:- table route/2.

route(From, To) :-
    road(From, To).
route(From, To) :-
    route(From, Via),
    road(Via, To).

road(From, To) :-
    open_road(From, To).
road(From, To) :-
    unchecked_road(From, To),
    undefined.

open_road(depot,   north).
open_road(north,   farm).
open_road(bridge,  harbour).
open_road(harbour, farm).
open_road(mill,    depot).

unchecked_road(north, bridge).
unchecked_road(farm,  bridge).
```

A route is *true* if it exists whatever the unchecked roads turn out
to be, *false* if it does not exist even if they are all open, and
*undefined* otherwise.  The farm is reachable over open roads, so the
undefined route over the bridge does not matter.  The harbour can only
be reached over the bridge: the residual program shows how the
undefined route to the bridge makes the route to the harbour
undefined as well.

```
?- route(depot, farm).
true.

?- route(depot, harbour).
% WFS residual program
    route(depot, harbour) :-
        route(depot, bridge).
    route(depot, bridge) :-
        undefined.
route(depot, harbour).

?- route(depot, mill).
false.
```

A program sees no difference between a true and an undefined answer:
both succeed.  call_delays/2 gives the condition of an answer, which
is `true` for a true answer.  findall/3 keeps only the condition, so
route_status/3 itself is true, not undefined.

```
route_status(From, To, Status) :-
    findall(To-Condition,
            call_delays(route(From, To), Condition),
            Pairs),
    member(To-Condition, Pairs),
    condition_status(Condition, Status).

condition_status(Condition, Status) :-
    (   Condition == true
    ->  Status = true
    ;   Status = undefined
    ).
```

```
?- route_status(depot, To, Status).
To = north,
Status = true ;
To = farm,
Status = true ;
To = bridge,
Status = undefined ;
To = harbour,
Status = undefined.
```

Adapted from David S. Warren, _Programming in Tabled Prolog_.
