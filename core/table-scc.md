# Strongly connected component of a node

Which modules of an application depend on each other in a cycle?
Two modules are in the same _strongly connected component_ (SCC) if
each can reach the other through `uses/2`.  Following the edges
forwards from a module gives all modules it reaches.  Following them
backwards gives all modules that reach it.  The SCC is the
intersection of the two sets.

```
:- use_module(library(ordsets)).

:- table reaches/2, reached_by/2.

reaches(X, X).
reaches(X, Y) :-
    reaches(X, Z),
    uses(Z, Y).

reached_by(X, X).
reached_by(X, Y) :-
    reached_by(X, Z),
    uses(Y, Z).

module_scc(Module, Members) :-
    setof(M, reaches(Module, M), Forward),
    setof(M, reached_by(Module, M), Backward),
    ord_intersection(Forward, Backward, Members).

naive_same_scc(X, Y) :-
    reaches(X, Y),
    reaches(Y, X).

% uses(Module, Imported)
uses(app,     ui).
uses(app,     storage).
uses(ui,      widgets).
uses(ui,      events).
uses(widgets, events).
uses(events,  ui).
uses(widgets, log).
uses(storage, log).
uses(log,     config).
```

```
?- module_scc(ui, Members).
Members = [events, ui, widgets].

?- aggregate_all(count, current_table(_:_, _), N).
N = 2.
```

Both relations are left-recursive and called with the second
argument unbound, so each needs one table, which the walk along the
edges fills.  `naive_same_scc/2` translates the definition directly.
It calls `reaches/2` again for each module that `ui` reaches, with
both arguments bound.  Each of these calls creates a new table, which
in turn needs the table of all modules reachable from that module:

```
?- abolish_table_subgoals(reaches(_, _)),
   abolish_table_subgoals(reached_by(_, _)).
true.

?- findall(M, naive_same_scc(ui, M), Members).
Members = [ui, widgets, events].

?- aggregate_all(count, current_table(_:_, _), N).
N = 10.
```

The direct translation `reaches(X, Y), reached_by(X, Y)` also
avoids a table per module if `reached_by/2` uses [subsumptive
tabling](</pldoc/man?section=tabling-subsumptive>): calls such as
`reached_by(ui, widgets)` then take their answer from the completed
table for `reached_by(ui, _)`.  On this data that gives three tables
for `reached_by/2` rather than one: the first call,
`reached_by(ui, ui)`, is ground and completes as soon as it has an
answer, before `reached_by(ui, _)` is computed, so the second call
still creates a table of its own.

A right-recursive definition of `reaches/2` also creates one table
per reachable module; see current_table/2.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
