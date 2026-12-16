<!-- unapproved -->
# Removing duplicate answers with distinct/1

A rule may find the same answer in several ways.  `distinct(Goal)`
returns each answer of Goal only once.  Here, `d` can be reached
from `a` along two paths:

```
:- use_module(library(solution_sequences)).

link(a, b).
link(a, c).
link(b, d).
link(c, d).
link(d, e).

reachable(From, To) :-
    link(From, To).
reachable(From, To) :-
    link(From, Via),
    reachable(Via, To).

reachable_once(From, To) :-
    distinct(reachable(From, To)).
```

```
?- findall(To, reachable(a, To), Tos).
Tos = [b, c, d, e, d, e].
?- findall(To, reachable_once(a, To), Tos).
Tos = [b, c, d, e].
```

`distinct(Goal)` is the same as `distinct(Goal, Goal)`: the whole
answer is the witness.  Use distinct/2 if only some of the variables
must be unique.  distinct/1 keeps all answers in memory; if there
are too many, use reduced/1, which may return some duplicates.
