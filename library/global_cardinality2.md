<!-- unapproved -->
# Staffing shifts with global_cardinality/2

Five people work in a shop with an early and a late shift.  Each day
exactly two people work early, two work late and one is off.  We code
the shifts as `1` (early), `2` (late) and `3` (off) and give each
person a variable for the shift.  global_cardinality/2 states how
often each value must occur.  It also limits the variables to these
values, so they need no domain of their own.

```prolog
:- use_module(library(clpfd)).
:- use_module(library(apply)).
:- use_module(library(lists)).

shift_counts([1-2, 2-2, 3-1]).

roster(People, Shifts) :-
    same_length(People, Shifts),
    shift_counts(Counts),
    global_cardinality(Shifts, Counts).
```

If Ann is off and Bob works early, the others can only work early
or late:

```prolog
?- roster([ann, bob, cem, dia, eva], [3, 1, C, D, E]).
C in 1..2,
global_cardinality([3, 1, C, D, E], [1-2, 2-2, 3-1]),
D in 1..2,
E in 1..2.
```

## Taking preferences into account

global_cardinality/3 adds a cost.  The cost matrix has a row for
each variable and a column for each value, in the order of the pairs.
Here, a row says how much a person dislikes the early shift, the
late shift and a day off.  Three people prefer the early shift, so somebody has to
give in.

```prolog
dislikes(ann, [0, 2, 1]).
dislikes(bob, [0, 3, 1]).
dislikes(cem, [0, 1, 2]).
dislikes(dia, [2, 0, 1]).
dislikes(eva, [1, 2, 0]).

roster(People, Shifts, Cost) :-
    maplist(dislikes, People, Matrix),
    same_length(People, Shifts),
    shift_counts(Counts),
    global_cardinality(Shifts, Counts, [cost(Cost, Matrix)]).
```

```prolog
?- roster([ann, bob, cem, dia, eva], Shifts, Cost),
   once(labeling([min(Cost)], Shifts)).
Shifts = [1, 1, 2, 2, 3],
Cost = 1.
```

Cem takes the late shift, the cheapest way out.
