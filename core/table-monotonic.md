# Monotonic tabling: derived facts that grow with the data

With [incremental tabling](</pldoc/man?section=tabling-incremental>),
a change to the data invalidates the dependent tables, which are
recomputed from scratch on the next call.  If the data only grows,
for example observations that arrive over time, _monotonic_ tabling
is cheaper: an assertz/1 immediately pushes the new answers through
the existing tables.  prolog_listen/2 can react to each new answer.

Below, a monitor records observed network links and raises an alert
as soon as a host becomes reachable from the internet.

```
:- table reachable/2 as monotonic.
:- dynamic link/2 as monotonic.

reachable(From, To) :-
    link(From, To).
reachable(From, To) :-
    reachable(From, Via),
    link(Via, To).

:- prolog_listen(reachable/2, reachable_event).

reachable_event(new_answer, _:reachable(internet, Host)) :-
    !,
    format("Alert: ~w is reachable from internet~n", [Host]).
reachable_event(_, _).

link(internet, proxy).
```

The first call creates the table.  After that, each assertz/1 that
adds a host reachable from the internet triggers the alert:

```
?- setof(Host, reachable(internet, Host), Hosts).
Hosts = [proxy].

?- assertz(link(proxy, web)).
Alert: web is reachable from internet
true.

?- assertz(link(lan, db)).
true.

?- assertz(link(web, db)).
Alert: db is reachable from internet
true.
```

Monotonic tabling only propagates additions.  A retract/1
invalidates the dependent tables, as with incremental tabling.  The
table stays correct, but until it is recomputed by the next call,
new links do not raise alerts, and answers found by the
recomputation do not raise alerts either:

```
?- retract(link(web, db)).
true.

?- assertz(link(proxy, db)).
true.

?- setof(Host, reachable(internet, Host), Hosts).
Hosts = [db, proxy, web].

?- assertz(link(db, backup)).
Alert: backup is reachable from internet
true.
```

Monotonic tabling cannot handle negation: a table that uses `\+`
on a monotonic predicate is not updated when that predicate grows.
The cut is not monotonic either: a new fact may change which answer
the cut keeps.  A cut that prunes a call to a monotonic dynamic or
tabled predicate raises an error, even on the first call:

```wrong
:- table first_hop/2 as monotonic.

first_hop(From, To) :-
    link(From, To),
    !.
```

```wrong
?- first_hop(internet, Host).
ERROR: Illegal cut in first_hop/2, which is tabled as monotonic:
ERROR:   it prunes a call to a monotonic dynamic or tabled predicate,
ERROR:   which is resumed on new answers, or to an incomplete table
```

Use incremental tabling for programs with negation or cuts.
