<!-- unapproved -->
# Detecting a cycle with ht_put_new/3

A sequence in which each value depends only on the previous one
repeats once it reaches a value it had before.  To find where the
cycle starts, remember for each value the step at which it appeared.
A hash table from library(hashtable) does that in constant time per
step.  ht_put_new/3 fails if the key is already present:

```
:- use_module(library(hashtable)).

next_state(X0, X) :-
    X is (X0*X0 + 1) mod 10007.

cycle(State, Start, Length) :-
    ht_new(Seen),
    cycle(State, 0, Seen, Start, Length).

cycle(State, I, Seen, Start, Length) :-
    (   ht_put_new(Seen, State, I)
    ->  next_state(State, Next),
        I1 is I+1,
        cycle(Next, I1, Seen, Start, Length)
    ;   ht_get(Seen, State, Start),
        Length is I-Start
    ).
```

Starting at 1, the value of step 40 appears again 5 steps later:

```
?- cycle(1, Start, Length).
Start = 40,
Length = 5.
```

The keys can be any term except a variable, so a state can also be,
for example, a board position.  The table is changed in place with
setarg/3, so backtracking undoes the changes.  Make the updates in a
recursive loop as above, not in a failure-driven loop:

```wrong
?- ht_new(_Table),
   forall(between(1, 3, I), ht_put(_Table, I, x)),
   ht_size(_Table, Size).
Size = 0.
```

If you need the old versions of the table, use library(rbtrees) or
library(assoc).  Compare with the
[other array representations](</examples/usage/arrays>).
